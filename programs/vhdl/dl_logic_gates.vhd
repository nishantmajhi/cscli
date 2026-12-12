-- Course: CSC116 Digital Logic
-- Unit 2: Boolean Algebra and Logic Gates - Logic Gates
-- Familiarization with logic gates: AND, OR, NOT, NAND, NOR, XOR, XNOR
-- described with concurrent signal assignments; the testbench prints and
-- checks the truth table for every input combination.
-- Run: ghdl -a --std=08 dl_logic_gates.vhd && ghdl -e --std=08 dl_logic_gates_tb
--      && ghdl -r --std=08 dl_logic_gates_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_logic_gates is
  port (a, b : in  std_logic;
        y_and, y_or, y_not_a, y_nand, y_nor, y_xor, y_xnor : out std_logic);
end entity;

architecture dataflow of dl_logic_gates is
begin
  y_and   <= a and b;
  y_or    <= a or b;
  y_not_a <= not a;
  y_nand  <= a nand b;
  y_nor   <= a nor b;
  y_xor   <= a xor b;
  y_xnor  <= a xnor b;
end architecture;

-------------------------------------------------------------------------------
-- Self-checking testbench
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_logic_gates_tb is
end entity;

architecture sim of dl_logic_gates_tb is
  signal a, b : std_logic := '0';
  signal y_and, y_or, y_not_a, y_nand, y_nor, y_xor, y_xnor : std_logic;

  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_logic_gates
    port map (a, b, y_and, y_or, y_not_a, y_nand, y_nor, y_xor, y_xnor);

  stim: process
    variable errors : natural := 0;
    -- expected outputs indexed by the input combination ab = 00,01,10,11
    constant E_AND  : std_logic_vector(0 to 3) := "0001";
    constant E_OR   : std_logic_vector(0 to 3) := "0111";
    constant E_NAND : std_logic_vector(0 to 3) := "1110";
    constant E_NOR  : std_logic_vector(0 to 3) := "1000";
    constant E_XOR  : std_logic_vector(0 to 3) := "0110";
    constant E_XNOR : std_logic_vector(0 to 3) := "1001";
  begin
    print("A B | AND OR NOT(A) NAND NOR XOR XNOR");
    for i in 0 to 3 loop
      if i >= 2 then a <= '1'; else a <= '0'; end if;
      if i mod 2 = 1 then b <= '1'; else b <= '0'; end if;
      wait for 10 ns;
      print(to_string(a) & " " & to_string(b) & " |  " & to_string(y_and) & "   " &
            to_string(y_or) & "    " & to_string(y_not_a) & "     " & to_string(y_nand) &
            "    " & to_string(y_nor) & "   " & to_string(y_xor) & "    " & to_string(y_xnor));
      if y_and /= E_AND(i) or y_or /= E_OR(i) or y_nand /= E_NAND(i) or
         y_nor /= E_NOR(i) or y_xor /= E_XOR(i) or y_xnor /= E_XNOR(i) or
         y_not_a /= not a then
        errors := errors + 1;
        report "mismatch for input " & integer'image(i) severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: all gate outputs match the truth table");
    else print("FAIL: " & integer'image(errors) & " mismatches"); end if;
    wait;
  end process;
end architecture;
