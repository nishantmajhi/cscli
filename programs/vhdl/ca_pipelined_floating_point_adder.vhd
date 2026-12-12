-- Course: CSC213 Computer Architecture
-- Unit 6: Pipelining - Floating Point Addition and Subtraction with Pipelining
-- 4-segment floating-point adder/subtractor (Mano Fig. 9-6). A number is
-- (-1)^S x 0.M x 2^E with an 8-bit normalized fraction M (MSB = 1) and an
-- integer exponent E. Segments: 1 compare exponents by subtraction,
-- 2 align the mantissa of the smaller number, 3 add or subtract mantissas,
-- 4 normalize the result. A new operation can enter every clock.
-- Run: ghdl -a --std=08 ca_pipelined_floating_point_adder.vhd
--      && ghdl -e --std=08 ca_pipelined_floating_point_adder_tb && ghdl -r --std=08 ca_pipelined_floating_point_adder_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_pipelined_floating_point_adder is
  port (clk     : in std_logic;
        xs, ys  : in std_logic;                    -- signs
        xe, ye  : in integer range -64 to 63;      -- exponents
        xm, ym  : in unsigned(7 downto 0);         -- normalized fractions
        sub     : in std_logic;                    -- 1: X - Y
        vin     : in std_logic;
        zs      : out std_logic;
        ze      : out integer range -64 to 63;
        zm      : out unsigned(7 downto 0);
        vout    : out std_logic);
end entity;

architecture rtl of ca_pipelined_floating_point_adder is
  -- segment 1 -> 2
  signal s1_big_s, s1_small_s : std_logic := '0';
  signal s1_e : integer range -64 to 63 := 0;
  signal s1_diff : natural range 0 to 127 := 0;
  signal s1_big_m, s1_small_m : unsigned(7 downto 0) := (others => '0');
  signal v1 : std_logic := '0';
  -- segment 2 -> 3
  signal s2_big_s, s2_small_s : std_logic := '0';
  signal s2_e : integer range -64 to 63 := 0;
  signal s2_big_m, s2_small_m : unsigned(7 downto 0) := (others => '0');
  signal v2 : std_logic := '0';
  -- segment 3 -> 4
  signal s3_s : std_logic := '0';
  signal s3_e : integer range -64 to 63 := 0;
  signal s3_m : unsigned(8 downto 0) := (others => '0');              -- one extra bit for the carry
  signal v3 : std_logic := '0';
begin
  process (clk)
    variable ys_eff : std_logic;
    variable m : unsigned(8 downto 0);
    variable e : integer;
  begin
    if rising_edge(clk) then
      -- Segment 1: compare exponents (subtract), pick the larger operand
      ys_eff := ys xor sub;                        -- X - Y = X + (-Y)
      if xe > ye or (xe = ye and xm >= ym) then
        s1_big_s <= xs; s1_big_m <= xm; s1_small_s <= ys_eff; s1_small_m <= ym;
        s1_e <= xe; s1_diff <= xe - ye;
      else
        s1_big_s <= ys_eff; s1_big_m <= ym; s1_small_s <= xs; s1_small_m <= xm;
        s1_e <= ye; s1_diff <= ye - xe;
      end if;
      v1 <= vin;

      -- Segment 2: align the smaller mantissa (shift right by the difference)
      s2_big_s <= s1_big_s; s2_small_s <= s1_small_s; s2_e <= s1_e; s2_big_m <= s1_big_m;
      if s1_diff > 8 then s2_small_m <= (others => '0');
      else s2_small_m <= shift_right(s1_small_m, s1_diff); end if;
      v2 <= v1;

      -- Segment 3: add or subtract the mantissas (big magnitude >= small)
      if s2_big_s = s2_small_s then
        s3_m <= ('0' & s2_big_m) + ('0' & s2_small_m);
      else
        s3_m <= ('0' & s2_big_m) - ('0' & s2_small_m);
      end if;
      s3_s <= s2_big_s; s3_e <= s2_e; v3 <= v2;

      -- Segment 4: normalize
      m := s3_m; e := s3_e;
      if m(8) = '1' then                           -- mantissa overflow: shift right
        m := shift_right(m, 1); e := e + 1;
      elsif m = 0 then
        e := 0;                                    -- exact zero
      else
        while m(7) = '0' loop                      -- leading zeros: shift left
          m := shift_left(m, 1); e := e - 1;
        end loop;
      end if;
      zs <= s3_s; ze <= e; zm <= m(7 downto 0); vout <= v3;
      if s3_m = 0 then zs <= '0'; end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_pipelined_floating_point_adder_tb is
