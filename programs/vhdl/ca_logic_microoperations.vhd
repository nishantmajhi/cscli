-- Course: CSC213 Computer Architecture
-- Unit 2: Logic Microoperations - Hardware Implementation and Applications
-- (1) The 16 logic functions of two variables, selected by a 4-bit code
-- (F = truth table column). (2) The textbook 4-function logic unit
-- (S1S0: AND, OR, XOR, complement). (3) Applications on register A using a
-- pattern in B: selective set, selective complement, selective clear, mask,
-- insert and clear, checked bit by bit in the testbench.
-- Run: ghdl -a --std=08 ca_logic_microoperations.vhd && ghdl -e --std=08 ca_logic_microoperations_tb
--      && ghdl -r --std=08 ca_logic_microoperations_tb

library ieee;
use ieee.std_logic_1164.all;

entity ca_logic_microoperations is
  port (a, b : in std_logic_vector(7 downto 0);
        f16  : in std_logic_vector(3 downto 0);    -- which of the 16 functions
        s    : in std_logic_vector(1 downto 0);    -- 4-function logic unit select
        y16  : out std_logic_vector(7 downto 0);
        y4   : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of ca_logic_microoperations is
begin
  -- 16 functions: bit i of the result is f16(index) where index = a(i)b(i).
  -- i.e. f16 is the output column of the truth table for xy = 11,10,01,00.
  sixteen: for i in 0 to 7 generate
    with std_logic_vector'(a(i) & b(i)) select
      y16(i) <= f16(0) when "00",
                f16(1) when "01",
                f16(2) when "10",
                f16(3) when others;
  end generate;

  -- the 4-function logic unit (one mux per bit in hardware)
  with s select
    y4 <= a and b when "00",
          a or b  when "01",
          a xor b when "10",
          not a   when others;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity ca_logic_microoperations_tb is
end entity;

architecture sim of ca_logic_microoperations_tb is
  signal a, b, y16, y4 : std_logic_vector(7 downto 0) := (others => '0');
  signal f16 : std_logic_vector(3 downto 0) := "0000";
  signal s : std_logic_vector(1 downto 0) := "00";
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.ca_logic_microoperations port map (a, b, f16, s, y16, y4);

  stim: process
    variable errors : natural := 0;
    procedure apply(code : std_logic_vector(3 downto 0); av, bv, exp : std_logic_vector(7 downto 0);
                    name : string) is
    begin
      a <= av; b <= bv; f16 <= code; wait for 1 ns;
      print(name & ": A=" & to_string(av) & " B=" & to_string(bv) & " -> " & to_string(y16));
      if y16 /= exp then errors := errors + 1; report name & " wrong" severity error; end if;
    end procedure;
  begin
    -- 4-function unit
    a <= "11001010"; b <= "10101100";
    for k in 0 to 3 loop
      case k is
        when 0 => s <= "00"; when 1 => s <= "01"; when 2 => s <= "10"; when others => s <= "11";
      end case;
      wait for 1 ns;
      print("logic unit S=" & to_string(s) & ": " & to_string(y4));
      case k is
        when 0 => if y4 /= (a and b) then errors := errors + 1; end if;
        when 1 => if y4 /= (a or b) then errors := errors + 1; end if;
        when 2 => if y4 /= (a xor b) then errors := errors + 1; end if;
        when others => if y4 /= not a then errors := errors + 1; end if;
      end case;
    end loop;

    -- applications (Mano Table 4-5 examples). Codes: OR=1110 AND=1000 XOR=0110 A.B'=0100
    apply("1110", "10101010", "11110000", "11111010", "selective set (A or B)     ");
    apply("0110", "10101010", "11110000", "01011010", "selective complement (xor) ");
    apply("0100", "10101010", "11110000", "00001010", "selective clear (A and B') ");
    apply("1000", "10101010", "00001111", "00001010", "mask (A and B)             ");
    apply("0110", "10101010", "10101010", "00000000", "clear (A xor A)            ");
    -- insert: mask the high nibble to 0, then OR in the new value 1001
    apply("1000", "01101010", "00001111", "00001010", "insert step 1: mask        ");
    apply("1110", "00001010", "10010000", "10011010", "insert step 2: OR new bits ");

    -- all 16 functions on the four input pairs: result must equal the code
    a <= "00001100"; b <= "00001010";        -- bits 3..0 give xy = 11, 10, 01, 00
    for code in 0 to 15 loop
      for i in 0 to 3 loop
        if code / (2 ** i) mod 2 = 1 then f16(i) <= '1'; else f16(i) <= '0'; end if;
      end loop;
      wait for 1 ns;
      if y16(3 downto 0) /= f16 then errors := errors + 1; report "16-function table error" severity error; end if;
    end loop;
    print("all 16 two-variable logic functions produced their truth-table columns");
    if errors = 0 then print("PASS: logic microoperations verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
