-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Decimal (BCD) Adder
-- One-digit BCD adder: add two BCD digits with a 4-bit binary adder; if the
-- sum is > 9 (K + Z8.Z4 + Z8.Z2) add 6 (0110) to correct it and set carry.
-- Run: ghdl -a --std=08 dl_bcd_adder.vhd && ghdl -e --std=08 dl_bcd_adder_tb
--      && ghdl -r --std=08 dl_bcd_adder_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_bcd_adder is
  port (a, b  : in  std_logic_vector(3 downto 0);   -- BCD digits 0..9
        cin   : in  std_logic;
        s     : out std_logic_vector(3 downto 0);   -- BCD sum digit
        cout  : out std_logic);                     -- decimal carry
end entity;

architecture rtl of dl_bcd_adder is
  signal z : unsigned(4 downto 0);                  -- K Z8 Z4 Z2 Z1 (binary sum)
  signal c : std_logic;
begin
  -- first 4-bit binary adder
  z <= ('0' & unsigned(a)) + ('0' & unsigned(b)) + ("0000" & cin);
  -- correction condition from the textbook: C = K + Z8.Z4 + Z8.Z2
  c <= z(4) or (z(3) and z(2)) or (z(3) and z(1));
  -- second adder adds 0110 when correction is needed
  s <= std_logic_vector(z(3 downto 0) + unsigned'('0' & c & c & '0'));
  cout <= c;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_bcd_adder_tb is
end entity;

architecture sim of dl_bcd_adder_tb is
  signal a, b, s : std_logic_vector(3 downto 0) := (others => '0');
  signal cin, cout : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_bcd_adder port map (a, b, cin, s, cout);

  stim: process
    variable errors, total, ci : natural := 0;
  begin
    for c in 0 to 1 loop
      for i in 0 to 9 loop
        for j in 0 to 9 loop
          a <= std_logic_vector(to_unsigned(i, 4));
          b <= std_logic_vector(to_unsigned(j, 4));
          if c = 1 then cin <= '1'; else cin <= '0'; end if;
          wait for 5 ns;
          total := i + j + c;
          if cout = '1' then ci := 1; else ci := 0; end if;
          if ci * 10 + to_integer(unsigned(s)) /= total or to_integer(unsigned(s)) > 9 then
            errors := errors + 1;
            report "BCD adder wrong for " & integer'image(i) & "+" & integer'image(j) severity error;
          end if;
          if c = 0 and ((i = 4 and j = 5) or (i = 7 and j = 8) or (i = 9 and j = 9)) then
            print(integer'image(i) & " + " & integer'image(j) & " = BCD " & to_string(cout) &
                  " " & to_string(s) & "  (decimal " & integer'image(total) & ")");
          end if;
        end loop;
      end loop;
    end loop;
    if errors = 0 then print("PASS: all 200 BCD digit additions correct");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
