-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Design with Multiplexers
-- Implements F(A,B,C) = sum m(1,3,5,6) with a 4:1 multiplexer: B and C drive
-- the select lines and the data inputs are 0, 1, A or A' (from the
-- implementation table). Also F(A,B,C,D) = sum m(0,1,3,4,8,9,15) with an 8:1
-- mux (A,B,C select, inputs D/D'/0/1). The testbench checks both against
-- their minterm lists.
-- Run: ghdl -a --std=08 dl_mux_function_implementation.vhd
--      && ghdl -e --std=08 dl_mux_function_implementation_tb && ghdl -r --std=08 dl_mux_function_implementation_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_mux_function_implementation is
  port (a, b, c, d : in std_logic;
        f3 : out std_logic;     -- F(A,B,C)   = sum m(1,3,5,6)
        f4 : out std_logic);    -- F(A,B,C,D) = sum m(0,1,3,4,8,9,15)
end entity;

architecture mux_based of dl_mux_function_implementation is
  signal i4 : std_logic_vector(3 downto 0);
  signal i8 : std_logic_vector(7 downto 0);
begin
  -- 3-variable function on a 4:1 mux, selects = B C, residue variable A
  --   BC=00: m0,m4 -> none        -> 0
  --   BC=01: m1,m5 -> both        -> 1
  --   BC=10: m2,m6 -> only m6     -> A
  --   BC=11: m3,m7 -> only m3     -> A'
  i4 <= (3 => not a, 2 => a, 1 => '1', 0 => '0');
  f3 <= i4(to_integer(unsigned'(b & c)));

  -- 4-variable function on an 8:1 mux, selects = A B C, residue variable D
  --   ABC=000: m0,m1 -> 1     ABC=001: m3 -> D     ABC=010: m4 -> D'
  --   ABC=011: none  -> 0     ABC=100: m8,m9 -> 1  ABC=101: none -> 0
  --   ABC=110: none  -> 0     ABC=111: m15 -> D
  i8 <= (0 => '1', 1 => d, 2 => not d, 3 => '0', 4 => '1', 5 => '0', 6 => '0', 7 => d);
  f4 <= i8(to_integer(unsigned'(a & b & c)));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_mux_function_implementation_tb is
end entity;

architecture sim of dl_mux_function_implementation_tb is
  signal a, b, c, d, f3, f4 : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_mux_function_implementation port map (a, b, c, d, f3, f4);

  stim: process
    constant M3 : std_logic_vector(0 to 7)  := "01010110";          -- m1,3,5,6
    constant M4 : std_logic_vector(0 to 15) := "1101100011000001";  -- m0,1,3,4,8,9,15
    variable v : unsigned(3 downto 0);
    variable errors : natural := 0;
  begin
    print("A B C D | F3 F4");
    for i in 0 to 15 loop
      v := to_unsigned(i, 4);
      a <= v(3); b <= v(2); c <= v(1); d <= v(0);
      wait for 5 ns;
      print(to_string(a) & " " & to_string(b) & " " & to_string(c) & " " & to_string(d) &
            " |  " & to_string(f3) & "  " & to_string(f4));
      if f3 /= M3(i / 2) or f4 /= M4(i) then
        errors := errors + 1; report "function mismatch at " & integer'image(i) severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: both functions realised correctly with multiplexers");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
