-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Shift Registers (SISO and SIPO)
-- A 4-bit shift-right register made of four D flip-flops in a chain
-- (for-generate). The last stage is the serial output (SISO: data appears
-- after 4 clocks) and all stages together are the parallel output (SIPO).
-- Run: ghdl -a --std=08 dl_shift_register_siso_sipo.vhd
--      && ghdl -e --std=08 dl_shift_register_siso_sipo_tb && ghdl -r --std=08 dl_shift_register_siso_sipo_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_ssr_dff is
  port (clk, rst, d : in std_logic; q : out std_logic);
end entity;
architecture rtl of dl_ssr_dff is
begin
  process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then q <= d;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_shift_register_siso_sipo is
  port (clk, rst, serial_in : in std_logic;
        serial_out : out std_logic;                       -- SISO output
        parallel_out : out std_logic_vector(3 downto 0)); -- SIPO output (Q3 first stage)
end entity;
architecture structural of dl_shift_register_siso_sipo is
  signal q : std_logic_vector(4 downto 0);
begin
  q(4) <= serial_in;
  chain: for i in 3 downto 0 generate
    ff: entity work.dl_ssr_dff port map (clk, rst, q(i+1), q(i));
  end generate;
  serial_out <= q(0);
  parallel_out <= q(3 downto 0);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_shift_register_siso_sipo_tb is
end entity;

architecture sim of dl_shift_register_siso_sipo_tb is
  signal clk, rst, sin, sout : std_logic := '0';
  signal pout : std_logic_vector(3 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_shift_register_siso_sipo port map (clk, rst, sin, sout, pout);

  stim: process
    constant DATA : std_logic_vector(0 to 7) := "10110010";  -- bits sent in this order
    variable errors : natural := 0;
    variable model : std_logic_vector(3 downto 0) := "0000";
  begin
    rst <= '1'; wait for 3 ns; rst <= '0';
    print("clk  Sin | Q3 Q2 Q1 Q0 | Sout");
    for n in 0 to 11 loop
      wait until falling_edge(clk);
      if n <= 7 then sin <= DATA(n); else sin <= '0'; end if;
      wait until rising_edge(clk); wait for 1 ns;
      model := sin & model(3 downto 1);
      print(" " & integer'image(n + 1) & HT & to_string(sin) & "  |  " & to_string(pout(3)) & "  " &
            to_string(pout(2)) & "  " & to_string(pout(1)) & "  " & to_string(pout(0)) & " |  " & to_string(sout));
      if pout /= model or sout /= model(0) then
        errors := errors + 1; report "shift error" severity error;
      end if;
      -- SISO property: the bit sent at clock n leaves at clock n+3 (after 4 edges)
      if n >= 3 and n - 3 <= 7 and sout /= DATA(n - 3) then
        errors := errors + 1; report "serial output delay wrong" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: SISO/SIPO shift register verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
