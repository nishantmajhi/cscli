-- Course: CSC213 Computer Architecture
-- Unit 2: Register Transfer and Microoperations - Arithmetic Logic Shift Unit
-- Mano's one-stage ALU (Table 4-8): S3 S2 select arithmetic (00), logic (01),
-- shift right (10) or shift left (11); S1 S0 Cin pick the arithmetic or
-- logic operation. 8-bit version with carry and zero flags.
-- Run: ghdl -a --std=08 ca_arithmetic_logic_shift_unit.vhd
--      && ghdl -e --std=08 ca_arithmetic_logic_shift_unit_tb && ghdl -r --std=08 ca_arithmetic_logic_shift_unit_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_arithmetic_logic_shift_unit is
  port (a, b : in std_logic_vector(7 downto 0);
        sel  : in std_logic_vector(3 downto 0);   -- S3 S2 S1 S0
        cin  : in std_logic;
        f    : out std_logic_vector(7 downto 0);
        cout, zero : out std_logic);
end entity;

architecture rtl of ca_arithmetic_logic_shift_unit is
  signal arith : unsigned(8 downto 0);
  signal logic : std_logic_vector(7 downto 0);
  signal y     : unsigned(7 downto 0);
  signal res   : std_logic_vector(7 downto 0);
begin
  -- arithmetic circuit: D = A + Y + Cin where Y = B, B', 0 or 1111..1
  with sel(1 downto 0) select
    y <= unsigned(b)       when "00",
         unsigned(not b)   when "01",
         (others => '0')   when "10",
         (others => '1')   when others;
  arith <= ('0' & unsigned(a)) + ('0' & y) + ("00000000" & cin);

  -- logic circuit
  with sel(1 downto 0) select
    logic <= a and b when "00",
             a or b  when "01",
             a xor b when "10",
             not a   when others;

  -- final 4:1 multiplexer selected by S3 S2
  with sel(3 downto 2) select
    res <= std_logic_vector(arith(7 downto 0)) when "00",
           logic                                when "01",
           '0' & a(7 downto 1)                  when "10",   -- shr A
           a(6 downto 0) & '0'                  when others; -- shl A
  f <= res;
  cout <= arith(8) when sel(3 downto 2) = "00" else '0';
  zero <= '1' when res = "00000000" else '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_arithmetic_logic_shift_unit_tb is
end entity;

architecture sim of ca_arithmetic_logic_shift_unit_tb is
  signal a, b, f : std_logic_vector(7 downto 0) := (others => '0');
  signal sel : std_logic_vector(3 downto 0) := "0000";
  signal cin, cout, zero : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  -- reference model of Table 4-8
  function model(av, bv : natural; s : natural; c : natural) return natural is
    variable ua, ub : unsigned(7 downto 0);
  begin
    ua := to_unsigned(av, 8); ub := to_unsigned(bv, 8);
    case s is
      when 0 => return (av + bv + c) mod 256;
      when 1 => return (av + (255 - bv) + c) mod 256;
      when 2 => return (av + c) mod 256;
      when 3 => return (av + 255 + c) mod 256;
      when 4 => return to_integer(ua and ub);
      when 5 => return to_integer(ua or ub);
      when 6 => return to_integer(ua xor ub);
      when 7 => return to_integer(not ua);
      when 8 to 11 => return av / 2;
      when others => return (av * 2) mod 256;
    end case;
  end function;
  type names_t is array (0 to 15) of string(1 to 14);
begin
  uut: entity work.ca_arithmetic_logic_shift_unit port map (a, b, sel, cin, f, cout, zero);

  stim: process
    variable errors : natural := 0;
    variable c : natural;
    type ops_t is array (natural range <>) of natural;
    constant SHOW_SEL : ops_t := (0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 6, 7, 8, 12);
    constant SHOW_CIN : ops_t := (0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0);
    constant NAME : names_t := ("F = A + B     ", "F = A + B + 1 ", "F = A + B'    ",
      "F = A - B     ", "F = A         ", "F = A + 1     ", "F = A - 1     ", "F = A         ",
      "F = A and B   ", "F = A or B    ", "F = A xor B   ", "F = A'        ", "F = shr A     ",
      "F = shl A     ", "              ", "              ");
  begin
    for s in 0 to 15 loop
      for ci in 0 to 1 loop
        sel <= std_logic_vector(to_unsigned(s, 4));
        if ci = 1 then cin <= '1'; else cin <= '0'; end if;
        for x in 0 to 255 loop
          if x mod 7 = 0 or x = 255 then
            for yv in 0 to 255 loop
              if yv mod 11 = 0 or yv = 255 then
                a <= std_logic_vector(to_unsigned(x, 8)); b <= std_logic_vector(to_unsigned(yv, 8));
                wait for 1 ns;
                if s < 4 then c := ci; else c := 0; end if;
                if to_integer(unsigned(f)) /= model(x, yv, s, c) then
                  errors := errors + 1; report "ALU mismatch sel=" & integer'image(s) severity error;
                end if;
              end if;
            end loop;
          end if;
        end loop;
      end loop;
    end loop;

    a <= x"5C"; b <= x"27";   -- A = 92, B = 39
    print("A = 01011100 (92), B = 00100111 (39)");
    for k in SHOW_SEL'range loop
      sel <= std_logic_vector(to_unsigned(SHOW_SEL(k), 4));
      if SHOW_CIN(k) = 1 then cin <= '1'; else cin <= '0'; end if;
      wait for 1 ns;
      print("S3..S0=" & to_string(sel) & " Cin=" & to_string(cin) & "  " & NAME(k) & " -> " &
            to_string(f) & " (" & integer'image(to_integer(unsigned(f))) & ")");
    end loop;
    if errors = 0 then print("PASS: arithmetic logic shift unit matches its function table");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
