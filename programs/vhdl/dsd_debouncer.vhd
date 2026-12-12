-- Course: CSC417 Digital System Design
-- Unit 5: Synchronous and Asynchronous Signals - switch debouncer
-- A mechanical push button bounces for a few milliseconds. The debouncer
-- synchronizes the input, then only accepts a new level after it has been
-- stable for STABLE_CLKS consecutive clocks; it also outputs a one-clock
-- "pressed" pulse. (STABLE_CLKS is small here; ~10 ms worth on a board.)
-- Run: ghdl -a --std=08 dsd_debouncer.vhd && ghdl -e --std=08 dsd_debouncer_tb
--      && ghdl -r --std=08 dsd_debouncer_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_debouncer is
  generic (STABLE_CLKS : positive := 16);
  port (clk, rst : in std_logic;
        button   : in std_logic;       -- raw, bouncing, asynchronous
        clean    : out std_logic;      -- debounced level
        pressed  : out std_logic);     -- one pulse per press
end entity;

architecture rtl of dsd_debouncer is
  signal s1, s2, state : std_logic := '0';
  signal cnt : natural range 0 to STABLE_CLKS := 0;
begin
  process (clk, rst)
  begin
    if rst = '1' then
      s1 <= '0'; s2 <= '0'; state <= '0'; cnt <= 0; pressed <= '0';
    elsif rising_edge(clk) then
      s1 <= button; s2 <= s1;                 -- two-flop synchronizer
      pressed <= '0';
      if s2 = state then
        cnt <= 0;                             -- no change requested
      elsif cnt = STABLE_CLKS - 1 then
        state <= s2; cnt <= 0;                -- stable long enough: accept
        if s2 = '1' then pressed <= '1'; end if;
      else
        cnt <= cnt + 1;                       -- still waiting; any bounce resets the count
      end if;
    end if;
  end process;
  clean <= state;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_debouncer_tb is
end entity;

architecture sim of dsd_debouncer_tb is
  signal clk, rst, button, clean, pressed : std_logic := '0';
  signal raw_edges, clean_edges, presses : natural := 0;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_debouncer generic map (16) port map (clk, rst, button, clean, pressed);
  raw_edges   <= raw_edges + 1 when rising_edge(button);
  clean_edges <= clean_edges + 1 when rising_edge(clean);
  presses     <= presses + 1 when rising_edge(clk) and pressed = '1';

  stim: process
    variable errors : natural := 0;
    -- a bouncy transition to level v: several short opposite pulses
    procedure bounce_to(v : std_logic) is
    begin
      for k in 1 to 5 loop
        button <= v; wait for 13 ns * k;
        button <= not v; wait for 7 ns * k;
      end loop;
      button <= v;
    end procedure;
  begin
    rst <= '1'; wait for 12 ns; rst <= '0';
    for press in 1 to 3 loop
      bounce_to('1'); wait for 600 ns;        -- held down
      bounce_to('0'); wait for 600 ns;        -- released
    end loop;
    -- a single short glitch must be ignored
    button <= '1'; wait for 40 ns; button <= '0'; wait for 400 ns;
    print("raw rising edges   = " & integer'image(raw_edges));
    print("clean rising edges = " & integer'image(clean_edges));
    print("pressed pulses     = " & integer'image(presses));
    if clean_edges /= 3 or presses /= 3 then errors := errors + 1; report "debounce failed" severity error; end if;
    if errors = 0 then print("PASS: debouncer turns 3 bouncy presses into 3 clean ones");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
