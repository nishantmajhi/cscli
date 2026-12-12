-- Course: CSC213 Computer Architecture
-- Unit 7: Computer Arithmetic - Division of Signed-Magnitude Data, Divide Overflow
-- Sequential divider for signed-magnitude numbers: a 14-bit dividend
-- magnitude (A & Q) is divided by a 7-bit divisor magnitude B. Divide
-- overflow (DVF) is flagged first if A >= B (quotient would not fit, this
-- includes division by zero). Then n = 7 times: shift EAQ left, subtract B,
-- set Qn = 1 if the result is non-negative, otherwise restore A.
-- Quotient sign = As xor Bs; remainder sign = sign of the dividend.
-- Run: ghdl -a --std=08 ca_division_restoring.vhd && ghdl -e --std=08 ca_division_restoring_tb
--      && ghdl -r --std=08 ca_division_restoring_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_division_restoring is
  port (clk, rst, start : in std_logic;
        ds  : in std_logic;  dividend : in unsigned(13 downto 0);   -- sign, magnitude
        vs  : in std_logic;  divisor  : in unsigned(6 downto 0);
        qs  : out std_logic; quotient  : out unsigned(6 downto 0);
        rsg : out std_logic; remainder : out unsigned(6 downto 0);
        dvf, done : out std_logic);
end entity;

architecture rtl of ca_division_restoring is
  signal a, q, b : unsigned(6 downto 0) := (others => '0');
  signal sc : natural range 0 to 7 := 0;
  signal running, fin, ovf, sq, sr : std_logic := '0';
begin
  process (clk, rst)
    variable ea : unsigned(7 downto 0);
    variable diff : unsigned(7 downto 0);
  begin
    if rst = '1' then
      running <= '0'; fin <= '0'; ovf <= '0';
    elsif rising_edge(clk) then
      if start = '1' and running = '0' then
        fin <= '0'; ovf <= '0';
        sq <= ds xor vs; sr <= ds;
        if dividend(13 downto 7) >= divisor then   -- A >= B: divide overflow
          ovf <= '1'; fin <= '1';
        else
          a <= dividend(13 downto 7); q <= dividend(6 downto 0); b <= divisor;
          sc <= 7; running <= '1';
        end if;
      elsif running = '1' then
        ea := a & q(6);                             -- shl EAQ
        diff := ea - ('0' & b);                     -- EA <- EA - B
        if ea >= ('0' & b) then
          a <= diff(6 downto 0); q <= q(5 downto 0) & '1';   -- Qn <- 1
        else
          a <= ea(6 downto 0);   q <= q(5 downto 0) & '0';   -- restore A
        end if;
        sc <= sc - 1;
        if sc = 1 then running <= '0'; fin <= '1'; end if;
      end if;
    end if;
  end process;
  quotient <= q; remainder <= a; qs <= sq; rsg <= sr; dvf <= ovf; done <= fin;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_division_restoring_tb is
end entity;

architecture sim of ca_division_restoring_tb is
  signal clk, rst, start, ds, vs, qs, rsg, dvf, fin : std_logic := '0';
  signal dividend : unsigned(13 downto 0) := (others => '0');
  signal divisor, quotient, remainder : unsigned(6 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_division_restoring
    port map (clk, rst, start, ds, dividend, vs, divisor, qs, quotient, rsg, remainder, dvf, fin);

  stim: process
    variable errors, count : natural := 0;
    procedure divide(x, y : integer; show : boolean) is
      variable eq, er : integer;
      variable sgn_q : std_logic;
    begin
      wait until falling_edge(clk);
      if x < 0 then ds <= '1'; else ds <= '0'; end if;
      if y < 0 then vs <= '1'; else vs <= '0'; end if;
      dividend <= to_unsigned(abs x, 14); divisor <= to_unsigned(abs y, 7); start <= '1';
      wait until falling_edge(clk); start <= '0';
      if fin /= '1' then wait until fin = '1'; end if;   -- overflow finishes at once
      wait for 1 ns;
      count := count + 1;
      if y = 0 or abs x / 128 >= abs y then           -- overflow expected
        if show then print(integer'image(x) & " / " & integer'image(y) & " -> divide overflow DVF=" & to_string(dvf)); end if;
        if dvf /= '1' then errors := errors + 1; report "DVF missed" severity error; end if;
      else
        eq := abs x / abs y; er := abs x mod abs y;
        if (x < 0) /= (y < 0) then sgn_q := '1'; else sgn_q := '0'; end if;
        if show then
          print(integer'image(x) & " / " & integer'image(y) & " -> quotient " & to_string(qs) & " " &
                to_string(quotient) & " (" & integer'image(to_integer(quotient)) & "), remainder " &
                to_string(rsg) & " " & to_string(remainder) & " (" & integer'image(to_integer(remainder)) & ")");
        end if;
        if dvf /= '0' or to_integer(quotient) /= eq or to_integer(remainder) /= er or qs /= sgn_q then
          errors := errors + 1; report "division wrong" severity error;
        end if;
      end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    divide(448, 17, true);
    divide(-1000, 9, true);
    divide(500, -100, true);
    divide(5000, 30, true);       -- quotient > 127: overflow
    divide(100, 0, true);         -- divide by zero
    for x in 0 to 16383 loop
      if x mod 97 = 0 then
        for y in 1 to 127 loop
          if y mod 5 = 1 then divide(x, y, false); end if;
        end loop;
      end if;
    end loop;
    print(integer'image(count) & " divisions checked");
    if errors = 0 then print("PASS: restoring division with divide overflow verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
