-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Synchronous Counters
-- 4-bit synchronous binary up/down counter, built gate-level from T (JK with
-- J=K) flip-flops all on the same clock: T0 = EN, Ti = EN.(product of lower
-- Q's) when counting up, or of lower Q' when counting down.
-- Run: ghdl -a --std=08 dl_sync_up_down_counter.vhd && ghdl -e --std=08 dl_sync_up_down_counter_tb
--      && ghdl -r --std=08 dl_sync_up_down_counter_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_sync_up_down_counter is
  port (clk, rst, en, up : in std_logic;     -- up = 1 counts up, 0 counts down
        q : out std_logic_vector(3 downto 0));
end entity;

architecture gate_level of dl_sync_up_down_counter is
  signal qi, t : std_logic_vector(3 downto 0) := "0000";
  signal cu, cd : std_logic_vector(3 downto 0);  -- carry (up) and borrow (down) chains
begin
  cu(0) <= en and up;
  cd(0) <= en and not up;
  chain: for i in 1 to 3 generate
    cu(i) <= cu(i-1) and qi(i-1);
    cd(i) <= cd(i-1) and not qi(i-1);
  end generate;
  t <= cu or cd;

  -- four T flip-flops sharing one clock
  process (clk, rst)
  begin
    if rst = '1' then qi <= "0000";
    elsif rising_edge(clk) then qi <= qi xor t;
    end if;
  end process;
  q <= qi;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_sync_up_down_counter_tb is
end entity;

architecture sim of dl_sync_up_down_counter_tb is
  signal clk, rst, en, up : std_logic := '0';
  signal q : std_logic_vector(3 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_sync_up_down_counter port map (clk, rst, en, up, q);

  stim: process
    variable errors, model : natural := 0;
    variable line_s : line;
  begin
    rst <= '1'; wait for 3 ns; rst <= '0';
    for phase in 0 to 2 loop
      wait until falling_edge(clk);
      case phase is
        when 0 => en <= '1'; up <= '1'; write(line_s, string'("up:   "));
        when 1 => en <= '1'; up <= '0'; write(line_s, string'("down: "));
        when others => en <= '0'; write(line_s, string'("hold: "));
      end case;
      for n in 1 to 20 loop
        wait until rising_edge(clk); wait for 1 ns;
        if phase = 0 then model := (model + 1) mod 16;
        elsif phase = 1 then model := (model + 15) mod 16; end if;
        write(line_s, integer'image(to_integer(unsigned(q))) & " ");
        if to_integer(unsigned(q)) /= model then
          errors := errors + 1; report "counter error" severity error;
        end if;
        if n = 20 then writeline(output, line_s); end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: synchronous up/down counter verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
