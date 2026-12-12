-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Magnitude Comparator
-- 4-bit magnitude comparator using Mano's equations: xi = AiBi + Ai'Bi'
-- (equality of bit i), (A=B) = x3x2x1x0, (A>B) = A3B3' + x3A2B2' + ...
-- Testbench compares all 256 input pairs with the integer relation.
-- Run: ghdl -a --std=08 dl_magnitude_comparator.vhd && ghdl -e --std=08 dl_magnitude_comparator_tb
--      && ghdl -r --std=08 dl_magnitude_comparator_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_magnitude_comparator is
  port (a, b : in std_logic_vector(3 downto 0);
        a_gt_b, a_eq_b, a_lt_b : out std_logic);
end entity;

architecture gate_level of dl_magnitude_comparator is
  signal x : std_logic_vector(3 downto 0);
begin
  x <= a xnor b;                              -- xi = 1 when Ai = Bi
  a_eq_b <= x(3) and x(2) and x(1) and x(0);
  a_gt_b <= (a(3) and not b(3)) or
            (x(3) and a(2) and not b(2)) or
            (x(3) and x(2) and a(1) and not b(1)) or
            (x(3) and x(2) and x(1) and a(0) and not b(0));
  a_lt_b <= (not a(3) and b(3)) or
            (x(3) and not a(2) and b(2)) or
            (x(3) and x(2) and not a(1) and b(1)) or
            (x(3) and x(2) and x(1) and not a(0) and b(0));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_magnitude_comparator_tb is
end entity;

architecture sim of dl_magnitude_comparator_tb is
  signal a, b : std_logic_vector(3 downto 0) := (others => '0');
  signal gt, eq, lt : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function to_sl(x : boolean) return std_logic is
  begin
    if x then return '1'; else return '0'; end if;
  end function;
begin
  uut: entity work.dl_magnitude_comparator port map (a, b, gt, eq, lt);

  stim: process
    variable errors : natural := 0;
  begin
    for i in 0 to 15 loop
      for j in 0 to 15 loop
        a <= std_logic_vector(to_unsigned(i, 4));
        b <= std_logic_vector(to_unsigned(j, 4));
        wait for 2 ns;
        if gt /= to_sl(i > j) or eq /= to_sl(i = j) or lt /= to_sl(i < j) then
          errors := errors + 1;
          report "comparator wrong for " & integer'image(i) & "," & integer'image(j) severity error;
        end if;
        if (i = 9 and (j = 5 or j = 9 or j = 12)) then
          print("A=" & to_string(a) & " B=" & to_string(b) & "  A>B=" & to_string(gt) &
                " A=B=" & to_string(eq) & " A<B=" & to_string(lt));
        end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: comparator verified for all 256 pairs");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
