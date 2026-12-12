-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Adders
-- Half adder: Sum = A xor B, Carry = A and B. Testbench applies all four
-- input combinations and checks Sum/Carry against A + B.
-- Run: ghdl -a --std=08 dl_half_adder.vhd && ghdl -e --std=08 dl_half_adder_tb
--      && ghdl -r --std=08 dl_half_adder_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_half_adder is
  port (a, b : in std_logic; sum, carry : out std_logic);
end entity;

architecture dataflow of dl_half_adder is
begin
  sum   <= a xor b;
  carry <= a and b;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_half_adder_tb is
end entity;

architecture sim of dl_half_adder_tb is
  signal a, b, sum, carry : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_half_adder port map (a, b, sum, carry);

  stim: process
    variable inp : unsigned(1 downto 0);
    variable errors : natural := 0;
  begin
    print("A B | C S");
    for i in 0 to 3 loop
      inp := to_unsigned(i, 2);
      a <= inp(1); b <= inp(0);
      wait for 10 ns;
      print(to_string(a) & " " & to_string(b) & " | " & to_string(carry) & " " & to_string(sum));
      -- carry:sum read as a 2-bit number must equal a + b
      if to_integer(unsigned'(carry & sum)) /= to_integer(inp(1 downto 1)) + to_integer(inp(0 downto 0)) then
        errors := errors + 1;
        report "half adder wrong" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: half adder verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
