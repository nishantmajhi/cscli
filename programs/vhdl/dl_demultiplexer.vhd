-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Demultiplexers
-- 1:4 demultiplexer (gate equations) and 1:8 demultiplexer (process):
-- the data input D is routed to the output selected by S; all others are 0.
-- Run: ghdl -a --std=08 dl_demultiplexer.vhd && ghdl -e --std=08 dl_demultiplexer_tb
--      && ghdl -r --std=08 dl_demultiplexer_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_demux4 is
  port (d : in std_logic; s : in std_logic_vector(1 downto 0);
        y : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of dl_demux4 is
begin
  y(0) <= d and not s(1) and not s(0);
  y(1) <= d and not s(1) and s(0);
  y(2) <= d and s(1) and not s(0);
  y(3) <= d and s(1) and s(0);
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_demultiplexer is      -- 1:8 demultiplexer
  port (d : in std_logic; s : in std_logic_vector(2 downto 0);
        y : out std_logic_vector(7 downto 0));
end entity;
architecture behavioral of dl_demultiplexer is
begin
  process (d, s)
  begin
    y <= (others => '0');
    y(to_integer(unsigned(s))) <= d;   -- the last assignment wins
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_demultiplexer_tb is
end entity;

architecture sim of dl_demultiplexer_tb is
  signal d : std_logic := '0';
  signal s : std_logic_vector(2 downto 0) := "000";
  signal y4 : std_logic_vector(3 downto 0);
  signal y8 : std_logic_vector(7 downto 0);
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  u4: entity work.dl_demux4 port map (d, s(1 downto 0), y4);
  u8: entity work.dl_demultiplexer port map (d, s, y8);

  stim: process
    variable errors : natural := 0;
    variable e8 : std_logic_vector(7 downto 0);
    variable e4 : std_logic_vector(3 downto 0);
  begin
    print("D S   | Y(1:8) Y7..Y0 | Y(1:4) Y3..Y0");
    for dv in 0 to 1 loop
      if dv = 1 then d <= '1'; else d <= '0'; end if;
      for k in 0 to 7 loop
        s <= std_logic_vector(to_unsigned(k, 3));
        wait for 5 ns;
        e8 := (others => '0'); e8(k) := d;
        e4 := (others => '0'); e4(k mod 4) := d;   -- 1:4 demux sees only S1 S0
        if dv = 1 then
          print(to_string(d) & " " & to_string(s) & " | " & to_string(y8) & "        | " & to_string(y4));
        end if;
        if y8 /= e8 or y4 /= e4 then
          errors := errors + 1; report "demux error" severity error;
        end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: demultiplexers verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
