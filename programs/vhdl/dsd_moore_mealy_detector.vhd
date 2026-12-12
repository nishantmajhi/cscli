-- Course: CSC417 Digital System Design
-- Unit 6: Sequential Networks as Finite State Machines - Standard Models
-- Detector for the overlapping sequence 110 written as both standard FSM
-- models with an enumerated state type and the two-process style (state
-- register + next-state/output logic):
--   Moore: output depends on the state only (4 states, output a clock later)
--   Mealy: output depends on state and input (3 states, output immediately)
-- Run: ghdl -a --std=08 dsd_moore_mealy_detector.vhd && ghdl -e --std=08 dsd_moore_mealy_detector_tb
--      && ghdl -r --std=08 dsd_moore_mealy_detector_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_moore_110 is
  port (clk, rst, x : in std_logic; z : out std_logic);
end entity;
architecture fsm of dsd_moore_110 is
  type state_t is (S0, S1, S11, S110);   -- name = what has been seen
  signal state, nxt : state_t;
begin
  reg: process (clk, rst)
  begin
    if rst = '1' then state <= S0;
    elsif rising_edge(clk) then state <= nxt;
    end if;
  end process;

  next_state: process (state, x)
  begin
    case state is
      when S0   => if x = '1' then nxt <= S1;  else nxt <= S0; end if;
      when S1   => if x = '1' then nxt <= S11; else nxt <= S0; end if;
      when S11  => if x = '1' then nxt <= S11; else nxt <= S110; end if;
      when S110 => if x = '1' then nxt <= S1;  else nxt <= S0; end if;
    end case;
  end process;

  z <= '1' when state = S110 else '0';    -- Moore output: state only
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dsd_mealy_110 is
  port (clk, rst, x : in std_logic; z : out std_logic);
end entity;
architecture fsm of dsd_mealy_110 is
  type state_t is (S0, S1, S11);
  signal state, nxt : state_t;
begin
  reg: process (clk, rst)
  begin
    if rst = '1' then state <= S0;
    elsif rising_edge(clk) then state <= nxt;
    end if;
  end process;

  comb: process (state, x)
  begin
    z <= '0';
    case state is
      when S0  => if x = '1' then nxt <= S1;  else nxt <= S0; end if;
      when S1  => if x = '1' then nxt <= S11; else nxt <= S0; end if;
      when S11 =>
        if x = '1' then nxt <= S11;
        else nxt <= S0; z <= '1';           -- Mealy output: state AND input
        end if;
    end case;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dsd_moore_mealy_detector is
  port (clk, rst, x : in std_logic; z_moore, z_mealy : out std_logic);
end entity;
architecture structural of dsd_moore_mealy_detector is
begin
  u1: entity work.dsd_moore_110 port map (clk, rst, x, z_moore);
  u2: entity work.dsd_mealy_110 port map (clk, rst, x, z_mealy);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_moore_mealy_detector_tb is
end entity;

architecture sim of dsd_moore_mealy_detector_tb is
  signal clk, rst, x, zmo, zme : std_logic := '0';
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_moore_mealy_detector port map (clk, rst, x, zmo, zme);

  stim: process
    constant SEQ : std_logic_vector(1 to 14) := "01101101110100";
    variable errors : natural := 0;
    variable h : std_logic_vector(2 downto 0) := "000";
    variable prev_hit : std_logic := '0';
    variable hit : std_logic;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("clk x | Mealy z (now) | Moore z (state after previous edge)");
    for n in SEQ'range loop
      wait until falling_edge(clk);
      x <= SEQ(n); wait for 1 ns;
      h := h(1 downto 0) & SEQ(n);
      if h = "110" and n >= 3 then hit := '1'; else hit := '0'; end if;
      print(" " & integer'image(n) & HT & to_string(x) & " |      " & to_string(zme) & "        |      " & to_string(zmo));
      -- Mealy reacts in the same cycle; Moore shows the previous cycle's detection
      if zme /= hit or zmo /= prev_hit then
        errors := errors + 1; report "detector output wrong" severity error;
      end if;
      prev_hit := hit;
    end loop;
    if errors = 0 then print("PASS: Moore and Mealy detectors verified (Moore lags by one clock)");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
