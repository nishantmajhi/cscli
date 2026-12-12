-- Course: CSC213 Computer Architecture
-- Unit 2: Arithmetic Microoperations - Binary Incrementer
-- 4-bit binary incrementer (A <- A + 1) built from a chain of four half
-- adders: the first has its second input tied to 1, each carry feeds the next.
-- Run: ghdl -a --std=08 ca_binary_incrementer.vhd && ghdl -e --std=08 ca_binary_incrementer_tb
--      && ghdl -r --std=08 ca_binary_incrementer_tb

library ieee;
use ieee.std_logic_1164.all;

entity ca_inc_half_adder is
  port (x, y : in std_logic; s, c : out std_logic);
end entity;
architecture rtl of ca_inc_half_adder is
begin
  s <= x xor y; c <= x and y;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity ca_binary_incrementer is
  port (a : in std_logic_vector(3 downto 0);
        s : out std_logic_vector(3 downto 0);
        c4 : out std_logic);
end entity;
architecture structural of ca_binary_incrementer is
  signal c : std_logic_vector(4 downto 0);
begin
  c(0) <= '1';                                  -- the "+1"
  ha: for i in 0 to 3 generate
    h: entity work.ca_inc_half_adder port map (a(i), c(i), s(i), c(i+1));
  end generate;
  c4 <= c(4);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_binary_incrementer_tb is
end entity;

architecture sim of ca_binary_incrementer_tb is
  signal a, s : std_logic_vector(3 downto 0) := "0000";
  signal c4 : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.ca_binary_incrementer port map (a, s, c4);
  stim: process
    variable errors : natural := 0;
  begin
    print("A    | C4 S");
    for i in 0 to 15 loop
      a <= std_logic_vector(to_unsigned(i, 4)); wait for 1 ns;
      print(to_string(a) & " | " & to_string(c4) & "  " & to_string(s));
      if to_integer(unsigned'(c4 & unsigned(s))) /= i + 1 then
        errors := errors + 1; report "incrementer error" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: binary incrementer verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
