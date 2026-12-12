-- Course: CSC213 Computer Architecture
-- Unit 1: Data Representation - Representing Negative Numbers, Complements
-- Converts an 8-bit signed integer to signed-magnitude, 1's complement and
-- 2's complement form, and back to its value; also shows BCD and the range of
-- each representation. The testbench checks every value from -127 to +127.
-- Run: ghdl -a --std=08 ca_data_representation.vhd && ghdl -e --std=08 ca_data_representation_tb
--      && ghdl -r --std=08 ca_data_representation_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_data_representation is
  port (value       : in  integer range -127 to 127;
        sign_mag    : out std_logic_vector(7 downto 0);
        ones_comp   : out std_logic_vector(7 downto 0);
        twos_comp   : out std_logic_vector(7 downto 0);
        bcd         : out std_logic_vector(11 downto 0);  -- 3 BCD digits of |value|
        back_sm, back_1c, back_2c : out integer);         -- decoded back to integers
end entity;

architecture behavioral of ca_data_representation is
  signal sm, oc, tc : std_logic_vector(7 downto 0) := (others => '0');
begin
  process (value)
    variable mag : unsigned(6 downto 0);
    variable m   : natural;
  begin
    mag := to_unsigned(abs value, 7);
    if value < 0 then
      sm <= '1' & std_logic_vector(mag);                  -- sign bit + magnitude
      oc <= not ('0' & std_logic_vector(mag));            -- invert every bit
      tc <= std_logic_vector(unsigned(not ('0' & mag)) + 1);  -- 1's complement + 1
    else
      sm <= '0' & std_logic_vector(mag);
      oc <= '0' & std_logic_vector(mag);
      tc <= '0' & std_logic_vector(mag);
    end if;
    m := abs value;
    bcd <= std_logic_vector(to_unsigned(m / 100, 4)) &
           std_logic_vector(to_unsigned((m / 10) mod 10, 4)) &
           std_logic_vector(to_unsigned(m mod 10, 4));
  end process;
  sign_mag <= sm; ones_comp <= oc; twos_comp <= tc;

  -- decoding the three forms back to integer values
  back_sm <= -to_integer(unsigned(sm(6 downto 0))) when sm(7) = '1'
             else to_integer(unsigned(sm(6 downto 0)));
  back_1c <= -to_integer(unsigned(not oc)) when oc(7) = '1'
             else to_integer(unsigned(oc));
  back_2c <= to_integer(signed(tc));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity ca_data_representation_tb is
end entity;

architecture sim of ca_data_representation_tb is
  signal value : integer range -127 to 127 := 0;
  signal sm, oc, tc : std_logic_vector(7 downto 0) := (others => '0');
  signal bcd : std_logic_vector(11 downto 0);
  signal b1, b2, b3 : integer;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.ca_data_representation port map (value, sm, oc, tc, bcd, b1, b2, b3);

  stim: process
    variable errors : natural := 0;
  begin
    print("value | sign-magnitude | 1's complement | 2's complement | BCD of |value|");
    for v in -127 to 127 loop
      value <= v; wait for 1 ns;
      if b1 /= v or b2 /= v or b3 /= v then
        errors := errors + 1; report "representation error for " & integer'image(v) severity error;
      end if;
      if v = -13 or v = 13 or v = -1 or v = 0 or v = -127 or v = 100 then
        print(integer'image(v) & HT & "| " & to_string(sm) & "       | " & to_string(oc) &
              "       | " & to_string(tc) & "       | " & to_string(bcd));
      end if;
    end loop;
    print("ranges for 8 bits: sign-magnitude and 1's complement -127..+127 (two zeros),");
    print("                   2's complement -128..+127 (one zero)");
    if errors = 0 then print("PASS: all 255 values round-trip through every representation");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
