-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Ring and Johnson Counters, Timing Sequences
-- 4-bit ring counter (a circulating single 1: 4 states, gives timing signals
-- T0..T3 directly) and 4-bit Johnson (switch-tail) counter (Q' of the last
-- stage fed back: 8 states, decoded with 2-input AND gates).
-- Run: ghdl -a --std=08 dl_ring_johnson_counter.vhd && ghdl -e --std=08 dl_ring_johnson_counter_tb
--      && ghdl -r --std=08 dl_ring_johnson_counter_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_ring_johnson_counter is
  port (clk, rst : in std_logic;
        ring    : out std_logic_vector(3 downto 0);
        johnson : out std_logic_vector(3 downto 0);
        jstate  : out std_logic_vector(7 downto 0));  -- decoded Johnson states S0..S7
end entity;

architecture rtl of dl_ring_johnson_counter is
  signal r : std_logic_vector(3 downto 0);
  signal j : std_logic_vector(3 downto 0);   -- j(3) = A (first), j(0) = E (last)
begin
  process (clk, rst)
  begin
    if rst = '1' then
      r <= "1000";                           -- ring counter must be preset with one 1
      j <= "0000";
    elsif rising_edge(clk) then
      r <= r(0) & r(3 downto 1);             -- rotate right
      j <= (not j(0)) & j(3 downto 1);       -- shift right, complement of last stage in
    end if;
  end process;
  ring <= r; johnson <= j;

  -- each Johnson state is identified by two adjacent bits
  jstate(0) <= not j(3) and not j(0);
  jstate(1) <= j(3) and not j(2);
  jstate(2) <= j(2) and not j(1);
  jstate(3) <= j(1) and not j(0);
  jstate(4) <= j(3) and j(0);
  jstate(5) <= not j(3) and j(2);
  jstate(6) <= not j(2) and j(1);
  jstate(7) <= not j(1) and j(0);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_ring_johnson_counter_tb is
end entity;

architecture sim of dl_ring_johnson_counter_tb is
  signal clk, rst : std_logic := '0';
  signal ring, johnson : std_logic_vector(3 downto 0);
  signal js : std_logic_vector(7 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_ring_johnson_counter port map (clk, rst, ring, johnson, js);

  stim: process
    type seq_t is array (0 to 7) of std_logic_vector(3 downto 0);
    constant RING_SEQ : seq_t := ("1000", "0100", "0010", "0001", "1000", "0100", "0010", "0001");
    constant JOHN_SEQ : seq_t := ("0000", "1000", "1100", "1110", "1111", "0111", "0011", "0001");
    variable errors : natural := 0;
    variable expect_js : std_logic_vector(7 downto 0);
  begin
    rst <= '1'; wait for 3 ns; rst <= '0'; wait for 1 ns;
    print("clk | ring | johnson | decoded state");
    for n in 0 to 15 loop
      expect_js := (others => '0'); expect_js(n mod 8) := '1';
      print(" " & integer'image(n) & HT & "| " & to_string(ring) & " | " & to_string(johnson) &
            "    | S" & integer'image(n mod 8) & " lines=" & to_string(js));
      if ring /= RING_SEQ(n mod 8) or johnson /= JOHN_SEQ(n mod 8) or js /= expect_js then
        errors := errors + 1; report "counter sequence error" severity error;
      end if;
      wait until rising_edge(clk); wait for 1 ns;
    end loop;
    if errors = 0 then print("PASS: ring (4 states) and Johnson (8 states) counters verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
