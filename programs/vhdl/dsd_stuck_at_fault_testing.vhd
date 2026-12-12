-- Course: CSC417 Digital System Design
-- Unit 8: Testing - fault model, SA0/SA1, fault detection, test vector generation
-- The circuit F = AB + CD has 7 nets (A, B, C, D, n1 = AB, n2 = CD, F). Any net
-- can be forced stuck-at-0 or stuck-at-1 through the fault inputs (fault
-- injection). The testbench simulates every one of the 14 single stuck-at
-- faults against all 16 input vectors (fault simulation), lists the vectors
-- that detect each fault, then builds a small test set greedily and reports
-- its fault coverage.
-- Run: ghdl -a --std=08 dsd_stuck_at_fault_testing.vhd && ghdl -e --std=08 dsd_stuck_at_fault_testing_tb
--      && ghdl -r --std=08 dsd_stuck_at_fault_testing_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_stuck_at_fault_testing is
  port (a, b, c, d : in std_logic;
        fault_net  : in natural range 0 to 7;    -- 0 = fault-free, 1..7 = net number
        fault_val  : in std_logic;               -- the stuck value
        f          : out std_logic);
end entity;

architecture faulty of dsd_stuck_at_fault_testing is
  -- force net k to the stuck value when it is the faulty net
  function inj(v : std_logic; k : natural; fnet : natural; fv : std_logic) return std_logic is
  begin
    if k = fnet then return fv; else return v; end if;
  end function;
  signal na, nb, nc, nd, n1, n2 : std_logic;
begin
  na <= inj(a, 1, fault_net, fault_val);
  nb <= inj(b, 2, fault_net, fault_val);
  nc <= inj(c, 3, fault_net, fault_val);
  nd <= inj(d, 4, fault_net, fault_val);
  n1 <= inj(na and nb, 5, fault_net, fault_val);
  n2 <= inj(nc and nd, 6, fault_net, fault_val);
  f  <= inj(n1 or n2, 7, fault_net, fault_val);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_stuck_at_fault_testing_tb is
end entity;

architecture sim of dsd_stuck_at_fault_testing_tb is
  signal a, b, c, d, f_good, f_bad : std_logic := '0';
  signal fnet : natural range 0 to 7 := 0;
  signal fval : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  type names_t is array (1 to 7) of string(1 to 2);
  constant NETS : names_t := ("A ", "B ", "C ", "D ", "n1", "n2", "F ");
begin
  good: entity work.dsd_stuck_at_fault_testing port map (a, b, c, d, 0, '0', f_good);
  bad:  entity work.dsd_stuck_at_fault_testing port map (a, b, c, d, fnet, fval, f_bad);

  stim: process
    -- detect(fault)(vector) = vector distinguishes the faulty circuit
    type det_t is array (1 to 14) of std_logic_vector(0 to 15);
    variable det : det_t;
    variable v : unsigned(3 downto 0);
    variable l : line;
    variable chosen : std_logic_vector(0 to 15) := (others => '0');
    variable covered : std_logic_vector(1 to 14) := (others => '0');
    variable best, best_n, n, fi, errors, ncov : natural := 0;
  begin
    -- fault simulation
    for net in 1 to 7 loop
      for sv in 0 to 1 loop
        fi := 2 * (net - 1) + sv + 1;
        fnet <= net; if sv = 1 then fval <= '1'; else fval <= '0'; end if;
        for i in 0 to 15 loop
          v := to_unsigned(i, 4);
          a <= v(3); b <= v(2); c <= v(1); d <= v(0); wait for 1 ns;
          if f_good /= f_bad then det(fi)(i) := '1'; else det(fi)(i) := '0'; end if;
        end loop;
        write(l, NETS(net) & " stuck-at-" & integer'image(sv) & " detected by ABCD = ");
        for i in 0 to 15 loop
          if det(fi)(i) = '1' then write(l, to_string(std_logic_vector(to_unsigned(i, 4))) & " "); end if;
        end loop;
        writeline(output, l);
        if det(fi) = "0000000000000000" then errors := errors + 1; report "undetectable fault?" severity error; end if;
      end loop;
    end loop;

    -- greedy test set generation: pick the vector detecting most uncovered faults
    loop
      best_n := 0;
      for i in 0 to 15 loop
        n := 0;
        for k in 1 to 14 loop
          if covered(k) = '0' and det(k)(i) = '1' then n := n + 1; end if;
        end loop;
        if n > best_n then best_n := n; best := i; end if;
      end loop;
      exit when best_n = 0;
      chosen(best) := '1';
      for k in 1 to 14 loop
        if det(k)(best) = '1' then covered(k) := '1'; end if;
      end loop;
    end loop;
    write(l, string'("test set: "));
    n := 0;
    for i in 0 to 15 loop
      if chosen(i) = '1' then write(l, to_string(std_logic_vector(to_unsigned(i, 4))) & " "); n := n + 1; end if;
    end loop;
    writeline(output, l);
    ncov := 0;
    for k in 1 to 14 loop
      if covered(k) = '1' then ncov := ncov + 1; end if;
    end loop;
    print(integer'image(n) & " vectors instead of 16, fault coverage = " & integer'image(ncov) &
          "/14 = " & integer'image(ncov * 100 / 14) & "%");
    if ncov /= 14 or n > 6 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: stuck-at fault simulation and test generation complete");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
