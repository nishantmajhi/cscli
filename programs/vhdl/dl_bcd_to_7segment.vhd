-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Code Conversions (BCD to seven-segment decoder)
-- Converts a BCD digit to the segments a..g of a common-cathode display
-- (1 = segment on) with a selected signal assignment; invalid codes blank
-- the display. The testbench draws each digit in ASCII and checks it.
-- Run: ghdl -a --std=08 dl_bcd_to_7segment.vhd && ghdl -e --std=08 dl_bcd_to_7segment_tb
--      && ghdl -r --std=08 dl_bcd_to_7segment_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_bcd_to_7segment is
  port (bcd : in  std_logic_vector(3 downto 0);
        seg : out std_logic_vector(6 downto 0));   -- seg(6..0) = a b c d e f g
end entity;

architecture behavioral of dl_bcd_to_7segment is
begin
  with bcd select
    seg <= "1111110" when "0000",   -- 0
           "0110000" when "0001",   -- 1
           "1101101" when "0010",   -- 2
           "1111001" when "0011",   -- 3
           "0110011" when "0100",   -- 4
           "1011011" when "0101",   -- 5
           "1011111" when "0110",   -- 6
           "1110000" when "0111",   -- 7
           "1111111" when "1000",   -- 8
           "1111011" when "1001",   -- 9
           "0000000" when others;   -- 10..15: blank
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_bcd_to_7segment_tb is
end entity;

architecture sim of dl_bcd_to_7segment_tb is
  signal bcd : std_logic_vector(3 downto 0) := "0000";
  signal seg : std_logic_vector(6 downto 0);
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function on_off(b : std_logic; c : character) return character is
  begin
    if b = '1' then return c; else return ' '; end if;
  end function;
  -- number of lit segments for 0..9 (a simple independent check)
  type int_arr is array (0 to 9) of natural;
  constant LIT : int_arr := (6, 2, 5, 5, 4, 5, 6, 3, 7, 6);
begin
  uut: entity work.dl_bcd_to_7segment port map (bcd, seg);

  stim: process
    variable errors, n : natural := 0;
    alias a : std_logic is seg(6); alias b : std_logic is seg(5);
    alias c : std_logic is seg(4); alias d : std_logic is seg(3);
    alias e : std_logic is seg(2); alias f : std_logic is seg(1);
    alias g : std_logic is seg(0);
  begin
    for i in 0 to 15 loop
      bcd <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      n := 0;
      for k in seg'range loop
        if seg(k) = '1' then n := n + 1; end if;
      end loop;
      if i <= 9 then
        print("digit " & integer'image(i) & "  abcdefg=" & to_string(seg));
        print("   " & ' ' & on_off(a, '_') & ' ');
        print("   " & on_off(f, '|') & on_off(g, '_') & on_off(b, '|'));
        print("   " & on_off(e, '|') & on_off(d, '_') & on_off(c, '|'));
        if n /= LIT(i) then errors := errors + 1; report "wrong segments" severity error; end if;
      elsif seg /= "0000000" then
        errors := errors + 1; report "invalid BCD not blanked" severity error;
      end if;
    end loop;
    -- spot checks on exact patterns
    bcd <= "0010"; wait for 1 ns;
    if seg /= "1101101" then errors := errors + 1; end if;
    if errors = 0 then print("PASS: seven-segment decoder verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
