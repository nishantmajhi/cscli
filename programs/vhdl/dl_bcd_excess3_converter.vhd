-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Code Conversions (BCD <-> Excess-3)
-- BCD to Excess-3 using the K-map simplified equations from Mano
--   w = A + BC + BD, x = B'C + B'D + BC'D', y = CD + C'D', z = D'
-- and Excess-3 to BCD by subtracting 3. The testbench checks digits 0-9.
-- Run: ghdl -a --std=08 dl_bcd_excess3_converter.vhd && ghdl -e --std=08 dl_bcd_excess3_converter_tb
--      && ghdl -r --std=08 dl_bcd_excess3_converter_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_bcd_excess3_converter is
  port (bcd      : in  std_logic_vector(3 downto 0);   -- ABCD
        xs3      : out std_logic_vector(3 downto 0);   -- wxyz
        xs3_in   : in  std_logic_vector(3 downto 0);
        bcd_out  : out std_logic_vector(3 downto 0));
end entity;

architecture mixed of dl_bcd_excess3_converter is
  alias A : std_logic is bcd(3);
  alias B : std_logic is bcd(2);
  alias C : std_logic is bcd(1);
  alias D : std_logic is bcd(0);
begin
  -- gate-level BCD -> Excess-3 (combinations 10..15 are don't cares)
  xs3(3) <= A or (B and C) or (B and D);
  xs3(2) <= ((not B) and C) or ((not B) and D) or (B and (not C) and (not D));
  xs3(1) <= (C and D) or ((not C) and (not D));
  xs3(0) <= not D;

  -- behavioural Excess-3 -> BCD: subtract 0011
  bcd_out <= std_logic_vector(unsigned(xs3_in) - 3);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_bcd_excess3_converter_tb is
end entity;

architecture sim of dl_bcd_excess3_converter_tb is
  signal bcd, xs3, xs3_in, bcd_out : std_logic_vector(3 downto 0) := (others => '0');
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_bcd_excess3_converter port map (bcd, xs3, xs3_in, bcd_out);
  xs3_in <= xs3;   -- feed the encoder output back into the decoder

  stim: process
    variable errors : natural := 0;
  begin
    print("Digit BCD   Excess-3 BCD(back)");
    for d in 0 to 9 loop
      bcd <= std_logic_vector(to_unsigned(d, 4));
      wait for 10 ns;
      print("  " & integer'image(d) & "   " & to_string(bcd) & "  " & to_string(xs3) & "     " & to_string(bcd_out));
      if to_integer(unsigned(xs3)) /= d + 3 or bcd_out /= bcd then
        errors := errors + 1; report "conversion error at digit " & integer'image(d) severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: BCD <-> Excess-3 verified for digits 0-9");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
