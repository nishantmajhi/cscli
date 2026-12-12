-- Course: CSC417 Digital System Design
-- Unit 4: PROMs, Programmable Array Logic (PAL), Programmed Logic Array (PLA)
-- Model of a small PAL: a programmable AND array (fuse map, one row per
-- product term, columns = true/complemented inputs) feeding FIXED OR gates
-- of 3 product terms per output. It is "programmed" to implement
-- W = ABC' + A'B'CD,  X = A + BCD,  Y = A'B + CD + B'D',  Z = ABC' + A'B'CD + AC'D' + A'B'C'D
-- (Mano's PAL example, Z reuses W as a feedback input). A PROM version of
-- X (all 16 minterms stored) is included for comparison.
-- Run: ghdl -a --std=08 dsd_pal_device.vhd && ghdl -e --std=08 dsd_pal_device_tb
--      && ghdl -r --std=08 dsd_pal_device_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_pal_device is
  port (a, b, c, d : in std_logic;
        w, x, y, z : out std_logic;
        x_prom     : out std_logic);
end entity;

architecture pal of dsd_pal_device is
  -- AND-array inputs: A B C D W  ('1' true, '0' complemented, '-' fuse blown)
  constant NIN : positive := 5;
  type fuse_t is array (0 to 11) of string(1 to NIN);   -- 4 outputs x 3 terms
  constant FUSES : fuse_t := (
    -- W
    "110--", "0011-", "-----",      -- third W term unused (see USED below)
    -- X
    "1----", "-111-", "-----",
    -- Y
    "01---", "--11-", "-0-0-",
    -- Z
    "----1", "1-00-", "0001-");
  -- an unused term in a real PAL keeps all fuses intact (x AND x' = 0); we mark
  -- that with this table instead
  constant USED : std_logic_vector(0 to 11) := "110110111111";
  signal inp : std_logic_vector(1 to NIN);
  signal term : std_logic_vector(0 to 11);
  signal w_i : std_logic;

  type prom_t is array (0 to 15) of std_logic;
  constant PROM_X : prom_t := ('0','0','0','0','0','0','0','1','1','1','1','1','1','1','1','1');
begin
  inp <= a & b & c & d & w_i;                  -- W is fed back into the AND array

  and_array: process (inp)
    variable t : std_logic;
  begin
    for p in 0 to 11 loop
      t := USED(p);
      for i in 1 to NIN loop
        if FUSES(p)(i) = '1' then t := t and inp(i);
        elsif FUSES(p)(i) = '0' then t := t and not inp(i);
        end if;
      end loop;
      term(p) <= t;
    end loop;
  end process;

  -- fixed OR array: three consecutive product terms per output
  w_i <= term(0) or term(1) or term(2);
  x   <= term(3) or term(4) or term(5);
  y   <= term(6) or term(7) or term(8);
  z   <= term(9) or term(10) or term(11);
  w   <= w_i;

  x_prom <= PROM_X(to_integer(unsigned'(a & b & c & d)));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_pal_device_tb is
end entity;

architecture sim of dsd_pal_device_tb is
  signal a, b, c, d, w, x, y, z, xp : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dsd_pal_device port map (a, b, c, d, w, x, y, z, xp);
  stim: process
    variable v : unsigned(3 downto 0);
    variable errors : natural := 0;
    variable ew, ex, ey, ez : std_logic;
  begin
    print("ABCD | W X Y Z | X(PROM)");
    for i in 0 to 15 loop
      v := to_unsigned(i, 4);
      a <= v(3); b <= v(2); c <= v(1); d <= v(0); wait for 1 ns;
      ew := (a and b and not c) or (not a and not b and c and d);
      ex := a or (b and c and d);
      ey := (not a and b) or (c and d) or (not b and not d);
      ez := ew or (a and not c and not d) or (not a and not b and not c and d);
      print(to_string(std_logic_vector(v)) & " | " & to_string(w) & " " & to_string(x) & " " &
            to_string(y) & " " & to_string(z) & " |   " & to_string(xp));
      if w /= ew or x /= ex or y /= ey or z /= ez or xp /= ex then
        errors := errors + 1; report "PAL output wrong" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: programmed PAL (and PROM) verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
