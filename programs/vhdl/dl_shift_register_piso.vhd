-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Shift Registers (PISO)
-- Parallel-in serial-out register: SHIFT/LOAD' = 0 loads the 4-bit word in
-- parallel (each stage has a 2:1 mux in front of its D input); SHIFT/LOAD' = 1
-- shifts it out LSB first on the serial output.
-- Run: ghdl -a --std=08 dl_shift_register_piso.vhd && ghdl -e --std=08 dl_shift_register_piso_tb
--      && ghdl -r --std=08 dl_shift_register_piso_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_shift_register_piso is
  port (clk, rst, shift_loadn : in std_logic;
        d : in std_logic_vector(3 downto 0);
        serial_out : out std_logic);
end entity;

architecture rtl of dl_shift_register_piso is
  signal q, next_q : std_logic_vector(3 downto 0);
begin
  -- the 2:1 multiplexer in front of every flip-flop
  mux: for i in 0 to 3 generate
    hi: if i = 3 generate
      next_q(i) <= d(i) when shift_loadn = '0' else '0';       -- 0 shifts in at the top
    end generate;
    lo: if i < 3 generate
      next_q(i) <= d(i) when shift_loadn = '0' else q(i+1);
    end generate;
  end generate;

  process (clk, rst)
  begin
    if rst = '1' then q <= (others => '0');
    elsif rising_edge(clk) then q <= next_q;
    end if;
  end process;
  serial_out <= q(0);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_shift_register_piso_tb is
end entity;

architecture sim of dl_shift_register_piso_tb is
  signal clk, rst, sl, sout : std_logic := '0';
  signal d : std_logic_vector(3 downto 0) := "0000";
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_shift_register_piso port map (clk, rst, sl, d, sout);

  stim: process
    type words is array (natural range <>) of std_logic_vector(3 downto 0);
    constant W : words := ("1101", "0110");
    variable errors : natural := 0;
    variable got : std_logic_vector(3 downto 0);
  begin
    rst <= '1'; wait for 3 ns; rst <= '0';
    for n in W'range loop
      wait until falling_edge(clk);
      d <= W(n); sl <= '0';                       -- parallel load
      wait until rising_edge(clk); wait for 1 ns;
      got(0) := sout;                             -- LSB is already on the output
      for b in 1 to 3 loop
        wait until falling_edge(clk); sl <= '1';  -- shift
        wait until rising_edge(clk); wait for 1 ns;
        got(b) := sout;
      end loop;
      print("loaded " & to_string(W(n)) & ", serial bits received (LSB first) rebuilt = " & to_string(got));
      if got /= W(n) then errors := errors + 1; report "PISO error" severity error; end if;
    end loop;
    if errors = 0 then print("PASS: PISO shift register verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
