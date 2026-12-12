-- Course: CSC116 Digital Logic
-- Unit 3: Simplification of Boolean Functions - NAND and NOR Implementation
-- NAND and NOR are universal: NOT, AND, OR and XOR are built using only
-- NAND gates and only NOR gates (structural, gate-by-gate) and checked
-- against the built-in operators.
-- Run: ghdl -a --std=08 dl_universal_gates.vhd && ghdl -e --std=08 dl_universal_gates_tb
--      && ghdl -r --std=08 dl_universal_gates_tb

library ieee;
use ieee.std_logic_1164.all;

-- A 2-input NAND gate as a component
entity dl_nand2 is
  port (a, b : in std_logic; y : out std_logic);
end entity;
architecture rtl of dl_nand2 is
begin
  y <= a nand b;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- A 2-input NOR gate as a component
entity dl_nor2 is
  port (a, b : in std_logic; y : out std_logic);
end entity;
architecture rtl of dl_nor2 is
begin
  y <= a nor b;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_universal_gates is
  port (a, b : in std_logic;
        nand_not, nand_and, nand_or, nand_xor : out std_logic;   -- NAND-only
        nor_not,  nor_and,  nor_or,  nor_xor  : out std_logic);  -- NOR-only
end entity;

architecture structural of dl_universal_gates is
  signal n1, n2, n3, n4, n5, n6 : std_logic;   -- NAND network nodes
  signal r1, r2, r3, r4, r5, r6 : std_logic;   -- NOR network nodes
begin
  ---------------- NAND only ----------------
  -- NOT A = A NAND A
  g1: entity work.dl_nand2 port map (a, a, nand_not);
  -- A AND B = NOT(A NAND B)
  g2: entity work.dl_nand2 port map (a, b, n1);
  g3: entity work.dl_nand2 port map (n1, n1, nand_and);
  -- A OR B = (NOT A) NAND (NOT B)
  g4: entity work.dl_nand2 port map (a, a, n2);
  g5: entity work.dl_nand2 port map (b, b, n3);
  g6: entity work.dl_nand2 port map (n2, n3, nand_or);
  -- A XOR B with four NAND gates
  g7: entity work.dl_nand2 port map (a, b, n4);
  g8: entity work.dl_nand2 port map (a, n4, n5);
  g9: entity work.dl_nand2 port map (b, n4, n6);
  g10: entity work.dl_nand2 port map (n5, n6, nand_xor);

  ---------------- NOR only -----------------
  -- NOT A = A NOR A
  h1: entity work.dl_nor2 port map (a, a, nor_not);
  -- A OR B = NOT(A NOR B)
  h2: entity work.dl_nor2 port map (a, b, r1);
  h3: entity work.dl_nor2 port map (r1, r1, nor_or);
  -- A AND B = (NOT A) NOR (NOT B)
  h4: entity work.dl_nor2 port map (a, a, r2);
  h5: entity work.dl_nor2 port map (b, b, r3);
  h6: entity work.dl_nor2 port map (r2, r3, nor_and);
  -- A XOR B with five NOR gates (XNOR from four, then invert)
  h7: entity work.dl_nor2 port map (a, b, r4);
  h8: entity work.dl_nor2 port map (a, r4, r5);
  h9: entity work.dl_nor2 port map (b, r4, r6);
  xnor_blk: block
    signal xn : std_logic;
  begin
    h11: entity work.dl_nor2 port map (r5, r6, xn);    -- xn = A XNOR B
    h12: entity work.dl_nor2 port map (xn, xn, nor_xor);
  end block;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_universal_gates_tb is
end entity;

architecture sim of dl_universal_gates_tb is
  signal a, b : std_logic := '0';
  signal nd_not, nd_and, nd_or, nd_xor, nr_not, nr_and, nr_or, nr_xor : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_universal_gates
    port map (a, b, nd_not, nd_and, nd_or, nd_xor, nr_not, nr_and, nr_or, nr_xor);

  stim: process
    variable errors : natural := 0;
    constant v : std_logic_vector(0 to 1) := "01";
  begin
    print("A B | NAND-only: NOT AND OR XOR | NOR-only: NOT AND OR XOR");
    for i in 0 to 1 loop
      for j in 0 to 1 loop
        a <= v(i); b <= v(j);
        wait for 10 ns;
        print(to_string(a) & " " & to_string(b) & " |            " &
              to_string(nd_not) & "   " & to_string(nd_and) & "   " &
              to_string(nd_or) & "  " & to_string(nd_xor) & "  |           " &
              to_string(nr_not) & "   " & to_string(nr_and) & "   " &
              to_string(nr_or) & "  " & to_string(nr_xor));
        if nd_not /= not a or nd_and /= (a and b) or nd_or /= (a or b) or
           nd_xor /= (a xor b) or nr_not /= not a or nr_and /= (a and b) or
           nr_or /= (a or b) or nr_xor /= (a xor b) then
          errors := errors + 1;
          report "universal gate mismatch" severity error;
        end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: NAND-only and NOR-only circuits are correct");
    else print("FAIL: " & integer'image(errors) & " mismatches"); end if;
    wait;
  end process;
end architecture;
