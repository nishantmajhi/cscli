-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - BCD (Decade) Counter
-- Synchronous BCD counter 0-9 with carry out, and two of them cascaded to
-- count 00-99 in BCD (the units digit's carry enables the tens digit).
-- Run: ghdl -a --std=08 dl_bcd_counter.vhd && ghdl -e --std=08 dl_bcd_counter_tb
--      && ghdl -r --std=08 dl_bcd_counter_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_bcd_counter is
  port (clk, rst, en : in std_logic;
        bcd  : out std_logic_vector(3 downto 0);
        cout : out std_logic);              -- 1 when the digit is 9 and enabled
end entity;

architecture rtl of dl_bcd_counter is
  signal d : unsigned(3 downto 0) := "0000";
begin
  process (clk, rst)
  begin
    if rst = '1' then d <= "0000";
    elsif rising_edge(clk) then
      if en = '1' then
        if d = 9 then d <= "0000"; else d <= d + 1; end if;
      end if;
    end if;
  end process;
  bcd  <= std_logic_vector(d);
  cout <= en when d = 9 else '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_bcd_counter_tb is
end entity;

architecture sim of dl_bcd_counter_tb is
  signal clk, rst : std_logic := '0';
  signal digit0, digit1 : std_logic_vector(3 downto 0);   -- units and tens digits
  signal c0, c1 : std_logic;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  u0: entity work.dl_bcd_counter port map (clk, rst, '1', digit0, c0);
  u1: entity work.dl_bcd_counter port map (clk, rst, c0, digit1, c1);

  stim: process
    variable errors : natural := 0;
  begin
    rst <= '1'; wait for 3 ns; rst <= '0';
    for n in 1 to 105 loop
      wait until rising_edge(clk); wait for 1 ns;
      if n mod 10 = 9 or n mod 10 = 0 then
        if n < 25 or n > 95 then
          print("clock " & integer'image(n) & ": BCD " & to_string(digit1) & " " & to_string(digit0) &
                " = " & integer'image(to_integer(unsigned(digit1))) & integer'image(to_integer(unsigned(digit0))));
        end if;
      end if;
      if to_integer(unsigned(digit1)) * 10 + to_integer(unsigned(digit0)) /= n mod 100 then
        errors := errors + 1; report "BCD counter error" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: BCD counter 00-99 verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
