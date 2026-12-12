-- Course: CSC417 Digital System Design
-- Unit 7: FPGA/VHDL application - PWM (pulse width modulation) generator
-- An N-bit free-running counter is compared with the DUTY input: the output
-- is high while counter < DUTY, giving a duty cycle of DUTY / 2^N (used for
-- LED brightness and motor speed). The testbench measures the duty cycle.
-- Run: ghdl -a --std=08 dsd_pwm_generator.vhd && ghdl -e --std=08 dsd_pwm_generator_tb
--      && ghdl -r --std=08 dsd_pwm_generator_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_pwm_generator is
  generic (N : positive := 6);                       -- period = 2^N clocks
  port (clk, rst : in std_logic;
        duty     : in unsigned(N-1 downto 0);
        pwm      : out std_logic;
        period_start : out std_logic);               -- 1 at the start of each period
end entity;

architecture rtl of dsd_pwm_generator is
  signal cnt : unsigned(N-1 downto 0) := (others => '0');
  signal duty_r : unsigned(N-1 downto 0) := (others => '0');
begin
  process (clk, rst)
  begin
    if rst = '1' then
      cnt <= (others => '0'); duty_r <= (others => '0');
    elsif rising_edge(clk) then
      cnt <= cnt + 1;
      if cnt = 2**N - 1 then duty_r <= duty; end if;   -- update only at period end: no glitches
    end if;
  end process;
  pwm <= '1' when cnt < duty_r else '0';
  period_start <= '1' when cnt = 0 else '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_pwm_generator_tb is
end entity;

architecture sim of dsd_pwm_generator_tb is
  constant N : positive := 6;
  signal clk, rst, pwm, ps : std_logic := '0';
  signal duty : unsigned(N-1 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_pwm_generator generic map (N) port map (clk, rst, duty, pwm, ps);

  stim: process
    type list_t is array (natural range <>) of natural;
    constant DUTIES : list_t := (0, 16, 32, 48, 63);
    variable errors, high : natural := 0;
    variable l : line;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    for k in DUTIES'range loop
      duty <= to_unsigned(DUTIES(k), N);
      -- skip one period for the new duty value to be loaded
      wait until rising_edge(clk) and ps = '1';
      wait until rising_edge(clk) and ps = '1';
      high := 0;
      write(l, string'("  "));
      for c in 0 to 2**N - 1 loop
        wait until falling_edge(clk);
        if pwm = '1' then high := high + 1; end if;
        if c mod 2 = 0 then
          if pwm = '1' then write(l, string'("#")); else write(l, string'("_")); end if;
        end if;
      end loop;
      print("duty " & integer'image(DUTIES(k)) & "/64 -> high for " & integer'image(high) &
            " clocks = " & integer'image(high * 100 / 64) & "%");
      writeline(output, l);
      if high /= DUTIES(k) then errors := errors + 1; report "duty cycle wrong" severity error; end if;
    end loop;
    if errors = 0 then print("PASS: PWM duty cycles verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
