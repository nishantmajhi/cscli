-- Course: CSC116 Digital Logic
-- Unit 6: Synchronous Sequential Logic - Design with state equations
-- Clocked sequential circuit that detects the overlapping input sequence
-- 1011. Designed from a state table (S0: nothing, S1: "1", S2: "10",
-- S3: "101") with state assignment A B = 00, 01, 10, 11; the D flip-flop
-- input equations below were derived from the state table with K-maps:
--   DA = Bx' + AB'x,  DB = x,  y = ABx   (Mealy output)
-- Run: ghdl -a --std=08 dl_sequence_detector.vhd && ghdl -e --std=08 dl_sequence_detector_tb
--      && ghdl -r --std=08 dl_sequence_detector_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_sequence_detector is
  port (clk, rst, x : in std_logic; y : out std_logic;
        state : out std_logic_vector(1 downto 0));
end entity;

architecture state_equations of dl_sequence_detector is
  signal a, b, da, db : std_logic := '0';
begin
  -- next-state logic (flip-flop input equations)
  da <= (b and (not x)) or (a and (not b) and x);
  db <= x;
  -- two D flip-flops
  process (clk, rst)
  begin
    if rst = '1' then a <= '0'; b <= '0';
    elsif rising_edge(clk) then a <= da; b <= db;
    end if;
  end process;
  -- output logic: in S3 ("101") and x = 1 completes "1011"
  y <= a and b and x;
  state <= a & b;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_sequence_detector_tb is
end entity;

architecture sim of dl_sequence_detector_tb is
  signal clk, rst, x, y : std_logic := '0';
  signal st : std_logic_vector(1 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_sequence_detector port map (clk, rst, x, y, st);

  stim: process
    constant INPUT : std_logic_vector(1 to 16) := "1011011010111011";
    variable errors, found : natural := 0;
    variable hist : std_logic_vector(3 downto 0) := "0000";
    variable expect : std_logic;
  begin
    rst <= '1'; wait for 3 ns; rst <= '0';
    print("n  x  state(AB) | y");
    for n in INPUT'range loop
      wait until falling_edge(clk);
      x <= INPUT(n);
      wait for 1 ns;                              -- Mealy output depends on x now
      hist := hist(2 downto 0) & INPUT(n);
      if n >= 4 and hist = "1011" then expect := '1'; else expect := '0'; end if;
      print(integer'image(n) & HT & to_string(x) & "  " & to_string(st) & "        | " & to_string(y));
      if y /= expect then errors := errors + 1; report "detector output wrong" severity error; end if;
      if y = '1' then found := found + 1; end if;
    end loop;
    print("sequence 1011 detected " & integer'image(found) & " times (overlapping allowed)");
    if errors = 0 and found = 4 then print("PASS: sequence detector verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
