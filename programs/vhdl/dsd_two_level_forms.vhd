-- Course: CSC417 Digital System Design
-- Unit 2: Canonical Form, Minterms, Maxterms; Unit 3: Synthesis with K-maps
-- (AND-OR, OR-AND, NAND-NAND, NOR-NOR)
-- F(A,B,C,D) = sum m(0,2,5,7,8,10,13,15) = product M(1,3,4,6,9,11,12,14).
-- K-map: F = BD + B'D' (AND-OR) = (B + D')(B' + D) (OR-AND). Both minimal
-- forms are converted to NAND-NAND and NOR-NOR networks built from gate
-- components, and the testbench checks all six networks against the
-- canonical sum of minterms and product of maxterms.
-- Run: ghdl -a --std=08 dsd_two_level_forms.vhd && ghdl -e --std=08 dsd_two_level_forms_tb
--      && ghdl -r --std=08 dsd_two_level_forms_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_two_level_forms is
  port (a, b, c, d : in std_logic;
        f_sum_minterms, f_prod_maxterms : out std_logic;
        f_and_or, f_or_and, f_nand_nand, f_nor_nor : out std_logic);
end entity;

architecture dataflow of dsd_two_level_forms is
  type list_t is array (natural range <>) of natural;
  constant MINTERMS : list_t := (0, 2, 5, 7, 8, 10, 13, 15);
  constant MAXTERMS : list_t := (1, 3, 4, 6, 9, 11, 12, 14);
  signal idx : natural range 0 to 15;
  signal n1, n2, r1, r2 : std_logic;
begin
  idx <= to_integer(unsigned'(a & b & c & d));

  -- canonical forms evaluated from the term lists
  process (idx)
    variable s, p : std_logic;
  begin
    s := '0'; p := '1';
    for k in MINTERMS'range loop
      if idx = MINTERMS(k) then s := '1'; end if;   -- OR of minterms
    end loop;
    for k in MAXTERMS'range loop
      if idx = MAXTERMS(k) then p := '0'; end if;   -- AND of maxterms
    end loop;
    f_sum_minterms <= s; f_prod_maxterms <= p;
  end process;

  -- minimal two-level forms
  f_and_or <= (b and d) or (not b and not d);
  f_or_and <= (b or not d) and (not b or d);

  -- NAND-NAND: replace AND-OR by NAND gates at both levels
  n1 <= b nand d;
  n2 <= (not b) nand (not d);
  f_nand_nand <= n1 nand n2;

  -- NOR-NOR: replace OR-AND by NOR gates at both levels
  r1 <= b nor (not d);
  r2 <= (not b) nor d;
  f_nor_nor <= r1 nor r2;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_two_level_forms_tb is
end entity;

architecture sim of dsd_two_level_forms_tb is
  signal a, b, c, d : std_logic := '0';
  signal sm, pm, ao, oa, nn, rr : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dsd_two_level_forms port map (a, b, c, d, sm, pm, ao, oa, nn, rr);
  stim: process
    variable v : unsigned(3 downto 0);
    variable errors : natural := 0;
  begin
    print("m   ABCD | SOP POS AND-OR OR-AND NAND-NAND NOR-NOR");
    for i in 0 to 15 loop
      v := to_unsigned(i, 4);
      a <= v(3); b <= v(2); c <= v(1); d <= v(0); wait for 1 ns;
      print(integer'image(i) & HT & to_string(std_logic_vector(v)) & " |  " & to_string(sm) & "   " &
            to_string(pm) & "    " & to_string(ao) & "      " & to_string(oa) & "        " &
            to_string(nn) & "        " & to_string(rr));
      if pm /= sm or ao /= sm or oa /= sm or nn /= sm or rr /= sm then
        errors := errors + 1; report "forms differ at m" & integer'image(i) severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: all two-level forms are equivalent");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
