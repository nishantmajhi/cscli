-- Course: CSC213 Computer Architecture
-- Unit 2: Register Transfer (Bus and Memory Transfers); Unit 3: Common Bus System
-- Four 4-bit registers share one bus built from a 4:1 multiplexer (select
-- S1 S0 chooses the source register); each register loads from the bus when
-- its LD control is 1. Register transfers such as "P: R2 <- R1" are carried
-- out by a control function, and a three-state-buffer bus version is shown.
-- Run: ghdl -a --std=08 ca_common_bus_system.vhd && ghdl -e --std=08 ca_common_bus_system_tb
--      && ghdl -r --std=08 ca_common_bus_system_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_common_bus_system is
  port (clk, rst : in std_logic;
        sel      : in std_logic_vector(1 downto 0);   -- bus source select
        ld       : in std_logic_vector(3 downto 0);   -- load enables of R3..R0
        ext_in   : in std_logic_vector(3 downto 0);   -- external input
        ext_ld   : in std_logic;                      -- load R0 from ext_in
        bus_out  : out std_logic_vector(3 downto 0);
        tri_bus  : out std_logic_vector(3 downto 0)); -- same bus via three-state buffers
end entity;

architecture rtl of ca_common_bus_system is
  type regs_t is array (0 to 3) of std_logic_vector(3 downto 0);
  signal r : regs_t := (others => "0000");
  signal bus_v : std_logic_vector(3 downto 0);
  signal en : std_logic_vector(3 downto 0);
begin
  -- multiplexer-based bus
  bus_v <= r(to_integer(unsigned(sel)));
  bus_out <= bus_v;

  -- three-state bus: a decoder enables exactly one buffer; the others drive 'Z'
  en <= "0001" when sel = "00" else "0010" when sel = "01" else
        "0100" when sel = "10" else "1000";
  tri: for i in 0 to 3 generate
    tri_bus <= r(i) when en(i) = '1' else (others => 'Z');   -- resolved std_logic bus
  end generate;

  -- registers load from the bus on the clock edge when enabled
  process (clk, rst)
  begin
    if rst = '1' then
      r <= (others => "0000");
    elsif rising_edge(clk) then
      for i in 0 to 3 loop
        if ld(i) = '1' then r(i) <= bus_v; end if;
      end loop;
      if ext_ld = '1' then r(0) <= ext_in; end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity ca_common_bus_system_tb is
end entity;

architecture sim of ca_common_bus_system_tb is
  signal clk, rst, ext_ld : std_logic := '0';
  signal sel : std_logic_vector(1 downto 0) := "00";
  signal ld, ext_in, bus_out, tri_bus : std_logic_vector(3 downto 0) := "0000";
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_common_bus_system port map (clk, rst, sel, ld, ext_in, ext_ld, bus_out, tri_bus);

  stim: process
    variable errors : natural := 0;
    -- one register transfer: put source on the bus and assert the destination's LD
    procedure transfer(src : std_logic_vector(1 downto 0); dst : natural; name : string) is
    begin
      wait until falling_edge(clk);
      sel <= src; ld <= (others => '0'); ld(dst) <= '1';
      wait until rising_edge(clk); wait for 1 ns;
      ld <= (others => '0');
      print(name);
    end procedure;
    procedure expect(src : std_logic_vector(1 downto 0); v : std_logic_vector(3 downto 0); name : string) is
    begin
      sel <= src; wait for 1 ns;
      print("   " & name & " = " & to_string(bus_out) & "  (three-state bus reads " & to_string(tri_bus) & ")");
      if bus_out /= v or tri_bus /= v then errors := errors + 1; report name & " wrong" severity error; end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    wait until falling_edge(clk); ext_in <= "1011"; ext_ld <= '1';
    wait until rising_edge(clk); wait for 1 ns; ext_ld <= '0';
    print("R0 <- 1011 (external input)");
    transfer("00", 1, "P: R1 <- R0");
    transfer("01", 2, "P: R2 <- R1");
    transfer("10", 3, "P: R3 <- R2");
    expect("01", "1011", "R1"); expect("10", "1011", "R2"); expect("11", "1011", "R3");
    wait until falling_edge(clk); ext_in <= "0110"; ext_ld <= '1';
    wait until rising_edge(clk); wait for 1 ns; ext_ld <= '0';
    print("R0 <- 0110; then R1 <- R0, R2 <- R0 simultaneously (one source, two destinations)");
    wait until falling_edge(clk); sel <= "00"; ld <= "0110";
    wait until rising_edge(clk); wait for 1 ns; ld <= "0000";
    expect("01", "0110", "R1"); expect("10", "0110", "R2"); expect("11", "1011", "R3");
    if errors = 0 then print("PASS: bus-based register transfers verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
