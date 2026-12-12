-- Course: CSC417 Digital System Design
-- Unit 1: IC characteristics - propagation delay; Unit 3: combinational networks
-- Models gate propagation delay with VHDL "after" clauses: inertial delay
-- (pulses shorter than the delay are swallowed) versus transport delay
-- (every pulse passes), and shows a static-1 hazard in F = AB + A'C when A
-- changes with B = C = 1, removed by adding the consensus term BC.
-- Run: ghdl -a --std=08 dsd_gate_delays_hazards.vhd && ghdl -e --std=08 dsd_gate_delays_hazards_tb
--      && ghdl -r --std=08 dsd_gate_delays_hazards_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_gate_delays_hazards is
  port (x : in std_logic;                      -- input for the delay demo
        y_inertial, y_transport : out std_logic;
        a, b, c : in std_logic;
        f_hazard, f_fixed : out std_logic);
end entity;

architecture timing of dsd_gate_delays_hazards is
  signal na, t1, t2, t3 : std_logic;
begin
  -- an inverter-free buffer with 10 ns delay, two delay models
  y_inertial  <= x after 10 ns;                -- default = inertial
  y_transport <= transport x after 10 ns;

  -- F = AB + A'C with realistic gate delays (inverter 3 ns, AND/OR 2 ns)
  na <= not a after 3 ns;
  t1 <= a and b after 2 ns;
  t2 <= na and c after 2 ns;
  t3 <= b and c after 2 ns;                    -- consensus term
  f_hazard <= t1 or t2 after 2 ns;
  f_fixed  <= t1 or t2 or t3 after 2 ns;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_gate_delays_hazards_tb is
end entity;

architecture sim of dsd_gate_delays_hazards_tb is
  signal x, a, b, c : std_logic := '0';
  signal yi, yt, fh, ff : std_logic;
  signal yi_pulses, yt_pulses, fh_glitch, ff_glitch : natural := 0;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dsd_gate_delays_hazards port map (x, yi, yt, a, b, c, fh, ff);

  -- monitors count rising edges / glitches
  yi_pulses <= yi_pulses + 1 when rising_edge(yi);
  yt_pulses <= yt_pulses + 1 when rising_edge(yt);
  fh_glitch <= fh_glitch + 1 when falling_edge(fh) and now > 70 ns;
  ff_glitch <= ff_glitch + 1 when falling_edge(ff) and now > 70 ns;

  watch: process (fh)
  begin
    if now > 70 ns then
      print("  " & to_string(now, ns) & ": F (no consensus) = " & to_string(fh));
    end if;
  end process;

  stim: process
    variable errors : natural := 0;
  begin
    wait for 20 ns;                          -- let the outputs settle to 0 first
    -- a 4 ns pulse and a 20 ns pulse through the 10 ns delay
    x <= '1'; wait for 4 ns; x <= '0'; wait for 20 ns;
    x <= '1'; wait for 20 ns; x <= '0'; wait for 20 ns;
    print("pulses of 4 ns and 20 ns through a 10 ns delay:");
    print("  inertial delay output pulses  = " & integer'image(yi_pulses) & " (short pulse rejected)");
    print("  transport delay output pulses = " & integer'image(yt_pulses));
    if yi_pulses /= 1 or yt_pulses /= 2 then errors := errors + 1; report "delay model wrong" severity error; end if;

    -- static-1 hazard: B = C = 1, A goes 1 -> 0; F should stay 1
    a <= '1'; b <= '1'; c <= '1'; wait for 30 ns;
    print("A: 1 -> 0 with B = C = 1 at " & to_string(now, ns));
    a <= '0'; wait for 30 ns;
    print("glitches: F = AB + A'C : " & integer'image(fh_glitch) &
          ",  F = AB + A'C + BC : " & integer'image(ff_glitch));
    if fh_glitch /= 1 or ff_glitch /= 0 then errors := errors + 1; report "hazard demo wrong" severity error; end if;
    if errors = 0 then print("PASS: delay models and static hazard demonstrated");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
