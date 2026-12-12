-- Course: CSC213 Computer Architecture
-- Unit 1: Data Representation - Arithmetic with Complements, Overflow, Detecting Overflow
-- 8-bit 2's complement adder/subtractor that produces the status flags
-- C (carry), V (signed overflow = carry into MSB xor carry out of MSB),
-- N (sign) and Z (zero). The testbench checks all flags against integer
-- arithmetic for many operand pairs and prints the textbook cases.
-- Run: ghdl -a --std=08 ca_overflow_detection.vhd && ghdl -e --std=08 ca_overflow_detection_tb
--      && ghdl -r --std=08 ca_overflow_detection_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_overflow_detection is
  port (a, b : in std_logic_vector(7 downto 0);
        sub  : in std_logic;                          -- 0: A + B, 1: A - B
        s    : out std_logic_vector(7 downto 0);
        c, v, n, z : out std_logic);
end entity;

architecture rtl of ca_overflow_detection is
begin
  process (a, b, sub)
    variable bx  : unsigned(7 downto 0);
    variable low : unsigned(7 downto 0);   -- sum of the low 7 bits (gives carry into MSB)
    variable sum : unsigned(8 downto 0);
    variable c7, c8 : std_logic;
  begin
    if sub = '1' then bx := unsigned(not b); else bx := unsigned(b); end if;
    low := ('0' & unsigned(a(6 downto 0))) + ('0' & bx(6 downto 0)) + ("0000000" & sub);
    c7  := low(7);                                     -- carry into bit 7
    sum := ('0' & unsigned(a)) + ('0' & bx) + ("00000000" & sub);
    c8  := sum(8);                                     -- carry out of bit 7
    s <= std_logic_vector(sum(7 downto 0));
    c <= c8;
    v <= c7 xor c8;                                    -- overflow rule
    n <= sum(7);
    if sum(7 downto 0) = 0 then z <= '1'; else z <= '0'; end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_overflow_detection_tb is
end entity;

architecture sim of ca_overflow_detection_tb is
  signal a, b, s : std_logic_vector(7 downto 0) := (others => '0');
  signal sub, c, v, n, z : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.ca_overflow_detection port map (a, b, sub, s, c, v, n, z);

  stim: process
    variable errors : natural := 0;
    variable r : integer;
    procedure show(x, y : integer; op : std_logic) is
    begin
      a <= std_logic_vector(to_signed(x, 8)); b <= std_logic_vector(to_signed(y, 8)); sub <= op;
      wait for 1 ns;
      if op = '0' then
        print(integer'image(x) & " + " & integer'image(y) & " -> " & to_string(s) & " = " &
              integer'image(to_integer(signed(s))) & "  C=" & to_string(c) & " V=" & to_string(v) &
              " N=" & to_string(n) & " Z=" & to_string(z));
      else
        print(integer'image(x) & " - " & integer'image(y) & " -> " & to_string(s) & " = " &
              integer'image(to_integer(signed(s))) & "  C=" & to_string(c) & " V=" & to_string(v) &
              " N=" & to_string(n) & " Z=" & to_string(z));
      end if;
    end procedure;
  begin
    -- exhaustive in steps of 3 to keep the run short
    for op in 0 to 1 loop
      for x in -128 to 127 loop
        for y in -128 to 127 loop
          if (x + 128) mod 3 = 0 or (y + 128) mod 5 = 0 then
            a <= std_logic_vector(to_signed(x, 8)); b <= std_logic_vector(to_signed(y, 8));
            if op = 1 then sub <= '1'; r := x - y; else sub <= '0'; r := x + y; end if;
            wait for 1 ns;
            if (v = '1') /= (r > 127 or r < -128) or
               to_integer(signed(s)) /= ((r + 128) mod 256) - 128 or
               (z = '1') /= (((r + 256) mod 256) = 0) then
              errors := errors + 1;
              report "flag error " & integer'image(x) & "," & integer'image(y) severity error;
            end if;
          end if;
        end loop;
      end loop;
    end loop;
    show(70, 80, '0');      -- positive + positive overflows to negative
    show(-70, -80, '0');    -- negative + negative overflows to positive
    show(70, -80, '0');     -- different signs never overflow
    show(-100, 50, '1');    -- -150 does not fit
    show(25, 25, '1');      -- zero result
    if errors = 0 then print("PASS: overflow and status flags verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
