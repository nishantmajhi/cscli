-- Course: CSC384 Computer Hardware Design
-- Unit 3: Arithmetic for Computers - Addition (faster addition: carry lookahead)
-- 16-bit two-level carry-lookahead adder (Patterson & Hennessy Appendix B):
-- each bit makes generate gi = ai.bi and propagate pi = ai + bi; a 4-bit
-- CLA block computes its carries and block signals P, G; a second-level
-- lookahead unit computes the carries into the four blocks
--   C1 = G0 + P0.c0,  C2 = G1 + P1.G0 + P1.P0.c0, ...
-- Compared with a ripple-carry adder over random and corner-case operands.
-- Run: ghdl -a --std=08 chd_carry_lookahead_adder.vhd && ghdl -e --std=08 chd_carry_lookahead_adder_tb
--      && ghdl -r --std=08 chd_carry_lookahead_adder_tb

library ieee;
use ieee.std_logic_1164.all;

-- 4-bit carry-lookahead block
entity chd_cla4 is
  port (a, b : in std_logic_vector(3 downto 0); cin : in std_logic;
        s : out std_logic_vector(3 downto 0); pg, gg : out std_logic);
end entity;
architecture rtl of chd_cla4 is
  signal g, p : std_logic_vector(3 downto 0);
  signal c : std_logic_vector(3 downto 0);
begin
  g <= a and b;
  p <= a or b;
  c(0) <= cin;
  c(1) <= g(0) or (p(0) and cin);
  c(2) <= g(1) or (p(1) and g(0)) or (p(1) and p(0) and cin);
  c(3) <= g(2) or (p(2) and g(1)) or (p(2) and p(1) and g(0)) or (p(2) and p(1) and p(0) and cin);
  s <= a xor b xor c;
  pg <= p(3) and p(2) and p(1) and p(0);                       -- block propagate
  gg <= g(3) or (p(3) and g(2)) or (p(3) and p(2) and g(1)) or  -- block generate
        (p(3) and p(2) and p(1) and g(0));
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity chd_carry_lookahead_adder is
  port (a, b : in std_logic_vector(15 downto 0); c0 : in std_logic;
        s : out std_logic_vector(15 downto 0); c16 : out std_logic);
end entity;
architecture structural of chd_carry_lookahead_adder is
  signal pb, gb : std_logic_vector(3 downto 0);   -- block P and G
  signal cb : std_logic_vector(4 downto 0);       -- carries into each block
begin
  blocks: for i in 0 to 3 generate
    u: entity work.chd_cla4 port map (a(4*i+3 downto 4*i), b(4*i+3 downto 4*i), cb(i),
                                      s(4*i+3 downto 4*i), pb(i), gb(i));
  end generate;
  -- second-level lookahead unit
  cb(0) <= c0;
  cb(1) <= gb(0) or (pb(0) and c0);
  cb(2) <= gb(1) or (pb(1) and gb(0)) or (pb(1) and pb(0) and c0);
  cb(3) <= gb(2) or (pb(2) and gb(1)) or (pb(2) and pb(1) and gb(0)) or (pb(2) and pb(1) and pb(0) and c0);
  cb(4) <= gb(3) or (pb(3) and gb(2)) or (pb(3) and pb(2) and gb(1)) or
           (pb(3) and pb(2) and pb(1) and gb(0)) or (pb(3) and pb(2) and pb(1) and pb(0) and c0);
  c16 <= cb(4);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_carry_lookahead_adder_tb is
end entity;

architecture sim of chd_carry_lookahead_adder_tb is
  signal a, b, s : std_logic_vector(15 downto 0) := (others => '0');
  signal c0, c16 : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.chd_carry_lookahead_adder port map (a, b, c0, s, c16);

  stim: process
    variable lfsr : std_logic_vector(31 downto 0) := x"1234ABCD";
    variable errors : natural := 0;
    variable expect : unsigned(16 downto 0);
    procedure check(x, y : std_logic_vector(15 downto 0); ci : std_logic; show : boolean) is
    begin
      a <= x; b <= y; c0 <= ci; wait for 1 ns;
      expect := ('0' & unsigned(x)) + ('0' & unsigned(y)) + ("0000000000000000" & ci);
      if show then
        print(to_hstring(x) & " + " & to_hstring(y) & " + " & to_string(ci) & " = " & to_string(c16) &
              " " & to_hstring(s));
      end if;
      if unsigned(c16 & s) /= expect then errors := errors + 1; report "CLA sum wrong" severity error; end if;
    end procedure;
  begin
    check(x"FFFF", x"0001", '0', true);       -- carry ripples through every block
    check(x"7FFF", x"7FFF", '1', true);
    check(x"1234", x"4321", '0', true);
    check(x"8000", x"8000", '0', true);
    for t in 1 to 3000 loop                    -- random operands from a 32-bit LFSR
      for k in 1 to 32 loop
        lfsr := lfsr(30 downto 0) & (lfsr(31) xor lfsr(21) xor lfsr(1) xor lfsr(0));
      end loop;
      check(lfsr(31 downto 16), lfsr(15 downto 0), lfsr(5), false);
    end loop;
    print("3000 random additions compared with integer addition");
    if errors = 0 then print("PASS: 16-bit carry-lookahead adder verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
