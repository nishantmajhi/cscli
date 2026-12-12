-- Course: CSC417 Digital System Design
-- Unit 8: Sequential Testing, Design for Testability - scan design
-- A small sequential circuit (3-bit accumulator-like state machine:
-- next = state + input) built from scan flip-flops: each flip-flop has a
-- 2:1 mux so that in test mode (SE = 1) the three flip-flops form a shift
-- register (scan chain SI -> Q0 -> Q1 -> Q2 -> SO). Test procedure: shift in
-- a state, apply one functional clock (capture), shift the result out.
-- Run: ghdl -a --std=08 dsd_scan_chain.vhd && ghdl -e --std=08 dsd_scan_chain_tb
--      && ghdl -r --std=08 dsd_scan_chain_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- a scan flip-flop: D flip-flop with a scan multiplexer
entity dsd_scan_ff is
  port (clk, d, si, se : in std_logic; q : out std_logic);
end entity;
architecture rtl of dsd_scan_ff is
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if se = '1' then q <= si; else q <= d; end if;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_scan_chain is
  port (clk : in std_logic;
        x   : in std_logic_vector(2 downto 0);   -- functional input
        se  : in std_logic;                      -- scan enable (test mode)
        si  : in std_logic;                      -- scan in
        so  : out std_logic;                     -- scan out
        state : out std_logic_vector(2 downto 0));
end entity;

architecture structural of dsd_scan_chain is
  signal q, d : std_logic_vector(2 downto 0) := "000";
begin
  -- combinational next-state logic: q + x (mod 8)
  d <= std_logic_vector(unsigned(q) + unsigned(x));
  ff0: entity work.dsd_scan_ff port map (clk, d(0), si,   se, q(0));
  ff1: entity work.dsd_scan_ff port map (clk, d(1), q(0), se, q(1));
  ff2: entity work.dsd_scan_ff port map (clk, d(2), q(1), se, q(2));
  so <= q(2);
  state <= q;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_scan_chain_tb is
end entity;

architecture sim of dsd_scan_chain_tb is
  signal clk, se, si, so : std_logic := '0';
  signal x, state : std_logic_vector(2 downto 0) := "000";
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_scan_chain port map (clk, x, se, si, so, state);

  stim: process
    variable errors, tests : natural := 0;
    variable s_in, out_v : std_logic_vector(2 downto 0);
  begin
    for st in 0 to 7 loop
      for xi in 0 to 7 loop
        if (st + xi) mod 3 = 0 then
          s_in := std_logic_vector(to_unsigned(st, 3));
          -- 1. shift the test state in (Q2's bit first) with SE = 1
          se <= '1';
          for k in 2 downto 0 loop
            wait until falling_edge(clk); si <= s_in(k);
          end loop;
          wait until falling_edge(clk);
          if state /= s_in then errors := errors + 1; report "scan-in failed" severity error; end if;
          -- 2. capture: one functional clock with SE = 0
          se <= '0'; x <= std_logic_vector(to_unsigned(xi, 3));
          wait until falling_edge(clk);
          -- 3. shift the captured state out through SO
          se <= '1';
          for k in 2 downto 0 loop
            out_v(k) := so;
            wait until falling_edge(clk);
          end loop;
          tests := tests + 1;
          if tests <= 4 then
            print("scan in " & to_string(s_in) & ", input x=" & to_string(x) & ", scanned out " &
                  to_string(out_v) & "  (expected " & integer'image((st + xi) mod 8) & ")");
          end if;
          if to_integer(unsigned(out_v)) /= (st + xi) mod 8 then
            errors := errors + 1; report "captured response wrong" severity error;
          end if;
        end if;
      end loop;
    end loop;
    print(integer'image(tests) & " scan tests applied");
    if errors = 0 then print("PASS: scan chain test procedure verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
