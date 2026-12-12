-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - ROM, PLA and PAL
-- (1) A 8 x 6 ROM holding the square of a 3-bit number (combinational logic
-- as a lookup table). (2) A PLA with a programmable AND array and OR array
-- (stored as constant "fuse maps") realising Mano's example
-- F1 = AB' + AC + A'BC' and F2 = AC + BC, with output F2 complemented: F2' .
-- Run: ghdl -a --std=08 dl_rom_pla.vhd && ghdl -e --std=08 dl_rom_pla_tb
--      && ghdl -r --std=08 dl_rom_pla_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_square_rom is
  port (addr : in std_logic_vector(2 downto 0); data : out std_logic_vector(5 downto 0));
end entity;
architecture rtl of dl_square_rom is
  type rom_t is array (0 to 7) of std_logic_vector(5 downto 0);
  constant ROM : rom_t := ("000000", "000001", "000100", "001001",
                           "010000", "011001", "100100", "110001");  -- 0,1,4,...,49
begin
  data <= ROM(to_integer(unsigned(addr)));
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- PLA: 3 inputs, 4 product terms, 2 outputs.
-- AND-array entry per input: '1' = true literal, '0' = complemented, '-' = not used.
entity dl_rom_pla is
  port (a, b, c : in std_logic; f1, f2 : out std_logic);
end entity;
architecture pla of dl_rom_pla is
  type and_plane_t is array (1 to 4) of string(1 to 3);        -- literals A B C
  type or_plane_t  is array (1 to 4) of std_logic_vector(1 to 2); -- F1 F2
  constant AND_PLANE : and_plane_t := ("10-",   -- term 1: A B'
                                       "1-1",   -- term 2: A C
                                       "-11",   -- term 3: B C
                                       "010");  -- term 4: A' B C'
  constant OR_PLANE : or_plane_t := ("10", "11", "01", "10");
  constant OUT_INVERT : std_logic_vector(1 to 2) := "01";  -- XOR "fuse": F2 is complemented
  signal inputs : std_logic_vector(1 to 3);
  signal terms  : std_logic_vector(1 to 4);
begin
  inputs <= a & b & c;

  and_array: process (inputs)
    variable t : std_logic;
  begin
    for p in 1 to 4 loop
      t := '1';
      for i in 1 to 3 loop
        case AND_PLANE(p)(i) is
          when '1'    => t := t and inputs(i);
          when '0'    => t := t and not inputs(i);
          when others => null;                  -- fuse blown: input not used
        end case;
      end loop;
      terms(p) <= t;
    end loop;
  end process;

  or_array: process (terms)
    variable o : std_logic_vector(1 to 2);
  begin
    o := "00";
    for p in 1 to 4 loop
      for k in 1 to 2 loop
        if OR_PLANE(p)(k) = '1' then o(k) := o(k) or terms(p); end if;
      end loop;
    end loop;
    f1 <= o(1) xor OUT_INVERT(1);
    f2 <= o(2) xor OUT_INVERT(2);
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_rom_pla_tb is
end entity;

architecture sim of dl_rom_pla_tb is
  signal addr : std_logic_vector(2 downto 0) := "000";
  signal data : std_logic_vector(5 downto 0);
  signal f1, f2 : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  rom: entity work.dl_square_rom port map (addr, data);
  pla: entity work.dl_rom_pla port map (addr(2), addr(1), addr(0), f1, f2);

  stim: process
    variable errors : natural := 0;
    variable a, b, c, e1, e2 : std_logic;
  begin
    print("ABC | ROM square        | PLA F1 F2'");
    for i in 0 to 7 loop
      addr <= std_logic_vector(to_unsigned(i, 3));
      wait for 5 ns;
      a := addr(2); b := addr(1); c := addr(0);
      e1 := (a and not b) or (a and c) or (not a and b and not c);
      e2 := not ((a and c) or (b and c));
      print(to_string(addr) & " | " & to_string(data) & " = " & integer'image(to_integer(unsigned(data))) &
            HT & "|  " & to_string(f1) & "  " & to_string(f2));
      if to_integer(unsigned(data)) /= i * i or f1 /= e1 or f2 /= e2 then
        errors := errors + 1; report "ROM/PLA error at " & integer'image(i) severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: ROM and PLA outputs verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
