-- Course: CSC417 Digital System Design
-- Unit 5: Sequential Networks - Level-Enabled vs Edge-Triggered Flip-Flops,
-- Initialization (direct set/reset)
-- A level-enabled D latch (transparent while EN = 1) and a positive-edge
-- triggered D flip-flop with direct (asynchronous) preset and clear are fed
-- the same D waveform. The latch output follows D during the whole high
-- phase; the flip-flop samples D only at the rising edge.
-- Run: ghdl -a --std=08 dsd_latch_vs_flip_flop.vhd && ghdl -e --std=08 dsd_latch_vs_flip_flop_tb
--      && ghdl -r --std=08 dsd_latch_vs_flip_flop_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_latch_vs_flip_flop is
  port (clk, d   : in std_logic;
        pre_n, clr_n : in std_logic;            -- direct preset / clear, active low
        q_latch, q_ff : out std_logic);
end entity;

architecture rtl of dsd_latch_vs_flip_flop is
begin
  -- level-sensitive latch: incomplete "if" infers storage
  latch: process (clk, d)
  begin
    if clk = '1' then q_latch <= d; end if;
  end process;

  -- edge-triggered flip-flop with direct preset and clear (initialization)
  ff: process (clk, pre_n, clr_n)
  begin
    if clr_n = '0' then q_ff <= '0';
    elsif pre_n = '0' then q_ff <= '1';
    elsif rising_edge(clk) then q_ff <= d;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_latch_vs_flip_flop_tb is
end entity;

architecture sim of dsd_latch_vs_flip_flop_tb is
  signal clk, d : std_logic := '0';
  signal pre_n, clr_n : std_logic := '1';
  signal ql, qf : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dsd_latch_vs_flip_flop port map (clk, d, pre_n, clr_n, ql, qf);

  stim: process
    variable errors : natural := 0;
    procedure show(tag : string) is
    begin
      wait for 1 ns;
      print(to_string(now, ns) & HT & "CLK=" & to_string(clk) & " D=" & to_string(d) &
            "  latch Q=" & to_string(ql) & "  flip-flop Q=" & to_string(qf) & "   " & tag);
    end procedure;
  begin
    clr_n <= '0'; show("direct clear initializes the flip-flop");
    if qf /= '0' then errors := errors + 1; end if;
    clr_n <= '1';
    d <= '1'; show("D=1 while CLK=0: neither changes");
    clk <= '1'; show("rising edge: both take D=1");
    if ql /= '1' or qf /= '1' then errors := errors + 1; end if;
    d <= '0'; show("D falls while CLK=1: latch is transparent, flip-flop holds");
    if ql /= '0' or qf /= '1' then errors := errors + 1; report "latch/ff difference not seen" severity error; end if;
    d <= '1'; show("D rises again while CLK=1");
    d <= '0'; show("D falls again");
    clk <= '0'; show("CLK low: latch holds last D");
    d <= '1'; show("D changes while CLK=0: both hold");
    if ql /= '0' or qf /= '1' then errors := errors + 1; end if;
    pre_n <= '0'; d <= '0'; show("direct preset (no clock)");
    pre_n <= '1';
    clk <= '1'; show("rising edge: flip-flop samples D=0");
    if qf /= '0' then errors := errors + 1; end if;
    if errors = 0 then print("PASS: latch and flip-flop behaviour verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
