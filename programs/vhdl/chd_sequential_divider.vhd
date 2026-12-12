-- Course: CSC384 Computer Hardware Design
-- Unit 3: Arithmetic for Computers - Division
-- Improved divider of Patterson & Hennessy Fig. 3.11: one 64-bit
-- Remainder register holds the dividend in its right half; each of 32 steps
-- shifts it left, subtracts the divisor from the left half and, if the
-- result is not negative, keeps it and shifts a 1 into the quotient bit,
-- otherwise restores. Quotient ends in the right half, remainder in the left.
-- Run: ghdl -a --std=08 chd_sequential_divider.vhd && ghdl -e --std=08 chd_sequential_divider_tb
--      && ghdl -r --std=08 chd_sequential_divider_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_sequential_divider is
  port (clk, rst, start : in std_logic;
        dividend, divisor : in unsigned(31 downto 0);
        quotient, remainder : out unsigned(31 downto 0);
        div_by_zero, done : out std_logic);
end entity;

architecture rtl of chd_sequential_divider is
  signal rem_reg : unsigned(63 downto 0) := (others => '0');
  signal dsor : unsigned(31 downto 0) := (others => '0');
  signal step : natural range 0 to 32 := 0;
  signal busy, fin, dz : std_logic := '0';
begin
  process (clk, rst)
    variable shifted : unsigned(64 downto 0);   -- one extra bit: the shifted-out MSB
    variable diff : unsigned(32 downto 0);
  begin
    if rst = '1' then busy <= '0'; fin <= '0';
    elsif rising_edge(clk) then
      if start = '1' and busy = '0' then
        rem_reg <= x"00000000" & dividend; dsor <= divisor; fin <= '0';
        if divisor = 0 then dz <= '1'; fin <= '1';
        else dz <= '0'; step <= 32; busy <= '1'; end if;
      elsif busy = '1' then
        shifted := rem_reg & '0';                 -- shift left
        if shifted(64 downto 32) >= ('0' & dsor) then
          diff := shifted(64 downto 32) - ('0' & dsor);
          rem_reg <= diff(31 downto 0) & shifted(31 downto 1) & '1';   -- quotient bit 1
        else
          rem_reg <= shifted(63 downto 0);        -- restore: keep the shifted value
        end if;
        step <= step - 1;
        if step = 1 then busy <= '0'; fin <= '1'; end if;
      end if;
    end if;
  end process;
  quotient <= rem_reg(31 downto 0); remainder <= rem_reg(63 downto 32);
  div_by_zero <= dz; done <= fin;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_sequential_divider_tb is
end entity;

architecture sim of chd_sequential_divider_tb is
  signal clk, rst, start, dz, fin : std_logic := '0';
  signal x, y, q, r : unsigned(31 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_sequential_divider port map (clk, rst, start, x, y, q, r, dz, fin);

  stim: process
    variable errors : natural := 0;
    variable lfsr : unsigned(31 downto 0) := x"0BADF00D";
    variable a, b : unsigned(31 downto 0);
    procedure divide(av, bv : unsigned(31 downto 0); show : boolean) is
    begin
      wait until falling_edge(clk); x <= av; y <= bv; start <= '1';
      wait until falling_edge(clk); start <= '0';
      while fin = '0' loop wait until falling_edge(clk); end loop;
      if bv = 0 then
        if show then print(integer'image(to_integer(av(30 downto 0))) & " / 0 -> divide-by-zero flag = " & to_string(dz)); end if;
        if dz /= '1' then errors := errors + 1; end if;
      else
        if show then
          print(to_hstring(av) & " / " & to_hstring(bv) & " = " & to_hstring(q) & " remainder " & to_hstring(r));
        end if;
        if q /= av / bv or r /= av mod bv then errors := errors + 1; report "division wrong" severity error; end if;
      end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    divide(to_unsigned(7, 32), to_unsigned(2, 32), true);        -- textbook 0111 / 0010
    divide(to_unsigned(1000000, 32), to_unsigned(37, 32), true);
    divide(x"FFFFFFFF", x"00010001", true);
    divide(x"FFFFFFFF", x"FFFFFFFE", true);     -- remainder needs all 32 bits
    divide(to_unsigned(55, 32), to_unsigned(0, 32), true);
    for t in 1 to 40 loop
      a := lfsr; lfsr := lfsr(30 downto 0) & (lfsr(31) xor lfsr(21) xor lfsr(1) xor lfsr(0));
      b := shift_right(lfsr, t mod 24);
      if b = 0 then b := to_unsigned(3, 32); end if;
      divide(a, b, false);
    end loop;
    print("40 random divisions also checked");
    if errors = 0 then print("PASS: sequential divider verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
