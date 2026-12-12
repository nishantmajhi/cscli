-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Adders
-- Full adder in two styles: (1) dataflow equations S = A^B^Cin,
-- Cout = AB + Cin(A^B); (2) structural, from two half adders and an OR gate.
-- The testbench checks both against A + B + Cin for all 8 inputs.
-- Run: ghdl -a --std=08 dl_full_adder.vhd && ghdl -e --std=08 dl_full_adder_tb
--      && ghdl -r --std=08 dl_full_adder_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_fa_half_adder is
  port (a, b : in std_logic; s, c : out std_logic);
end entity;
architecture dataflow of dl_fa_half_adder is
begin
  s <= a xor b;
  c <= a and b;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_full_adder is
  port (a, b, cin : in std_logic; sum, cout : out std_logic);
end entity;

-- Style 1: Boolean equations
architecture dataflow of dl_full_adder is
begin
  sum  <= a xor b xor cin;
  cout <= (a and b) or (cin and (a xor b));
end architecture;

-- Style 2: two half adders + OR gate
architecture structural of dl_full_adder is
  signal s1, c1, c2 : std_logic;
begin
  ha1: entity work.dl_fa_half_adder port map (a => a,  b => b,   s => s1,  c => c1);
  ha2: entity work.dl_fa_half_adder port map (a => s1, b => cin, s => sum, c => c2);
  cout <= c1 or c2;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_full_adder_tb is
end entity;

architecture sim of dl_full_adder_tb is
  signal a, b, cin : std_logic := '0';
  signal s1, c1, s2, c2 : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  -- the same entity, two different architectures
  uut1: entity work.dl_full_adder(dataflow)   port map (a, b, cin, s1, c1);
  uut2: entity work.dl_full_adder(structural) port map (a, b, cin, s2, c2);

  stim: process
    variable v : unsigned(2 downto 0);
    variable expected, errors : natural := 0;
  begin
    print("A B Cin | Cout S (dataflow) | Cout S (structural)");
    for i in 0 to 7 loop
      v := to_unsigned(i, 3);
      a <= v(2); b <= v(1); cin <= v(0);
      wait for 10 ns;
      expected := to_integer(v(2 downto 2)) + to_integer(v(1 downto 1)) + to_integer(v(0 downto 0));
      print(to_string(a) & " " & to_string(b) & "  " & to_string(cin) & "  |  " &
            to_string(c1) & "   " & to_string(s1) & "              |  " &
            to_string(c2) & "   " & to_string(s2));
      if to_integer(unsigned'(c1 & s1)) /= expected or to_integer(unsigned'(c2 & s2)) /= expected then
        errors := errors + 1;
        report "full adder wrong for input " & integer'image(i) severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: both full adder architectures verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
