-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Ripple (Asynchronous) Counters
-- 4-bit binary ripple up-counter from T flip-flops with T = 1: each stage
-- is clocked by the falling edge of the previous stage's output, so the
-- count ripples through. A ripple down-counter clocks each stage from Q'.
-- Run: ghdl -a --std=08 dl_ripple_counter.vhd && ghdl -e --std=08 dl_ripple_counter_tb
--      && ghdl -r --std=08 dl_ripple_counter_tb

library ieee;
use ieee.std_logic_1164.all;

-- negative-edge triggered toggle flip-flop (T tied high), with a small delay
entity dl_rc_tff is
  port (clk, rst : in std_logic; q : out std_logic);
end entity;
architecture rtl of dl_rc_tff is
  signal qi : std_logic := '0';
begin
  process (clk, rst)
  begin
    if rst = '1' then qi <= '0';
    elsif falling_edge(clk) then qi <= not qi after 1 ns;  -- 1 ns clock-to-Q delay
    end if;
  end process;
  q <= qi;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_ripple_counter is
  port (clk, rst : in std_logic;
        up_count, down_count : out std_logic_vector(3 downto 0));
end entity;
architecture structural of dl_ripple_counter is
  signal qu, qd, qdn : std_logic_vector(3 downto 0);
begin
  -- up counter: stage i+1 is clocked by Q(i)
  u0: entity work.dl_rc_tff port map (clk, rst, qu(0));
  up: for i in 1 to 3 generate
    u: entity work.dl_rc_tff port map (qu(i-1), rst, qu(i));
  end generate;

  -- down counter: stage i+1 is clocked by Q'(i)
  d0: entity work.dl_rc_tff port map (clk, rst, qd(0));
  qdn <= not qd;
  dn: for i in 1 to 3 generate
    d: entity work.dl_rc_tff port map (qdn(i-1), rst, qd(i));
  end generate;

  up_count <= qu; down_count <= qd;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_ripple_counter_tb is
end entity;

architecture sim of dl_ripple_counter_tb is
  signal clk, rst : std_logic := '0';
  signal up, down : std_logic_vector(3 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 10 ns when not done;
  uut: entity work.dl_ripple_counter port map (clk, rst, up, down);

  stim: process
    variable errors : natural := 0;
  begin
    rst <= '1'; wait for 5 ns; rst <= '0';
    print("pulse | up counter | down counter");
    for n in 1 to 18 loop
      wait until falling_edge(clk);
      wait for 8 ns;                          -- let the ripple settle (4 stages x 1 ns)
      print("  " & integer'image(n) & HT & "| " & to_string(up) & " (" & integer'image(to_integer(unsigned(up))) &
            ")" & HT & "| " & to_string(down) & " (" & integer'image(to_integer(unsigned(down))) & ")");
      if to_integer(unsigned(up)) /= n mod 16 or to_integer(unsigned(down)) /= (16 - n mod 16) mod 16 then
        errors := errors + 1; report "ripple counter error" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: ripple up and down counters verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
