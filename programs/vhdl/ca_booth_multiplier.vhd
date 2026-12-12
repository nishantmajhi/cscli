-- Course: CSC213 Computer Architecture
-- Unit 7: Computer Arithmetic - Booth Multiplication Algorithm
-- Sequential 8-bit Booth multiplier for signed 2's complement numbers, using
-- Mano's registers: BR (multiplicand), QR (multiplier), AC, Qn+1 and the
-- sequence counter SC. Each step inspects Qn Qn+1: 10 -> AC <- AC - BR,
-- 01 -> AC <- AC + BR, then arithmetic shift right AC & QR & Qn+1.
-- The product is AC & QR (16 bits) after n = 8 steps. AC and BR get one
-- extra sign bit so that subtracting BR = -128 cannot overflow.
-- Run: ghdl -a --std=08 ca_booth_multiplier.vhd && ghdl -e --std=08 ca_booth_multiplier_tb
--      && ghdl -r --std=08 ca_booth_multiplier_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_booth_multiplier is
  port (clk, rst, start : in std_logic;
        multiplicand, multiplier : in signed(7 downto 0);
        product : out signed(15 downto 0);
        busy, done : out std_logic);
end entity;

architecture rtl of ca_booth_multiplier is
  signal br, ac : signed(8 downto 0) := (others => '0');   -- 9 bits: extra sign bit
  signal qr : signed(7 downto 0) := (others => '0');
  signal qn1 : std_logic := '0';
  signal sc  : natural range 0 to 8 := 0;
  signal running, finished : std_logic := '0';
begin
  process (clk, rst)
    variable a : signed(8 downto 0);
    variable q : signed(7 downto 0);
  begin
    if rst = '1' then
      running <= '0'; finished <= '0';
    elsif rising_edge(clk) then
      if start = '1' and running = '0' then
        br <= resize(multiplicand, 9); qr <= multiplier;      -- initialise
        ac <= (others => '0'); qn1 <= '0'; sc <= 8;
        running <= '1'; finished <= '0';
      elsif running = '1' then
        a := ac; q := qr;
        case std_logic_vector'(q(0) & qn1) is
          when "10"   => a := a - br;              -- first 1 of a string of 1s
          when "01"   => a := a + br;              -- first 0 after a string of 1s
          when others => null;
        end case;
        -- ashr (AC & QR & Qn+1): sign of AC is kept
        qn1 <= q(0);
        qr  <= a(0) & q(7 downto 1);
        ac  <= a(8) & a(8 downto 1);
        sc  <= sc - 1;
        if sc = 1 then running <= '0'; finished <= '1'; end if;
      end if;
    end if;
  end process;
  product <= ac(7 downto 0) & qr;
  busy <= running; done <= finished;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_booth_multiplier_tb is
end entity;

architecture sim of ca_booth_multiplier_tb is
  signal clk, rst, start, busy, fin : std_logic := '0';
  signal x, y : signed(7 downto 0) := (others => '0');
  signal p : signed(15 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_booth_multiplier port map (clk, rst, start, x, y, p, busy, fin);

  stim: process
    variable errors, count : natural := 0;
    procedure multiply(a, b : integer; show : boolean) is
    begin
      wait until falling_edge(clk);
      x <= to_signed(a, 8); y <= to_signed(b, 8); start <= '1';
      wait until falling_edge(clk); start <= '0';
      wait until fin = '1'; wait for 1 ns;
      count := count + 1;
      if show then
        print(integer'image(a) & " x " & integer'image(b) & " = " & to_string(std_logic_vector(p)) &
              " = " & integer'image(to_integer(p)));
      end if;
      if to_integer(p) /= a * b then
        errors := errors + 1;
        report "Booth product wrong for " & integer'image(a) & "*" & integer'image(b) severity error;
      end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    multiply(-9, -13, true);     -- Mano's worked example: (-9) x (-13) = 117
    multiply(23, -5, true);
    multiply(-128, 127, true);
    multiply(-128, -128, true);
    multiply(0, 77, true);
    for a in -128 to 127 loop
      if a mod 9 = 0 then
        for b in -128 to 127 loop
          if b mod 13 = 0 then multiply(a, b, false); end if;
        end loop;
      end if;
    end loop;
    print(integer'image(count) & " multiplications checked");
    if errors = 0 then print("PASS: Booth multiplier verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
