-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Clock Pulse Generator / Frequency Divider
-- A clock pulse generator for simulation (the testbench's oscillator), a
-- divide-by-2^k divider (counter bits), a generic divide-by-N divider with a
-- 50% duty cycle (N even), and a one-clock-wide pulse generator (tick every
-- N clocks), as used to derive slow clocks on a lab board.
-- Run: ghdl -a --std=08 dl_clock_divider.vhd && ghdl -e --std=08 dl_clock_divider_tb
--      && ghdl -r --std=08 dl_clock_divider_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_clock_divider is
  generic (N : positive := 10);              -- divide ratio, even
  port (clk, rst : in std_logic;
        div2, div4, div8 : out std_logic;    -- binary counter outputs
        clk_div_n : out std_logic;           -- f/N square wave
        tick      : out std_logic);          -- one pulse every N clocks
end entity;

architecture rtl of dl_clock_divider is
  signal cnt8 : unsigned(2 downto 0) := "000";
  signal cnt  : natural range 0 to N-1 := 0;
  signal sq   : std_logic := '0';
begin
  -- each counter bit has half the frequency of the bit below
  process (clk, rst)
  begin
    if rst = '1' then cnt8 <= "000";
    elsif rising_edge(clk) then cnt8 <= cnt8 + 1;
    end if;
  end process;
  div2 <= cnt8(0); div4 <= cnt8(1); div8 <= cnt8(2);

  -- divide by N: toggle the output every N/2 input clocks
  process (clk, rst)
  begin
    if rst = '1' then cnt <= 0; sq <= '0';
    elsif rising_edge(clk) then
      if cnt = N - 1 then cnt <= 0; else cnt <= cnt + 1; end if;
      if cnt = N/2 - 1 or cnt = N - 1 then sq <= not sq; end if;
    end if;
  end process;
  clk_div_n <= sq;
  tick <= '1' when cnt = N - 1 else '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_clock_divider_tb is
end entity;

architecture sim of dl_clock_divider_tb is
  constant PERIOD : time := 10 ns;            -- 100 MHz clock pulse generator
  signal clk, rst : std_logic := '0';
  signal d2, d4, d8, dn, tick : std_logic;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after PERIOD / 2 when not done;
  uut: entity work.dl_clock_divider generic map (10) port map (clk, rst, d2, d4, d8, dn, tick);

  -- measure the period of each derived signal between rising edges
  stim: process
    variable errors : natural := 0;
    variable t0, t1 : time;
    procedure measure(signal s : std_logic; name : string; expected : time) is
    begin
      wait until rising_edge(s); t0 := now;
      wait until rising_edge(s); t1 := now;
      print(name & " period = " & to_string(t1 - t0, ns));
      if t1 - t0 /= expected then errors := errors + 1; report name & " wrong" severity error; end if;
    end procedure;
    variable ticks : natural := 0;
  begin
    rst <= '1'; wait for 3 ns; rst <= '0';
    print("input clock period = " & to_string(PERIOD, ns));
    measure(d2, "div2      ", 2 * PERIOD);
    measure(d4, "div4      ", 4 * PERIOD);
    measure(d8, "div8      ", 8 * PERIOD);
    measure(dn, "div-by-10 ", 10 * PERIOD);
    -- high time of the divide-by-10 output must be 5 clocks (50% duty cycle)
    wait until rising_edge(dn); t0 := now; wait until falling_edge(dn);
    print("div-by-10 high time = " & to_string(now - t0, ns));
    if now - t0 /= 5 * PERIOD then errors := errors + 1; end if;
    -- count ticks in 100 clocks: must be 10
    for n in 1 to 100 loop
      wait until rising_edge(clk); wait for 1 ns;
      if tick = '1' then ticks := ticks + 1; end if;
    end loop;
    print("tick pulses in 100 clocks = " & integer'image(ticks));
    if ticks /= 10 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: clock divider and pulse generator verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
