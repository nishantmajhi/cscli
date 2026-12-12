-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Multiplexers
-- 2:1, 4:1 and 8:1 multiplexers written three ways: Boolean equation (2:1),
-- selected signal assignment (4:1) and a process with a case statement /
-- indexing (8:1). An 8:1 mux is also built structurally from two 4:1 muxes
-- and a 2:1 mux. The testbench checks every select/data combination.
-- Run: ghdl -a --std=08 dl_multiplexers.vhd && ghdl -e --std=08 dl_multiplexers_tb
--      && ghdl -r --std=08 dl_multiplexers_tb

library ieee;
use ieee.std_logic_1164.all;

-- 2:1 MUX: Y = S'.I0 + S.I1
entity dl_mux2 is
  port (i0, i1, s : in std_logic; y : out std_logic);
end entity;
architecture dataflow of dl_mux2 is
begin
  y <= ((not s) and i0) or (s and i1);
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- 4:1 MUX with a selected signal assignment
entity dl_mux4 is
  port (i : in std_logic_vector(3 downto 0); s : in std_logic_vector(1 downto 0);
        y : out std_logic);
end entity;
architecture dataflow of dl_mux4 is
begin
  with s select
    y <= i(0) when "00",
         i(1) when "01",
         i(2) when "10",
         i(3) when others;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 8:1 MUX, behavioural (index the input vector by the select value)
entity dl_mux8 is
  port (i : in std_logic_vector(7 downto 0); s : in std_logic_vector(2 downto 0);
        y : out std_logic);
end entity;
architecture behavioral of dl_mux8 is
begin
  process (i, s)
  begin
    y <= i(to_integer(unsigned(s)));
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- 8:1 MUX built from two 4:1 MUXes and one 2:1 MUX (mux tree)
entity dl_multiplexers is
  port (i : in std_logic_vector(7 downto 0); s : in std_logic_vector(2 downto 0);
        y : out std_logic);
end entity;
architecture structural of dl_multiplexers is
  signal lo, hi : std_logic;
begin
  m_lo: entity work.dl_mux4 port map (i(3 downto 0), s(1 downto 0), lo);
  m_hi: entity work.dl_mux4 port map (i(7 downto 4), s(1 downto 0), hi);
  m_out: entity work.dl_mux2 port map (lo, hi, s(2), y);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_multiplexers_tb is
end entity;

architecture sim of dl_multiplexers_tb is
  signal d8 : std_logic_vector(7 downto 0) := (others => '0');
  signal s3 : std_logic_vector(2 downto 0) := "000";
  signal y2, y4, y8, ytree : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  u2: entity work.dl_mux2 port map (d8(0), d8(1), s3(0), y2);
  u4: entity work.dl_mux4 port map (d8(3 downto 0), s3(1 downto 0), y4);
  u8: entity work.dl_mux8 port map (d8, s3, y8);
  ut: entity work.dl_multiplexers port map (d8, s3, ytree);

  stim: process
    variable errors : natural := 0;
    variable sel : natural;
  begin
    for d in 0 to 255 loop
      d8 <= std_logic_vector(to_unsigned(d, 8));
      for s in 0 to 7 loop
        s3 <= std_logic_vector(to_unsigned(s, 3));
        wait for 1 ns;
        if y8 /= d8(s) or ytree /= d8(s) or y4 /= d8(s mod 4) or y2 /= d8(s mod 2) then
          errors := errors + 1;
          report "mux output wrong d=" & integer'image(d) & " s=" & integer'image(s) severity error;
        end if;
      end loop;
    end loop;
    d8 <= "10110010";
    print("Data I7..I0 = 10110010");
    for s in 0 to 7 loop
      s3 <= std_logic_vector(to_unsigned(s, 3)); wait for 1 ns;
      print("  S=" & to_string(s3) & " -> Y(8:1)=" & to_string(y8) & "  Y(tree)=" & to_string(ytree));
    end loop;
    if errors = 0 then print("PASS: 2:1, 4:1, 8:1 and tree multiplexers verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
