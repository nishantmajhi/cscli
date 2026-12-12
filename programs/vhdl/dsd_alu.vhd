-- Course: CSC417 Digital System Design
-- Unit 7: VHDL and its use in PLDs like FPGA (generic, synthesizable ALU)
-- Generic N-bit ALU with a 3-bit opcode (ADD, SUB, AND, OR, XOR, NOT A,
-- SHL, SHR) and status flags Z (zero), C (carry/borrow), V (overflow),
-- N (negative). A testbench-driven verification compares it with a
-- behavioural reference model over random operands (from a simple LFSR).
-- Run: ghdl -a --std=08 dsd_alu.vhd && ghdl -e --std=08 dsd_alu_tb && ghdl -r --std=08 dsd_alu_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_alu is
  generic (N : positive := 8);
  port (a, b : in  std_logic_vector(N-1 downto 0);
        op   : in  std_logic_vector(2 downto 0);
        y    : out std_logic_vector(N-1 downto 0);
        z, c, v, neg : out std_logic);
end entity;

architecture rtl of dsd_alu is
begin
  process (a, b, op)
    variable r : unsigned(N downto 0);       -- one extra bit for the carry
    variable ov : std_logic;
  begin
    ov := '0';
    case op is
      when "000" =>                           -- ADD
        r := ('0' & unsigned(a)) + ('0' & unsigned(b));
        ov := (a(N-1) xnor b(N-1)) and (a(N-1) xor r(N-1));
      when "001" =>                           -- SUB (C = borrow)
        r := ('0' & unsigned(a)) - ('0' & unsigned(b));
        ov := (a(N-1) xor b(N-1)) and (a(N-1) xor r(N-1));
      when "010" => r := '0' & unsigned(a and b);
      when "011" => r := '0' & unsigned(a or b);
      when "100" => r := '0' & unsigned(a xor b);
      when "101" => r := '0' & unsigned(not a);
      when "110" => r := unsigned(a) & '0';   -- SHL: C gets the bit shifted out
      when others => r := a(0) & '0' & unsigned(a(N-1 downto 1));  -- SHR: C = bit 0
    end case;
    y <= std_logic_vector(r(N-1 downto 0));
    c <= r(N);
    v <= ov;
    neg <= r(N-1);
    if r(N-1 downto 0) = 0 then z <= '1'; else z <= '0'; end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_alu_tb is
end entity;

architecture sim of dsd_alu_tb is
  constant N : positive := 8;
  signal a, b, y : std_logic_vector(N-1 downto 0) := (others => '0');
  signal op : std_logic_vector(2 downto 0) := "000";
  signal z, c, v, neg : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dsd_alu generic map (N) port map (a, b, op, y, z, c, v, neg);

  stim: process
    type names_t is array (0 to 7) of string(1 to 5);
    constant NAMES : names_t := ("ADD  ", "SUB  ", "AND  ", "OR   ", "XOR  ", "NOT A", "SHL  ", "SHR  ");
    variable lfsr : std_logic_vector(15 downto 0) := x"ACE1";
    variable errors : natural := 0;
    variable ia, ib, sa, sb, ey : integer;
    variable ec, ev : std_logic;
  begin
    for t in 1 to 2000 loop
      -- 16-bit Fibonacci LFSR gives pseudo-random operands
      for s in 1 to 8 loop
        lfsr := lfsr(14 downto 0) & (lfsr(15) xor lfsr(13) xor lfsr(12) xor lfsr(10));
      end loop;
      a <= lfsr(7 downto 0); b <= lfsr(15 downto 8); op <= std_logic_vector(to_unsigned(t mod 8, 3));
      wait for 1 ns;
      ia := to_integer(unsigned(a)); ib := to_integer(unsigned(b));
      sa := to_integer(signed(a)); sb := to_integer(signed(b));
      ec := '0'; ev := '0';
      case t mod 8 is
        when 0 => ey := (ia + ib) mod 256; if ia + ib > 255 then ec := '1'; end if;
                  if sa + sb > 127 or sa + sb < -128 then ev := '1'; end if;
        when 1 => ey := (ia - ib + 256) mod 256; if ia < ib then ec := '1'; end if;
                  if sa - sb > 127 or sa - sb < -128 then ev := '1'; end if;
        when 2 => ey := to_integer(unsigned(a and b));
        when 3 => ey := to_integer(unsigned(a or b));
        when 4 => ey := to_integer(unsigned(a xor b));
        when 5 => ey := 255 - ia;
        when 6 => ey := (2 * ia) mod 256; ec := a(7);
        when others => ey := ia / 2; ec := a(0);
      end case;
      if to_integer(unsigned(y)) /= ey or c /= ec or v /= ev or (z = '1') /= (ey = 0) or neg /= y(7) then
        errors := errors + 1;
        report "ALU mismatch op=" & NAMES(t mod 8) & " a=" & integer'image(ia) & " b=" & integer'image(ib) severity error;
      end if;
      if t <= 8 then
        print(NAMES(t mod 8) & " a=" & to_hstring(a) & " b=" & to_hstring(b) & " -> y=" & to_hstring(y) &
              "  Z=" & to_string(z) & " C=" & to_string(c) & " V=" & to_string(v) & " N=" & to_string(neg));
      end if;
    end loop;
    print("2000 random vectors compared with the reference model");
    if errors = 0 then print("PASS: ALU verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
