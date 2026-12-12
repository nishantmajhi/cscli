-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Mod-N Counter
-- Generic synchronous mod-N counter (counts 0 .. N-1 then wraps) with a
-- terminal-count output TC that is 1 in state N-1, so counters can be
-- cascaded. Instantiated as mod-6 and mod-12; the two are also cascaded
-- (mod-6 enables the mod-12) to make a mod-72 counter.
-- Run: ghdl -a --std=08 dl_mod_n_counter.vhd && ghdl -e --std=08 dl_mod_n_counter_tb
--      && ghdl -r --std=08 dl_mod_n_counter_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_mod_n_counter is
  generic (N : positive := 6; WIDTH : positive := 3);
  port (clk, rst, en : in std_logic;
        q  : out std_logic_vector(WIDTH-1 downto 0);
        tc : out std_logic);
end entity;

architecture rtl of dl_mod_n_counter is
  signal count : unsigned(WIDTH-1 downto 0) := (others => '0');
begin
  process (clk, rst)
  begin
    if rst = '1' then
      count <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then
        if count = N - 1 then count <= (others => '0');  -- reset at N-1 -> 0
        else count <= count + 1;
        end if;
      end if;
    end if;
  end process;
  q  <= std_logic_vector(count);
  tc <= '1' when count = N - 1 and en = '1' else '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_mod_n_counter_tb is
end entity;

architecture sim of dl_mod_n_counter_tb is
  signal clk, rst : std_logic := '0';
  signal q6 : std_logic_vector(2 downto 0);
  signal q12 : std_logic_vector(3 downto 0);
  signal tc6, tc12 : std_logic;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  c6:  entity work.dl_mod_n_counter generic map (6, 3)  port map (clk, rst, '1', q6, tc6);
  c12: entity work.dl_mod_n_counter generic map (12, 4) port map (clk, rst, tc6, q12, tc12);

  stim: process
    variable errors : natural := 0;
    variable l : line;
  begin
    rst <= '1'; wait for 3 ns; rst <= '0';
    write(l, string'("mod-6 sequence: "));
    for n in 1 to 150 loop
      wait until rising_edge(clk); wait for 1 ns;
      if n <= 14 then write(l, integer'image(to_integer(unsigned(q6))) & " "); end if;
      if n = 14 then writeline(output, l); end if;
      -- cascaded value = 6*q12 + q6 must equal n mod 72
      if to_integer(unsigned(q6)) /= n mod 6 or
         6 * to_integer(unsigned(q12)) + to_integer(unsigned(q6)) /= n mod 72 then
        errors := errors + 1; report "mod-N counter error at clock " & integer'image(n) severity error;
      end if;
    end loop;
    print("after 150 clocks: mod-12 stage = " & integer'image(to_integer(unsigned(q12))) &
          ", mod-6 stage = " & integer'image(to_integer(unsigned(q6))) & "  (150 mod 72 = 6)");
    if errors = 0 then print("PASS: mod-6, mod-12 and cascaded mod-72 counters verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
