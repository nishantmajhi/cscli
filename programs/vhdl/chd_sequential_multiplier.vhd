-- Course: CSC384 Computer Hardware Design
-- Unit 3: Arithmetic for Computers - Multiplication
-- The refined sequential multiplier of Patterson & Hennessy Fig. 3.5: a
-- 32-bit multiplicand register, a 32-bit ALU and a 64-bit product register
-- whose right half initially holds the multiplier. Each of 32 steps:
-- if Product[0] = 1 add the multiplicand to the left half, then shift the
-- whole product register right by one (carry goes into bit 63).
-- Unsigned; signed products are formed from magnitudes and the sign rule.
-- Run: ghdl -a --std=08 chd_sequential_multiplier.vhd && ghdl -e --std=08 chd_sequential_multiplier_tb
--      && ghdl -r --std=08 chd_sequential_multiplier_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_sequential_multiplier is
  port (clk, rst, start : in std_logic;
        multiplicand, multiplier : in unsigned(31 downto 0);
        product : out unsigned(63 downto 0);
        done    : out std_logic);
end entity;

architecture rtl of chd_sequential_multiplier is
  signal mcand : unsigned(31 downto 0) := (others => '0');
  signal prod  : unsigned(63 downto 0) := (others => '0');
  signal step  : natural range 0 to 32 := 0;
  signal busy, fin : std_logic := '0';
begin
  process (clk, rst)
    variable upper : unsigned(32 downto 0);     -- 33 bits: keeps the adder carry
  begin
    if rst = '1' then busy <= '0'; fin <= '0';
    elsif rising_edge(clk) then
      if start = '1' and busy = '0' then
        mcand <= multiplicand; prod <= x"00000000" & multiplier;
        step <= 32; busy <= '1'; fin <= '0';
      elsif busy = '1' then
        if prod(0) = '1' then
          upper := ('0' & prod(63 downto 32)) + ('0' & mcand);
        else
          upper := '0' & prod(63 downto 32);
        end if;
        prod <= upper & prod(31 downto 1);        -- shift right, carry enters at the top
        step <= step - 1;
        if step = 1 then busy <= '0'; fin <= '1'; end if;
      end if;
    end if;
  end process;
  product <= prod; done <= fin;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_sequential_multiplier_tb is
end entity;

architecture sim of chd_sequential_multiplier_tb is
  signal clk, rst, start, fin : std_logic := '0';
  signal x, y : unsigned(31 downto 0) := (others => '0');
  signal p : unsigned(63 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_sequential_multiplier port map (clk, rst, start, x, y, p, fin);

  stim: process
    variable errors, cycles : natural := 0;
    variable lfsr : unsigned(31 downto 0) := x"DEADBEEF";
    variable a, b : unsigned(31 downto 0);
    procedure mul(av, bv : unsigned(31 downto 0); show : boolean) is
    begin
      wait until falling_edge(clk); x <= av; y <= bv; start <= '1';
      wait until falling_edge(clk); start <= '0'; cycles := 1;
      while fin = '0' loop wait until falling_edge(clk); cycles := cycles + 1; end loop;
      if show then
        print(to_hstring(av) & " x " & to_hstring(bv) & " = " & to_hstring(p) & "  (" &
              integer'image(cycles) & " cycles)");
      end if;
      if p /= av * bv then errors := errors + 1; report "product wrong" severity error; end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    mul(to_unsigned(2, 32), to_unsigned(3, 32), true);         -- the textbook 0010 x 0011
    mul(to_unsigned(123456, 32), to_unsigned(654321, 32), true);
    mul(x"FFFFFFFF", x"FFFFFFFF", true);
    for t in 1 to 40 loop
      a := lfsr; lfsr := lfsr(30 downto 0) & (lfsr(31) xor lfsr(21) xor lfsr(1) xor lfsr(0));
      b := rotate_left(lfsr, 7) xor a;
      mul(a, b, false);
    end loop;
    print("40 random products also checked");
    if errors = 0 then print("PASS: sequential multiplier verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
