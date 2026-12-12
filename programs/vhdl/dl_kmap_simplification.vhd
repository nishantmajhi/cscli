-- Course: CSC116 Digital Logic
-- Unit 3: Simplification of Boolean Functions - K-map, POS, NAND/NOR, don't cares
-- F(w,x,y,z) = sum m(0,1,2,4,5,6,8,9,12,13,14) simplifies by K-map to
-- F = y' + w'z' + xz'. It is realised four ways (canonical SOP, simplified SOP,
-- NAND-NAND, simplified POS/NOR-NOR) and the testbench proves they are equal.
-- G = sum m(1,3,7,11,15) + d(0,2,5) simplifies to G = yz + w'z (don't cares used).
-- Run: ghdl -a --std=08 dl_kmap_simplification.vhd && ghdl -e --std=08 dl_kmap_simplification_tb
--      && ghdl -r --std=08 dl_kmap_simplification_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_kmap_simplification is
  port (w, x, y, z : in std_logic;
        f_canonical, f_sop, f_nand, f_pos, g : out std_logic);
end entity;

architecture dataflow of dl_kmap_simplification is
  signal n1, n2, n3 : std_logic;
begin
  -- canonical sum of minterms, straight from the truth table
  with std_logic_vector'(w & x & y & z) select
    f_canonical <= '1' when "0000" | "0001" | "0010" | "0100" | "0101" | "0110" |
                            "1000" | "1001" | "1100" | "1101" | "1110",
                   '0' when others;

  -- simplified sum of products from the K-map
  f_sop <= (not y) or ((not w) and (not z)) or (x and (not z));

  -- two-level NAND-NAND form of the same SOP (y' needs no first-level gate)
  n1 <= not ((not w) and (not z));   -- NAND(w', z')
  n2 <= not (x and (not z));         -- NAND(x, z')
  n3 <= not (not y);                 -- single-input NAND of y' = y
  f_nand <= not (n1 and n2 and n3);

  -- simplified product of sums: group the 0s of F (m3,7,10,11,15) to get
  -- F' = yz + wx'y, so F = (y' + z')(w' + x + y')
  f_pos <= ((not y) or (not z)) and ((not w) or x or (not y));

  -- function with don't-care conditions
  g <= (y and z) or ((not w) and z);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_kmap_simplification_tb is
end entity;

architecture sim of dl_kmap_simplification_tb is
  signal w, x, y, z : std_logic := '0';
  signal fc, fs, fn, fp, g : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_kmap_simplification port map (w, x, y, z, fc, fs, fn, fp, g);

  stim: process
    variable v : unsigned(3 downto 0);
    variable errors : natural := 0;
    constant G_ON : std_logic_vector(0 to 15) := "0101000100010001"; -- m1,3,7,11,15
    constant G_DC : std_logic_vector(0 to 15) := "1010010000000000"; -- d0,2,5
  begin
    print("m  wxyz | canon SOP NAND POS | G");
    for i in 0 to 15 loop
      v := to_unsigned(i, 4);
      w <= v(3); x <= v(2); y <= v(1); z <= v(0);
      wait for 5 ns;
      print(integer'image(i) & HT & to_string(std_logic_vector(v)) & " |   " & to_string(fc) &
            "    " & to_string(fs) & "   " & to_string(fn) & "    " & to_string(fp) & " | " & to_string(g));
      if fs /= fc or fn /= fc or fp /= fc then
        errors := errors + 1; report "simplified form differs at m" & integer'image(i) severity error;
      end if;
      -- G must match its on-set wherever the value is specified (not a don't care)
      if G_DC(i) = '0' and g /= G_ON(i) then
        errors := errors + 1; report "G wrong at m" & integer'image(i) severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: all simplified forms are equivalent to the canonical form");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
