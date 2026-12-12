-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Code Conversions (Unit 1: Gray code)
-- 4-bit binary-to-Gray (G3 = B3, Gi = Bi+1 xor Bi) and Gray-to-binary
-- (B3 = G3, Bi = Bi+1 xor Gi) converters. The testbench chains them, checks
-- the round trip, and checks that successive Gray codes differ in one bit.
-- Run: ghdl -a --std=08 dl_binary_gray_converter.vhd && ghdl -e --std=08 dl_binary_gray_converter_tb
--      && ghdl -r --std=08 dl_binary_gray_converter_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_binary_to_gray is
  port (b : in std_logic_vector(3 downto 0); g : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of dl_binary_to_gray is
begin
  g(3) <= b(3);
  g(2) <= b(3) xor b(2);
  g(1) <= b(2) xor b(1);
  g(0) <= b(1) xor b(0);
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_gray_to_binary is
  port (g : in std_logic_vector(3 downto 0); b : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of dl_gray_to_binary is
  signal bi : std_logic_vector(3 downto 0);
begin
  bi(3) <= g(3);
  bi(2) <= bi(3) xor g(2);
  bi(1) <= bi(2) xor g(1);
  bi(0) <= bi(1) xor g(0);
  b <= bi;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- wrapper so the file has a top entity named after the file
entity dl_binary_gray_converter is
  port (bin_in : in std_logic_vector(3 downto 0);
        gray   : out std_logic_vector(3 downto 0);
        bin_back : out std_logic_vector(3 downto 0));
end entity;
architecture structural of dl_binary_gray_converter is
  signal g : std_logic_vector(3 downto 0);
begin
  u1: entity work.dl_binary_to_gray port map (bin_in, g);
  u2: entity work.dl_gray_to_binary port map (g, bin_back);
  gray <= g;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_binary_gray_converter_tb is
end entity;

architecture sim of dl_binary_gray_converter_tb is
  signal b, g, bb : std_logic_vector(3 downto 0) := (others => '0');
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function ones(x : std_logic_vector) return natural is
    variable n : natural := 0;
  begin
    for i in x'range loop
      if x(i) = '1' then n := n + 1; end if;
    end loop;
    return n;
  end function;
begin
  uut: entity work.dl_binary_gray_converter port map (b, g, bb);

  stim: process
    variable prev : std_logic_vector(3 downto 0);
    variable errors : natural := 0;
  begin
    print("Dec Binary Gray  Back");
    for i in 0 to 15 loop
      b <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      print(integer'image(i) & HT & to_string(b) & "  " & to_string(g) & "  " & to_string(bb));
      if bb /= b then
        errors := errors + 1; report "round trip failed" severity error;
      end if;
      if i > 0 and ones(g xor prev) /= 1 then
        errors := errors + 1; report "adjacent Gray codes differ in more than one bit" severity error;
      end if;
      prev := g;
    end loop;
    if errors = 0 then print("PASS: Gray code conversions verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
