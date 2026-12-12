-- Course: CSC417 Digital System Design
-- Unit 6: Synthesis of Synchronous FSM, Time Behaviour of Synchronous FSM
-- Traffic light controller for a highway / farm-road junction. Moore FSM
-- with a timer: highway green until a car is sensed on the farm road AND
-- the minimum green time has passed, then highway yellow, farm green (until
-- no car or max time), farm yellow. Times are given in clock ticks.
-- Run: ghdl -a --std=08 dsd_traffic_light_controller.vhd && ghdl -e --std=08 dsd_traffic_light_controller_tb
--      && ghdl -r --std=08 dsd_traffic_light_controller_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_traffic_light_controller is
  generic (T_LONG : positive := 8;              -- minimum highway green / max farm green
           T_SHORT : positive := 2);            -- yellow time
  port (clk, rst : in std_logic;
        car      : in std_logic;                -- car waiting on the farm road
        hw_light, farm_light : out string(1 to 6)); -- "GREEN ", "YELLOW", "RED   "
end entity;

architecture fsm of dsd_traffic_light_controller is
  type state_t is (HG, HY, FG, FY);
  signal state : state_t := HG;
  signal timer : natural := 0;
begin
  process (clk, rst)
  begin
    if rst = '1' then
      state <= HG; timer <= 0;
    elsif rising_edge(clk) then
      timer <= timer + 1;                       -- the timer restarts on every state change
      case state is
        when HG => if car = '1' and timer >= T_LONG - 1 then state <= HY; timer <= 0; end if;
        when HY => if timer >= T_SHORT - 1 then state <= FG; timer <= 0; end if;
        when FG => if car = '0' or timer >= T_LONG - 1 then state <= FY; timer <= 0; end if;
        when FY => if timer >= T_SHORT - 1 then state <= HG; timer <= 0; end if;
      end case;
    end if;
  end process;

  -- Moore outputs
  with state select hw_light   <= "GREEN " when HG, "YELLOW" when HY, "RED   " when others;
  with state select farm_light <= "GREEN " when FG, "YELLOW" when FY, "RED   " when others;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_traffic_light_controller_tb is
end entity;

architecture sim of dsd_traffic_light_controller_tb is
  signal clk, rst, car : std_logic := '0';
  signal hw, farm : string(1 to 6);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_traffic_light_controller generic map (8, 2) port map (clk, rst, car, hw, farm);

  stim: process
    variable errors, hg_count, prev_change : natural := 0;
    variable prev_hw, prev_farm : string(1 to 6) := "GREEN ";
    -- car pattern per tick: none at first, a car arrives at tick 3 and stays
    -- for 6 ticks, then a long queue from tick 30
    function car_at(t : natural) return std_logic is
    begin
      if (t >= 3 and t < 15) or (t >= 30 and t < 60) then return '1'; else return '0'; end if;
    end function;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("tick car | highway farm");
    for t in 0 to 55 loop
      wait until falling_edge(clk);
      car <= car_at(t); wait for 1 ns;
      if hw /= prev_hw or farm /= prev_farm or t = 0 then
        print(" " & integer'image(t) & HT & to_string(car) & "  | " & hw & "  " & farm);
      end if;
      -- safety: never green/yellow in both directions
      if hw /= "RED   " and farm /= "RED   " then
        errors := errors + 1; report "conflicting lights!" severity error;
      end if;
      -- highway yellow only after the minimum green time
      if hw = "YELLOW" and prev_hw = "GREEN " and t - prev_change < 7 then   -- about T_LONG ticks
        errors := errors + 1; report "highway green too short" severity error;
      end if;
      if hw /= prev_hw then prev_change := t; end if;
      if hw = "GREEN " and prev_hw = "RED   " then hg_count := hg_count + 1; end if;
      prev_hw := hw; prev_farm := farm;
    end loop;
    print("highway returned to green " & integer'image(hg_count) & " times");
    if hg_count < 2 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: traffic light controller is safe and follows its timing");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
