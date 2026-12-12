-- Course: CSC384 Computer Hardware Design
-- Unit 7: SISD, MIMD, SIMD, SPMD and Vector; Unit 2: Parallelism and Instructions
-- A partitioned 32-bit SIMD adder (like MMX/SSE packed add): the carry
-- chain is cut at lane boundaries so one adder performs 1 x 32-bit,
-- 2 x 16-bit or 4 x 8-bit additions at once. Optional unsigned saturation
-- clamps each lane at its maximum instead of wrapping (used in media code).
-- Run: ghdl -a --std=08 chd_simd_adder.vhd && ghdl -e --std=08 chd_simd_adder_tb && ghdl -r --std=08 chd_simd_adder_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_simd_adder is
  port (a, b : in std_logic_vector(31 downto 0);
        mode : in std_logic_vector(1 downto 0);     -- 00: 1x32, 01: 2x16, 10: 4x8
        sat  : in std_logic;                        -- 1 = unsigned saturating add
        s    : out std_logic_vector(31 downto 0));
end entity;

architecture rtl of chd_simd_adder is
begin
  process (a, b, mode, sat)
    variable c : std_logic;
    variable sum : std_logic_vector(31 downto 0);
    variable cut : boolean;
    variable lane_w : natural;
    variable carry_out : std_logic_vector(3 downto 0);   -- carry out of each byte
  begin
    case mode is
      when "00" => lane_w := 32;
      when "01" => lane_w := 16;
      when others => lane_w := 8;
    end case;
    -- one 32-bit ripple adder whose carry is forced to 0 at lane boundaries
    c := '0';
    for i in 0 to 31 loop
      cut := (i mod lane_w = 0);
      if cut then c := '0'; end if;
      sum(i) := a(i) xor b(i) xor c;
      c := (a(i) and b(i)) or (c and (a(i) xor b(i)));
      if i mod 8 = 7 then carry_out(i / 8) := c; end if;
    end loop;
    -- saturation: a lane that produced a carry out becomes all ones
    if sat = '1' then
      for l in 0 to 32 / lane_w - 1 loop
        if carry_out((l + 1) * lane_w / 8 - 1) = '1' then
          sum((l + 1) * lane_w - 1 downto l * lane_w) := (others => '1');
        end if;
      end loop;
    end if;
    s <= sum;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_simd_adder_tb is
end entity;

architecture sim of chd_simd_adder_tb is
  signal a, b, s : std_logic_vector(31 downto 0) := (others => '0');
  signal mode : std_logic_vector(1 downto 0) := "00";
  signal sat : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  -- reference: lane-by-lane addition with numeric_std
  function ref(x, y : std_logic_vector(31 downto 0); w : natural; sv : std_logic) return std_logic_vector is
    variable r : std_logic_vector(31 downto 0);
    variable t : unsigned(32 downto 0);
  begin
    for l in 0 to 32 / w - 1 loop
      t := (others => '0');
      t(w downto 0) := ('0' & unsigned(x((l+1)*w-1 downto l*w))) + ('0' & unsigned(y((l+1)*w-1 downto l*w)));
      if sv = '1' and t(w) = '1' then r((l+1)*w-1 downto l*w) := (others => '1');
      else r((l+1)*w-1 downto l*w) := std_logic_vector(t(w-1 downto 0)); end if;
    end loop;
    return r;
  end function;
begin
  uut: entity work.chd_simd_adder port map (a, b, mode, sat, s);

  stim: process
    variable errors : natural := 0;
    variable lfsr : std_logic_vector(31 downto 0) := x"C0FFEE11";
    variable w : natural;
    type modes_t is array (0 to 2) of std_logic_vector(1 downto 0);
    constant MODES : modes_t := ("00", "01", "10");
    type lanes_t is array (0 to 2) of string(1 to 11);
    constant LANES : lanes_t := ("1 x 32-bit ", "2 x 16-bit ", "4 x 8-bit  ");
    type widths_t is array (0 to 2) of natural;
    constant WIDTHS : widths_t := (32, 16, 8);
  begin
    a <= x"80FF7F10"; b <= x"80021001";
    for m in 0 to 2 loop
      for sv in 0 to 1 loop
        mode <= MODES(m); if sv = 1 then sat <= '1'; else sat <= '0'; end if;
        wait for 1 ns;
        print(LANES(m) & " sat=" & to_string(sat) & ": " &
              to_hstring(a) & " + " & to_hstring(b) & " = " & to_hstring(s));
      end loop;
    end loop;
    for t in 1 to 1000 loop
      for k in 1 to 32 loop
        lfsr := lfsr(30 downto 0) & (lfsr(31) xor lfsr(21) xor lfsr(1) xor lfsr(0));
      end loop;
      a <= lfsr; b <= lfsr(15 downto 0) & lfsr(31 downto 16) xor x"5A5A5A5A";
      mode <= MODES(t mod 3); w := WIDTHS(t mod 3);
      if t mod 2 = 0 then sat <= '1'; else sat <= '0'; end if;
      wait for 1 ns;
      if s /= ref(a, b, w, sat) then errors := errors + 1; report "SIMD sum wrong" severity error; end if;
    end loop;
    print("1000 random packed additions checked against a lane-by-lane model");
    if errors = 0 then print("PASS: partitioned SIMD adder verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
