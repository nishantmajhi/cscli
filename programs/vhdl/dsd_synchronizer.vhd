-- Course: CSC417 Digital System Design
-- Unit 5: Synchronization of Sequential Networks, Synchronous and Asynchronous Signals
-- An asynchronous input (e.g. a push button or a signal from another clock
-- domain) is passed through a two flip-flop synchronizer to reduce the risk
-- of metastability, then a rising-edge detector produces a single clock-wide
-- pulse per input event. Also shows synchronous vs asynchronous reset.
-- Run: ghdl -a --std=08 dsd_synchronizer.vhd && ghdl -e --std=08 dsd_synchronizer_tb
--      && ghdl -r --std=08 dsd_synchronizer_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_synchronizer is
  port (clk       : in std_logic;
        arst      : in std_logic;            -- asynchronous reset: acts immediately
        srst      : in std_logic;            -- synchronous reset: acts at the clock edge
        async_in  : in std_logic;
        sync_out  : out std_logic;           -- synchronized level
        pulse     : out std_logic;           -- one clock pulse per rising edge of async_in
        count_a, count_s : out natural);     -- event counters with the two reset styles
end entity;

architecture rtl of dsd_synchronizer is
  signal ff1, ff2, ff3 : std_logic := '0';
  signal p : std_logic;
  signal ca, cs : natural := 0;
begin
  process (clk, arst)
  begin
    if arst = '1' then
      ff1 <= '0'; ff2 <= '0'; ff3 <= '0';
    elsif rising_edge(clk) then
      ff1 <= async_in;      -- may go metastable
      ff2 <= ff1;           -- has a full clock period to settle
      ff3 <= ff2;           -- delayed copy for edge detection
    end if;
  end process;
  p <= ff2 and not ff3;     -- rising edge of the synchronized signal
  sync_out <= ff2; pulse <= p;

  -- counter with asynchronous reset
  process (clk, arst)
  begin
    if arst = '1' then ca <= 0;
    elsif rising_edge(clk) then
      if p = '1' then ca <= ca + 1; end if;
    end if;
  end process;

  -- counter with synchronous reset
  process (clk)
  begin
    if rising_edge(clk) then
      if srst = '1' then cs <= 0;
      elsif p = '1' then cs <= cs + 1; end if;
    end if;
  end process;
  count_a <= ca; count_s <= cs;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_synchronizer_tb is
end entity;

architecture sim of dsd_synchronizer_tb is
  signal clk, arst, srst, ain, sout, pulse : std_logic := '0';
  signal ca, cs : natural;
  signal pulses : natural := 0;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_synchronizer port map (clk, arst, srst, ain, sout, pulse, ca, cs);
  pulses <= pulses + 1 when rising_edge(clk) and pulse = '1';

  stim: process
    variable errors : natural := 0;
    variable t0 : time;
  begin
    srst <= '1'; wait for 12 ns; srst <= '0';
    -- three asynchronous events of different lengths at odd times
    for k in 1 to 3 loop
      wait for 13 ns + k * 7 ns;
      ain <= '1'; t0 := now;
      wait until rising_edge(sout);
      print("event " & integer'image(k) & ": input rose at " & to_string(t0, ns) &
            ", synchronized at " & to_string(now, ns));
      wait for k * 25 ns;
      ain <= '0';
    end loop;
    wait for 50 ns;
    print("pulses produced = " & integer'image(pulses) & ", counters: async-reset " &
          integer'image(ca) & ", sync-reset " & integer'image(cs));
    if pulses /= 3 or ca /= 3 or cs /= 3 then errors := errors + 1; report "pulse count wrong" severity error; end if;

    -- asynchronous reset clears at once; synchronous reset waits for an edge
    wait until falling_edge(clk);
    arst <= '1'; srst <= '1'; wait for 1 ns;
    print("1 ns after asserting resets (no clock edge yet): async counter = " &
          integer'image(ca) & ", sync counter = " & integer'image(cs));
    if ca /= 0 or cs /= 3 then errors := errors + 1; end if;
    wait until rising_edge(clk); wait for 1 ns;
    print("after the next clock edge: sync counter = " & integer'image(cs));
    if cs /= 0 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: synchronizer, edge detector and reset styles verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
