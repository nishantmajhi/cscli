-- Course: CSC213 Computer Architecture
-- Unit 5: Central Processing Unit - Major Components of CPU (register set)
-- A register file of 8 x 8-bit registers with two asynchronous read ports
-- (SELA, SELB feed the ALU buses) and one synchronous write port (SELD),
-- as in Mano's bus-organized CPU. A small ALU shows the microoperation
-- R3 <- R1 + R2 performed in one clock using the register file.
-- Run: ghdl -a --std=08 ca_register_file.vhd && ghdl -e --std=08 ca_register_file_tb
--      && ghdl -r --std=08 ca_register_file_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_register_file is
  port (clk   : in std_logic;
        we    : in std_logic;                        -- write enable
        sel_a, sel_b, sel_d : in std_logic_vector(2 downto 0);
        d_in  : in std_logic_vector(7 downto 0);
        a_bus, b_bus : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of ca_register_file is
  type regs_t is array (0 to 7) of std_logic_vector(7 downto 0);
  signal regs : regs_t := (others => (others => '0'));
begin
  -- write port: the destination decoder enables the load of one register
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then regs(to_integer(unsigned(sel_d))) <= d_in; end if;
    end if;
  end process;
  -- read ports: two 8:1 multiplexers
  a_bus <= regs(to_integer(unsigned(sel_a)));
  b_bus <= regs(to_integer(unsigned(sel_b)));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_register_file_tb is
end entity;

architecture sim of ca_register_file_tb is
  signal clk, we : std_logic := '0';
  signal sel_a, sel_b, sel_d : std_logic_vector(2 downto 0) := "000";
  signal d_in, a_bus, b_bus : std_logic_vector(7 downto 0) := (others => '0');
  signal use_alu : boolean := false;
  signal ext_data : std_logic_vector(7 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_register_file port map (clk, we, sel_a, sel_b, sel_d, d_in, a_bus, b_bus);
  -- the write data comes either from outside or from an adder on the two buses
  d_in <= std_logic_vector(unsigned(a_bus) + unsigned(b_bus)) when use_alu else ext_data;

  stim: process
    variable errors : natural := 0;
    function r(n : natural) return std_logic_vector is
    begin
      return std_logic_vector(to_unsigned(n, 3));
    end function;
  begin
    -- load R_i <- 10*i from outside
    for i in 0 to 7 loop
      wait until falling_edge(clk);
      we <= '1'; sel_d <= r(i); ext_data <= std_logic_vector(to_unsigned(10 * i, 8));
    end loop;
    wait until falling_edge(clk); we <= '0';
    -- read them back through both ports
    for i in 0 to 7 loop
      sel_a <= r(i); sel_b <= r(7 - i); wait for 1 ns;
      if to_integer(unsigned(a_bus)) /= 10 * i or to_integer(unsigned(b_bus)) /= 10 * (7 - i) then
        errors := errors + 1; report "read port error" severity error;
      end if;
    end loop;
    print("registers loaded with R0..R7 = 0,10,...,70");
    -- R3 <- R1 + R2 in one clock cycle
    wait until falling_edge(clk);
    sel_a <= r(1); sel_b <= r(2); sel_d <= r(3); use_alu <= true; we <= '1';
    wait until rising_edge(clk); wait for 1 ns; we <= '0'; use_alu <= false;
    sel_a <= r(3); wait for 1 ns;
    print("micro-operation R3 <- R1 + R2 gives R3 = " & integer'image(to_integer(unsigned(a_bus))));
    if to_integer(unsigned(a_bus)) /= 30 then errors := errors + 1; end if;
    -- R7 <- R7 + R7 (same register as source and destination)
    wait until falling_edge(clk);
    sel_a <= r(7); sel_b <= r(7); sel_d <= r(7); use_alu <= true; we <= '1';
    wait until rising_edge(clk); wait for 1 ns; we <= '0'; use_alu <= false; wait for 1 ns;
    print("micro-operation R7 <- R7 + R7 gives R7 = " & integer'image(to_integer(unsigned(a_bus))));
    if to_integer(unsigned(a_bus)) /= 140 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: register file verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
