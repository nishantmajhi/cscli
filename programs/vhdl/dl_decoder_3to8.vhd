-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Decoders
-- 2:4 decoder with enable (gate equations), 3:8 decoder with enable (case
-- statement), and a full adder implemented with a 3:8 decoder and two OR
-- gates: S = sum m(1,2,4,7), C = sum m(3,5,6,7).
-- Run: ghdl -a --std=08 dl_decoder_3to8.vhd && ghdl -e --std=08 dl_decoder_3to8_tb
--      && ghdl -r --std=08 dl_decoder_3to8_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_decoder_2to4 is
  port (en : in std_logic; a : in std_logic_vector(1 downto 0);
        d  : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of dl_decoder_2to4 is
begin
  d(0) <= en and not a(1) and not a(0);
  d(1) <= en and not a(1) and a(0);
  d(2) <= en and a(1) and not a(0);
  d(3) <= en and a(1) and a(0);
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_decoder_3to8 is
  port (en : in std_logic; a : in std_logic_vector(2 downto 0);
        d  : out std_logic_vector(7 downto 0));
end entity;
architecture behavioral of dl_decoder_3to8 is
begin
  process (en, a)
  begin
    if en = '0' then
      d <= (others => '0');
    else
      case a is
        when "000" => d <= "00000001";
        when "001" => d <= "00000010";
        when "010" => d <= "00000100";
        when "011" => d <= "00001000";
        when "100" => d <= "00010000";
        when "101" => d <= "00100000";
        when "110" => d <= "01000000";
        when "111" => d <= "10000000";
        when others => d <= (others => 'X');
      end case;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- Full adder = 3:8 decoder (generates all minterms) + OR gates
entity dl_decoder_full_adder is
  port (x, y, z : in std_logic; s, c : out std_logic);
end entity;
architecture structural of dl_decoder_full_adder is
  signal m : std_logic_vector(7 downto 0);
begin
  dec: entity work.dl_decoder_3to8 port map (en => '1', a => x & y & z, d => m);
  s <= m(1) or m(2) or m(4) or m(7);
  c <= m(3) or m(5) or m(6) or m(7);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_decoder_3to8_tb is
end entity;

architecture sim of dl_decoder_3to8_tb is
  signal en : std_logic := '0';
  signal a : std_logic_vector(2 downto 0) := "000";
  signal d8 : std_logic_vector(7 downto 0);
  signal d4 : std_logic_vector(3 downto 0);
  signal s, c : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  u1: entity work.dl_decoder_3to8 port map (en, a, d8);
  u2: entity work.dl_decoder_2to4 port map (en, a(1 downto 0), d4);
  u3: entity work.dl_decoder_full_adder port map (a(2), a(1), a(0), s, c);

  stim: process
    variable errors, sum : natural := 0;
    variable e : std_logic_vector(7 downto 0);
    variable e4 : std_logic_vector(3 downto 0);
  begin
    print("EN A2A1A0 | D7..D0   | full adder C S");
    for ev in 0 to 1 loop
      if ev = 1 then en <= '1'; else en <= '0'; end if;
      for k in 0 to 7 loop
        a <= std_logic_vector(to_unsigned(k, 3));
        wait for 5 ns;
        e := (others => '0');
        e4 := (others => '0');
        if ev = 1 then e(k) := '1'; e4(k mod 4) := '1'; end if;
        sum := to_integer(unsigned(a(2 downto 2))) + to_integer(unsigned(a(1 downto 1))) +
               to_integer(unsigned(a(0 downto 0)));
        if ev = 1 then
          print(" " & to_string(en) & "   " & to_string(a) & "   | " & to_string(d8) & " |   " &
                to_string(c) & " " & to_string(s));
        end if;
        if d8 /= e or d4 /= e4 or to_integer(unsigned'(c & s)) /= sum then
          errors := errors + 1; report "decoder error" severity error;
        end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: decoders and decoder-based full adder verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
