-- Course: CSC213 Computer Architecture
-- Unit 2: Arithmetic Microoperations - Arithmetic Circuit
-- Mano's 4-bit arithmetic circuit: a parallel adder whose B-input passes
-- through 4:1 muxes selecting B, B', 0 or all 1s (S1 S0), plus carry-in Cin.
--  S1S0 Cin : 000 A+B, 001 A+B+1, 010 A+B', 011 A-B, 100 A, 101 A+1,
--             110 A-1, 111 A (transfer)
-- Run: ghdl -a --std=08 ca_arithmetic_circuit.vhd && ghdl -e --std=08 ca_arithmetic_circuit_tb
--      && ghdl -r --std=08 ca_arithmetic_circuit_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_arithmetic_circuit is
  port (a, b : in std_logic_vector(3 downto 0);
        s    : in std_logic_vector(1 downto 0);
        cin  : in std_logic;
        d    : out std_logic_vector(3 downto 0);
        cout : out std_logic);
end entity;

architecture rtl of ca_arithmetic_circuit is
  signal y : std_logic_vector(3 downto 0);
  signal c : std_logic_vector(4 downto 0);
begin
  -- the 4:1 multiplexer in front of each full adder's Y input
  with s select
    y <= b         when "00",
         not b     when "01",
         "0000"    when "10",
         "1111"    when others;

  -- 4-bit ripple-carry parallel adder: D = A + Y + Cin
  c(0) <= cin;
  fa: for i in 0 to 3 generate
    d(i)   <= a(i) xor y(i) xor c(i);
    c(i+1) <= (a(i) and y(i)) or (c(i) and (a(i) xor y(i)));
  end generate;
  cout <= c(4);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_arithmetic_circuit_tb is
end entity;

architecture sim of ca_arithmetic_circuit_tb is
  signal a, b, d : std_logic_vector(3 downto 0) := "0000";
  signal s : std_logic_vector(1 downto 0) := "00";
  signal cin, cout : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  type names_t is array (0 to 7) of string(1 to 18);
  constant NAMES : names_t := ("Add      D=A+B    ", "Add+1    D=A+B+1  ", "A+B'     D=A+B'   ",
                               "Subtract D=A+B'+1 ", "Transfer D=A      ", "Increment D=A+1   ",
                               "Decrement D=A-1   ", "Transfer D=A      ");
begin
  uut: entity work.ca_arithmetic_circuit port map (a, b, s, cin, d, cout);

  stim: process
    variable errors, sel : natural := 0;
    variable expected : integer;
  begin
    for op in 0 to 7 loop
      s <= std_logic_vector(to_unsigned(op / 2, 2));
      if op mod 2 = 1 then cin <= '1'; else cin <= '0'; end if;
      for i in 0 to 15 loop
        for j in 0 to 15 loop
          a <= std_logic_vector(to_unsigned(i, 4)); b <= std_logic_vector(to_unsigned(j, 4));
          wait for 1 ns;
          case op is
            when 0 => expected := i + j;
            when 1 => expected := i + j + 1;
            when 2 => expected := i + (15 - j);
            when 3 => expected := i - j;
            when 4 | 7 => expected := i;
            when 5 => expected := i + 1;
            when others => expected := i - 1;
          end case;
          if to_integer(unsigned(d)) /= expected mod 16 then
            errors := errors + 1; report "arithmetic circuit error" severity error;
          end if;
        end loop;
      end loop;
      a <= "1001"; b <= "0011"; wait for 1 ns;   -- A = 9, B = 3
      print("S1S0Cin=" & to_string(s) & to_string(cin) & "  " & NAMES(op) & "  A=9 B=3 -> D=" &
            to_string(d) & " (" & integer'image(to_integer(unsigned(d))) & ") Cout=" & to_string(cout));
    end loop;
    if errors = 0 then print("PASS: all eight arithmetic microoperations verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
