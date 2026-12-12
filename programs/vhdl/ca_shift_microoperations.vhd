-- Course: CSC213 Computer Architecture
-- Unit 2: Shift Microoperations - Logical, Circular, Arithmetic; Hardware Shifter
-- (1) The six shift microoperations shl, shr, cil, cir, ashl, ashr on an 8-bit
-- register, with arithmetic-shift-left overflow detection. (2) Mano's 4-bit
-- combinational shifter built from 2:1 multiplexers (H = 0 shift right,
-- H = 1 shift left, serial inputs IR and IL).
-- Run: ghdl -a --std=08 ca_shift_microoperations.vhd && ghdl -e --std=08 ca_shift_microoperations_tb
--      && ghdl -r --std=08 ca_shift_microoperations_tb

library ieee;
use ieee.std_logic_1164.all;

entity ca_shift_microoperations is
  port (r   : in std_logic_vector(7 downto 0);
        op  : in std_logic_vector(2 downto 0);   -- 0 shl 1 shr 2 cil 3 cir 4 ashl 5 ashr
        y   : out std_logic_vector(7 downto 0);
        vs  : out std_logic);                    -- overflow of ashl (sign bit changed)
end entity;

architecture rtl of ca_shift_microoperations is
begin
  with op select
    y <= r(6 downto 0) & '0'    when "000",   -- logical shift left
         '0' & r(7 downto 1)    when "001",   -- logical shift right
         r(6 downto 0) & r(7)   when "010",   -- circular shift left
         r(0) & r(7 downto 1)   when "011",   -- circular shift right
         r(6 downto 0) & '0'    when "100",   -- arithmetic shift left (x2)
         r(7) & r(7 downto 1)   when "101",   -- arithmetic shift right (/2, sign kept)
         r                      when others;
  vs <= (r(7) xor r(6)) when op = "100" else '0';
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- 4-bit combinational shifter of Mano Fig. 4-12: one 2:1 mux per output bit
entity ca_mux_shifter is
  port (a : in std_logic_vector(3 downto 0); h, ir, il : in std_logic;
        s : out std_logic_vector(3 downto 0));
end entity;
architecture structural of ca_mux_shifter is
begin
  s(0) <= a(1) when h = '0' else il;
  s(1) <= a(2) when h = '0' else a(0);
  s(2) <= a(3) when h = '0' else a(1);
  s(3) <= ir   when h = '0' else a(2);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_shift_microoperations_tb is
end entity;

architecture sim of ca_shift_microoperations_tb is
  signal r, y : std_logic_vector(7 downto 0) := (others => '0');
  signal op : std_logic_vector(2 downto 0) := "000";
  signal vs, h, ir, il : std_logic := '0';
  signal a4, s4 : std_logic_vector(3 downto 0) := "0000";
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.ca_shift_microoperations port map (r, op, y, vs);
  sh:  entity work.ca_mux_shifter port map (a4, h, ir, il, s4);

  stim: process
    type names_t is array (0 to 5) of string(1 to 5);
    constant NAMES : names_t := ("shl  ", "shr  ", "cil  ", "cir  ", "ashl ", "ashr ");
    variable errors : natural := 0;
    variable v : integer;
  begin
    r <= "10110011";                       -- -77 in 2's complement
    for k in 0 to 5 loop
      op <= std_logic_vector(to_unsigned(k, 3)); wait for 1 ns;
      print(NAMES(k) & " R=" & to_string(r) & " -> " & to_string(y) & "  overflow=" & to_string(vs));
    end loop;

    -- exhaustive check against numeric_std shift/rotate functions
    for x in 0 to 255 loop
      r <= std_logic_vector(to_unsigned(x, 8));
      for k in 0 to 5 loop
        op <= std_logic_vector(to_unsigned(k, 3)); wait for 1 ns;
        case k is
          when 0 => if unsigned(y) /= shift_left(unsigned(r), 1) then errors := errors + 1; end if;
          when 1 => if unsigned(y) /= shift_right(unsigned(r), 1) then errors := errors + 1; end if;
          when 2 => if unsigned(y) /= rotate_left(unsigned(r), 1) then errors := errors + 1; end if;
          when 3 => if unsigned(y) /= rotate_right(unsigned(r), 1) then errors := errors + 1; end if;
          when 4 =>
            v := 2 * to_integer(signed(r));
            if (vs = '1') /= (v > 127 or v < -128) then errors := errors + 1; end if;
          when others => if signed(y) /= shift_right(signed(r), 1) then errors := errors + 1; end if;
        end case;
      end loop;
    end loop;

    -- the mux shifter
    a4 <= "1011"; ir <= '1'; il <= '0';
    h <= '0'; wait for 1 ns; print("mux shifter A=1011 H=0 (right, IR=1): S=" & to_string(s4));
    if s4 /= "1101" then errors := errors + 1; end if;
    h <= '1'; wait for 1 ns; print("mux shifter A=1011 H=1 (left,  IL=0): S=" & to_string(s4));
    if s4 /= "0110" then errors := errors + 1; end if;

    if errors = 0 then print("PASS: shift microoperations and mux shifter verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
