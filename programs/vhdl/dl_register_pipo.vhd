-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Registers (parallel-in parallel-out)
-- 4-bit register with parallel load: on the rising clock edge it loads D
-- when LOAD = 1 and keeps its contents otherwise; CLEAR is asynchronous.
-- Run: ghdl -a --std=08 dl_register_pipo.vhd && ghdl -e --std=08 dl_register_pipo_tb
--      && ghdl -r --std=08 dl_register_pipo_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_register_pipo is
  generic (N : positive := 4);
  port (clk, clear, load : in std_logic;
        d : in  std_logic_vector(N-1 downto 0);
        q : out std_logic_vector(N-1 downto 0));
end entity;

architecture rtl of dl_register_pipo is
begin
  process (clk, clear)
  begin
    if clear = '1' then
      q <= (others => '0');
    elsif rising_edge(clk) then
      if load = '1' then q <= d; end if;   -- otherwise hold (the "feedback mux")
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_register_pipo_tb is
end entity;

architecture sim of dl_register_pipo_tb is
  signal clk, clear, load : std_logic := '0';
  signal d, q : std_logic_vector(3 downto 0) := "0000";
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_register_pipo generic map (4) port map (clk, clear, load, d, q);

  stim: process
    variable errors : natural := 0;
    procedure cycle(ld : std_logic; dv : std_logic_vector(3 downto 0); exp : std_logic_vector(3 downto 0)) is
    begin
      wait until falling_edge(clk);
      load <= ld; d <= dv;
      wait until rising_edge(clk); wait for 1 ns;
      print("LOAD=" & to_string(ld) & " D=" & to_string(dv) & " -> Q=" & to_string(q));
      if q /= exp then errors := errors + 1; report "register error" severity error; end if;
    end procedure;
  begin
    clear <= '1'; wait for 3 ns; clear <= '0';
    cycle('1', "1010", "1010");
    cycle('0', "0101", "1010");   -- hold
    cycle('0', "1111", "1010");   -- hold
    cycle('1', "0110", "0110");
    clear <= '1'; wait for 2 ns; clear <= '0';
    print("after asynchronous CLEAR Q=" & to_string(q));
    if q /= "0000" then errors := errors + 1; end if;
    if errors = 0 then print("PASS: register with parallel load verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
