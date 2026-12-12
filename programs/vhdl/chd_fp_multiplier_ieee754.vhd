-- Course: CSC384 Computer Hardware Design
-- Unit 3: Arithmetic for Computers - Floating Point (IEEE 754 multiplication)
-- Combinational IEEE 754 single-precision multiplier following the steps of
-- Patterson & Hennessy Fig. 3.16: (1) add the biased exponents and subtract
-- the bias 127, (2) multiply the 24-bit significands (hidden 1 restored),
-- (3) normalize, (4) round to nearest even using guard and sticky bits,
-- (5) set the sign. Zero, overflow to infinity and underflow (flushed to
-- zero) are handled; denormals, NaN and infinity inputs are not.
-- Run: ghdl -a --std=08 chd_fp_multiplier_ieee754.vhd && ghdl -e --std=08 chd_fp_multiplier_ieee754_tb
--      && ghdl -r --std=08 chd_fp_multiplier_ieee754_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_fp_multiplier_ieee754 is
  port (a, b : in  std_logic_vector(31 downto 0);
        p    : out std_logic_vector(31 downto 0));
end entity;

architecture rtl of chd_fp_multiplier_ieee754 is
begin
  process (a, b)
    variable sign : std_logic;
    variable ea, eb : integer;
    variable e : integer;
    variable ma, mb : unsigned(23 downto 0);
    variable prod : unsigned(47 downto 0);
    variable frac : unsigned(23 downto 0);      -- 1.fraction after normalization
    variable guard, sticky : std_logic;
    variable rounded : unsigned(24 downto 0);
  begin
    sign := a(31) xor b(31);
    ea := to_integer(unsigned(a(30 downto 23)));
    eb := to_integer(unsigned(b(30 downto 23)));
    if ea = 0 or eb = 0 then                    -- zero (or denormal) operand
      p <= sign & "000" & x"0000000";
    else
      ma := '1' & unsigned(a(22 downto 0));     -- restore the hidden bit
      mb := '1' & unsigned(b(22 downto 0));
      e := ea + eb - 127;                       -- step 1
      prod := ma * mb;                          -- step 2: 1.x * 1.y in [1, 4)
      if prod(47) = '1' then                    -- step 3: product >= 2 -> shift right
        frac := prod(47 downto 24); guard := prod(23);
        sticky := '0'; if prod(22 downto 0) /= 0 then sticky := '1'; end if;
        e := e + 1;
      else
        frac := prod(46 downto 23); guard := prod(22);
        sticky := '0'; if prod(21 downto 0) /= 0 then sticky := '1'; end if;
      end if;
      -- step 4: round to nearest, ties to even
      rounded := '0' & frac;
      if guard = '1' and (sticky = '1' or frac(0) = '1') then rounded := rounded + 1; end if;
      if rounded(24) = '1' then                 -- rounding carried out: renormalize
        rounded := shift_right(rounded, 1); e := e + 1;
      end if;
      -- step 5: exceptions and packing
      if e >= 255 then
        p <= sign & x"FF" & "000" & x"00000";   -- overflow: infinity
      elsif e <= 0 then
        p <= sign & "000" & x"0000000";         -- underflow: flush to zero
      else
        p <= sign & std_logic_vector(to_unsigned(e, 8)) & std_logic_vector(rounded(22 downto 0));
      end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_fp_multiplier_ieee754_tb is
end entity;

architecture sim of chd_fp_multiplier_ieee754_tb is
  signal a, b, p : std_logic_vector(31 downto 0) := (others => '0');
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  -- decode an IEEE single (normal numbers and zero) into a VHDL real
  function to_real(x : std_logic_vector(31 downto 0)) return real is
    variable e : integer := to_integer(unsigned(x(30 downto 23)));
    variable m : real;
  begin
    if e = 0 then return 0.0; end if;
    m := 1.0 + real(to_integer(unsigned(x(22 downto 0)))) / 8388608.0;   -- 2^23
    if x(31) = '1' then m := -m; end if;
    return m * 2.0 ** (e - 127);
  end function;
  function show(x : std_logic_vector(31 downto 0)) return string is
  begin
    if x(30 downto 23) = x"FF" then
      if x(31) = '1' then return "-inf"; else return "+inf"; end if;
    end if;
    return real'image(to_real(x));
  end function;
begin
  uut: entity work.chd_fp_multiplier_ieee754 port map (a, b, p);

  stim: process
    type case_t is record x, y, expect : std_logic_vector(31 downto 0); end record;
    type cases_t is array (natural range <>) of case_t;
    constant CASES : cases_t := (
      (x"3FC00000", x"40000000", x"40400000"),   --  1.5  x 2.0  = 3.0
      (x"BF400000", x"40800000", x"C0400000"),   -- -0.75 x 4.0  = -3.0
      (x"40400000", x"40E00000", x"41A80000"),   --  3.0  x 7.0  = 21.0
      (x"3DCCCCCD", x"41200000", x"3F800000"),   --  0.1  x 10.0 = 1.0 (after rounding)
      (x"3F8CCCCD", x"3F8CCCCD", x"3F9AE148"),   --  1.1  x 1.1  = 1.21
      (x"C2F60000", x"C1100000", x"448A6000"),   -- -123  x -9   = 1107
      (x"7E967699", x"7E967699", x"7F800000"),   --  1e38 x 1e38 = overflow (+inf)
      (x"00800000", x"00800000", x"00000000"),   --  tiny x tiny = underflow (0)
      (x"00000000", x"42280000", x"00000000"));  --  0    x 42   = 0
    variable errors : natural := 0;
    variable rel : real;
  begin
    for k in CASES'range loop
      a <= CASES(k).x; b <= CASES(k).y; wait for 1 ns;
      print(to_hstring(a) & " x " & to_hstring(b) & " = " & to_hstring(p) & "   (" &
            show(a) & " x " & show(b) & " = " & show(p) & ")");
      if p /= CASES(k).expect then errors := errors + 1; report "bit pattern wrong" severity error; end if;
    end loop;
    -- relative error check on a sweep of products of normal numbers
    for i in 1 to 200 loop
      a <= std_logic_vector(to_unsigned(16#3F800000# + i * 40503, 32));      -- values in [1, 2)
      b <= std_logic_vector(to_unsigned(16#40A00000# + i * 31337 * 3, 32));  -- values in [5, 8)
      wait for 1 ns;
      rel := abs (to_real(p) - to_real(a) * to_real(b)) / abs (to_real(a) * to_real(b));
      if rel > 6.0e-8 then errors := errors + 1; report "rounding error too large" severity error; end if;
    end loop;
    print("200 more products within half an ulp (relative error < 6e-8)");
    if errors = 0 then print("PASS: IEEE 754 single-precision multiplier verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
