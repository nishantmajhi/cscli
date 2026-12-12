-- Course: CSC116 Digital Logic
-- Unit 6: Synchronous and Asynchronous Sequential Logic - Circuits with Latches
-- SR latch from two cross-coupled NOR gates (active-high S, R), the S'R'
-- latch from cross-coupled NAND gates (active-low inputs), and a gated SR
-- latch with enable. The testbench walks through set, hold, reset, hold.
-- Run: ghdl -a --std=08 dl_sr_latch.vhd && ghdl -e --std=08 dl_sr_latch_tb
--      && ghdl -r --std=08 dl_sr_latch_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_sr_latch is
  port (s, r     : in  std_logic;          -- NOR latch, active high
        sn, rn   : in  std_logic;          -- NAND latch, active low
        en       : in  std_logic;          -- enable for the gated latch
        q_nor, qn_nor   : out std_logic;
        q_nand, qn_nand : out std_logic;
        q_gated         : out std_logic);
end entity;

architecture gate_level of dl_sr_latch is
  -- feedback nodes; initial values model a powered-up latch in the reset state
  signal q1 : std_logic := '0';  signal q1n : std_logic := '1';
  signal q2 : std_logic := '0';  signal q2n : std_logic := '1';
  signal q3 : std_logic := '0';  signal q3n : std_logic := '1';
  signal gs, gr : std_logic;
begin
  -- NOR latch: Q = (R + Q')', Q' = (S + Q)'
  q1  <= r nor q1n after 1 ns;
  q1n <= s nor q1  after 1 ns;

  -- NAND latch: Q = (S' . Q')', Q' = (R' . Q)'
  q2  <= sn nand q2n after 1 ns;
  q2n <= rn nand q2  after 1 ns;

  -- gated SR latch: NAND steering gates followed by a NAND latch
  gs  <= s nand en;
  gr  <= r nand en;
  q3  <= gs nand q3n after 1 ns;
  q3n <= gr nand q3  after 1 ns;

  q_nor <= q1;  qn_nor <= q1n;
  q_nand <= q2; qn_nand <= q2n;
  q_gated <= q3;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_sr_latch_tb is
end entity;

architecture sim of dl_sr_latch_tb is
  signal s, r, en : std_logic := '0';
  signal sn, rn : std_logic := '1';
  signal q1, q1n, q2, q2n, q3 : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_sr_latch port map (s, r, sn, rn, en, q1, q1n, q2, q2n, q3);

  stim: process
    variable errors : natural := 0;
    procedure step(sv, rv, env : std_logic; exp_q : std_logic; name : string) is
    begin
      s <= sv; r <= rv; sn <= not sv; rn <= not rv; en <= env;
      wait for 10 ns;
      print(name & ": S=" & to_string(sv) & " R=" & to_string(rv) & " EN=" & to_string(env) &
            " -> NOR Q=" & to_string(q1) & " Q'=" & to_string(q1n) &
            "  NAND Q=" & to_string(q2) & " Q'=" & to_string(q2n) & "  gated Q=" & to_string(q3));
      if q1 /= exp_q or q2 /= exp_q or q1n /= not exp_q or q2n /= not exp_q then
        errors := errors + 1; report "latch wrong in step " & name severity error;
      end if;
    end procedure;
  begin
    wait for 10 ns;
    step('1', '0', '1', '1', "set   ");
    step('0', '0', '1', '1', "hold  ");
    step('0', '1', '1', '0', "reset ");
    step('0', '0', '1', '0', "hold  ");
    step('1', '0', '1', '1', "set   ");
    if q3 /= '1' then errors := errors + 1; end if;
    -- gated latch ignores S and R while EN = 0
    s <= '0'; r <= '1'; en <= '0'; wait for 10 ns;
    print("gated latch with EN=0, R=1: Q stays " & to_string(q3));
    if q3 /= '1' then errors := errors + 1; report "gated latch changed while disabled" severity error; end if;
    en <= '1'; wait for 10 ns;
    print("gated latch with EN=1, R=1: Q becomes " & to_string(q3));
    if q3 /= '0' then errors := errors + 1; end if;
    print("note: S=R=1 is the forbidden input for the NOR latch (both outputs 0)");
    if errors = 0 then print("PASS: SR latches verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
