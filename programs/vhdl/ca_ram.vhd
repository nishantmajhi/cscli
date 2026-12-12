-- Course: CSC213 Computer Architecture
-- Unit 9: Memory Organization - Main Memory, RAM Chips
-- A 128 x 8 RAM chip in the style of Mano Fig. 12-2: chip selects CS1 and
-- CS2' must be active; RD reads (output enabled), WR writes on the clock
-- edge; otherwise the data bus is in high impedance ('Z'). The testbench
-- writes a pattern, reads it back, and shows the bus floating when deselected.
-- Run: ghdl -a --std=08 ca_ram.vhd && ghdl -e --std=08 ca_ram_tb && ghdl -r --std=08 ca_ram_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_ram is
  port (clk      : in    std_logic;
        cs1, cs2n: in    std_logic;                   -- chip select 1, chip select 2 (active low)
        rd, wr   : in    std_logic;
        addr     : in    std_logic_vector(6 downto 0);
        data     : inout std_logic_vector(7 downto 0)); -- bidirectional data bus
end entity;

architecture rtl of ca_ram is
  type ram_t is array (0 to 127) of std_logic_vector(7 downto 0);
  signal ram : ram_t := (others => (others => '0'));
  signal selected : std_logic;
begin
  selected <= cs1 and not cs2n;

  write_p: process (clk)
  begin
    if rising_edge(clk) then
      if selected = '1' and wr = '1' then
        ram(to_integer(unsigned(addr))) <= data;
      end if;
    end if;
  end process;

  -- three-state output: drive the bus only for a selected read
  data <= ram(to_integer(unsigned(addr))) when selected = '1' and rd = '1' and wr = '0'
          else (others => 'Z');
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_ram_tb is
end entity;

architecture sim of ca_ram_tb is
  signal clk, cs1, cs2n, rd, wr : std_logic := '0';
  signal addr : std_logic_vector(6 downto 0) := (others => '0');
  signal data : std_logic_vector(7 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_ram port map (clk, cs1, cs2n, rd, wr, addr, data);

  stim: process
    variable errors : natural := 0;
  begin
    data <= (others => 'Z');
    cs1 <= '1'; cs2n <= '0';
    -- write M[a] = 3a + 1 for all 128 locations
    for a in 0 to 127 loop
      wait until falling_edge(clk);
      addr <= std_logic_vector(to_unsigned(a, 7));
      data <= std_logic_vector(to_unsigned((3 * a + 1) mod 256, 8)); wr <= '1'; rd <= '0';
    end loop;
    wait until falling_edge(clk); wr <= '0'; data <= (others => 'Z');   -- release the bus
    -- read back
    rd <= '1';
    for a in 0 to 127 loop
      addr <= std_logic_vector(to_unsigned(a, 7)); wait for 2 ns;
      if to_integer(unsigned(data)) /= (3 * a + 1) mod 256 then
        errors := errors + 1; report "RAM read error" severity error;
      end if;
      if a < 4 or a = 127 then
        print("read M[" & integer'image(a) & "] = " & to_string(data) & " (" &
              integer'image(to_integer(unsigned(data))) & ")");
      end if;
    end loop;
    cs1 <= '0'; wait for 2 ns;
    print("chip not selected: data bus = " & to_string(data));
    if data /= "ZZZZZZZZ" then errors := errors + 1; end if;
    if errors = 0 then print("PASS: 128 x 8 RAM verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