end entity;

architecture sim of ca_pipelined_floating_point_adder_tb is
  signal clk, xs, ys, sub, vin, zs, vout : std_logic := '0';
  signal xe, ye, ze : integer range -64 to 63 := 0;
  signal xm, ym, zm : unsigned(7 downto 0) := x"80";
  signal done : boolean := false;
  type case_t is record
    xs : std_logic; xe : integer; xm : natural;
    ys : std_logic; ye : integer; ym : natural; sub : std_logic;
  end record;
  type cases_t is array (1 to 6) of case_t;
  -- 0.M is M/256: 0x80 = 0.5, 0xC0 = 0.75, 0xA0 = 0.625
  constant CASES : cases_t := (
    (xs => '0', xe => 3,  xm => 16#C0#, ys => '0', ye => 1,  ym => 16#A0#, sub => '0'),  -- 6.0 + 1.25
    (xs => '0', xe => 2,  xm => 16#80#, ys => '0', ye => 2,  ym => 16#80#, sub => '0'),  -- 2.0 + 2.0 (mantissa overflow)
    (xs => '0', xe => 4,  xm => 16#90#, ys => '0', ye => 4,  ym => 16#88#, sub => '1'),  -- 9.0 - 8.5 (left shifts)
    (xs => '1', xe => 0,  xm => 16#C0#, ys => '0', ye => -2, ym => 16#80#, sub => '0'),  -- -0.75 + 0.125
    (xs => '0', xe => 1,  xm => 16#80#, ys => '0', ye => 1,  ym => 16#80#, sub => '1'),  -- 1.0 - 1.0 = 0
    (xs => '0', xe => 10, xm => 16#FF#, ys => '0', ye => 0,  ym => 16#80#, sub => '0')); -- 1020 + 0.5 (lost in alignment)
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function value(s : std_logic; e : integer; m : natural) return real is
    variable v : real;
  begin
    v := real(m) / 256.0 * (2.0 ** e);
    if s = '1' then return -v; else return v; end if;
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_pipelined_floating_point_adder
    port map (clk, xs, ys, xe, ye, xm, ym, sub, vin, zs, ze, zm, vout);

  feed: process
  begin
    for i in CASES'range loop                     -- one operation per clock
      wait until falling_edge(clk);
      xs <= CASES(i).xs; xe <= CASES(i).xe; xm <= to_unsigned(CASES(i).xm, 8);
      ys <= CASES(i).ys; ye <= CASES(i).ye; ym <= to_unsigned(CASES(i).ym, 8);
      sub <= CASES(i).sub; vin <= '1';
    end loop;
    wait until falling_edge(clk); vin <= '0';
    wait;
  end process;

  check: process
    variable k, errors, cycles : natural := 0;
    variable x, y, exact, got, tol : real;
    variable op : character;
  begin
    while k < CASES'high and cycles < 40 loop
      wait until rising_edge(clk); wait for 1 ns; cycles := cycles + 1;
      if vout = '1' then
        k := k + 1;
        x := value(CASES(k).xs, CASES(k).xe, CASES(k).xm);
        y := value(CASES(k).ys, CASES(k).ye, CASES(k).ym);
        if CASES(k).sub = '1' then exact := x - y; op := '-'; else exact := x + y; op := '+'; end if;
        got := value(zs, ze, to_integer(zm));
        tol := 2.0 ** (maximum(CASES(k).xe, CASES(k).ye) - 8);   -- one ulp of the larger operand
        print(real'image(x) & " " & op & " " & real'image(y) & " = " & real'image(got) &
              "   [S=" & to_string(zs) & " E=" & integer'image(ze) & " M=" & to_string(zm) & "]");
        if abs (got - exact) > tol or (zm /= 0 and zm(7) /= '1') then
          errors := errors + 1; report "floating point result wrong" severity error;
        end if;
      end if;
    end loop;
    if errors = 0 then print("PASS: pipelined floating point adder verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
