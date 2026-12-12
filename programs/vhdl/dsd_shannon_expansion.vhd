-- Course: CSC417 Digital System Design
-- Unit 2: Review of Boolean Algebra - Shannon's Expansion
-- Shannon's expansion F = x'.F(x=0) + x.F(x=1): the function
-- F(A,B,C,D) = AB'C + A'CD + BCD' + AB'D' is expanded about A (cofactors
-- F0 = CD + BCD', F1 = B'C + BCD' + B'D') and realised with one 2:1 mux;
-- expanding again about B gives a 4:1 mux tree. The testbench proves all
-- three realisations equal for all 16 inputs.
-- Run: ghdl -a --std=08 dsd_shannon_expansion.vhd && ghdl -e --std=08 dsd_shannon_expansion_tb
--      && ghdl -r --std=08 dsd_shannon_expansion_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_shannon_expansion is
  port (a, b, c, d : in std_logic;
        f_direct, f_mux2, f_mux4 : out std_logic);
end entity;

architecture dataflow of dsd_shannon_expansion is
  signal f0, f1 : std_logic;                  -- cofactors with respect to A
  signal f00, f01, f10, f11 : std_logic;      -- cofactors with respect to A and B
begin
  f_direct <= (a and not b and c) or (not a and c and d) or (b and c and not d) or (a and not b and not d);

  -- expansion about A
  f0 <= (c and d) or (b and c and not d);                     -- F(A=0)
  f1 <= (not b and c) or (b and c and not d) or (not b and not d);  -- F(A=1)
  f_mux2 <= f0 when a = '0' else f1;                          -- 2:1 mux, A = select

  -- expansion about A and B: four cofactors in C, D only
  f00 <= c and d;                 -- A=0 B=0
  f01 <= c;                       -- A=0 B=1 : CD + CD' = C
  f10 <= c or not d;              -- A=1 B=0 : C + D'
  f11 <= c and not d;             -- A=1 B=1 : CD'
  with std_logic_vector'(a & b) select
    f_mux4 <= f00 when "00", f01 when "01", f10 when "10", f11 when others;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_shannon_expansion_tb is
end entity;

architecture sim of dsd_shannon_expansion_tb is
  signal a, b, c, d, fd, f2, f4 : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dsd_shannon_expansion port map (a, b, c, d, fd, f2, f4);
  stim: process
    variable v : unsigned(3 downto 0);
    variable errors : natural := 0;
  begin
    print("ABCD | F  mux2 mux4");
    for i in 0 to 15 loop
      v := to_unsigned(i, 4);
      a <= v(3); b <= v(2); c <= v(1); d <= v(0); wait for 1 ns;
      print(to_string(std_logic_vector(v)) & " | " & to_string(fd) & "   " & to_string(f2) & "    " & to_string(f4));
      if f2 /= fd or f4 /= fd then errors := errors + 1; report "expansion differs" severity error; end if;
    end loop;
    if errors = 0 then print("PASS: Shannon expansions equal the original function");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
