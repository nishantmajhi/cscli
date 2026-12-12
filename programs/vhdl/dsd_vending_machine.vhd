-- Course: CSC417 Digital System Design
-- Unit 6: Synthesis of Synchronous FSM - Design of input forming and output forming logic
-- Vending machine FSM: an item costs Rs 15; it accepts Rs 5 and Rs 10 coins
-- (one per clock). States record the amount inserted (0, 5, 10). When 15 or
-- more is reached it dispenses the item (Mealy output) and returns Rs 5
-- change if 20 was inserted.
-- Run: ghdl -a --std=08 dsd_vending_machine.vhd && ghdl -e --std=08 dsd_vending_machine_tb
--      && ghdl -r --std=08 dsd_vending_machine_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_vending_machine is
  port (clk, rst : in std_logic;
        coin5, coin10 : in std_logic;          -- at most one is 1 in a clock cycle
        dispense, change5 : out std_logic;
        credit : out natural);                 -- amount held (for display)
end entity;

architecture fsm of dsd_vending_machine is
  type state_t is (S0, S5, S10);
  signal state, nxt : state_t := S0;
begin
  -- state register
  process (clk, rst)
  begin
    if rst = '1' then state <= S0;
    elsif rising_edge(clk) then state <= nxt;
    end if;
  end process;

  -- input forming (next state) and output forming logic
  process (state, coin5, coin10)
  begin
    nxt <= state; dispense <= '0'; change5 <= '0';
    case state is
      when S0 =>
        if coin5 = '1' then nxt <= S5;
        elsif coin10 = '1' then nxt <= S10; end if;
      when S5 =>
        if coin5 = '1' then nxt <= S10;
        elsif coin10 = '1' then nxt <= S0; dispense <= '1'; end if;            -- 15
      when S10 =>
        if coin5 = '1' then nxt <= S0; dispense <= '1';                        -- 15
        elsif coin10 = '1' then nxt <= S0; dispense <= '1'; change5 <= '1'; end if;  -- 20
    end case;
  end process;

  with state select credit <= 0 when S0, 5 when S5, 10 when S10;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_vending_machine_tb is
end entity;

architecture sim of dsd_vending_machine_tb is
  signal clk, rst, c5, c10, disp, chg : std_logic := '0';
  signal credit : natural;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_vending_machine port map (clk, rst, c5, c10, disp, chg, credit);

  stim: process
    -- coin sequence: 5 = Rs 5, 10 = Rs 10, 0 = no coin
    type coins_t is array (natural range <>) of natural;
    constant COINS : coins_t := (5, 10, 0, 10, 5, 0, 10, 10, 5, 5, 5, 5, 0, 5, 10);
    variable errors, model, items, change : natural := 0;
    variable e_disp, e_chg : std_logic;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("coin | credit before | dispense change");
    for k in COINS'range loop
      wait until falling_edge(clk);
      c5 <= '0'; c10 <= '0';
      if COINS(k) = 5 then c5 <= '1'; elsif COINS(k) = 10 then c10 <= '1'; end if;
      wait for 1 ns;
      -- reference model
      model := model + COINS(k); e_disp := '0'; e_chg := '0';
      if model >= 15 then
        e_disp := '1';
        if model = 20 then e_chg := '1'; end if;
        model := 0;
      end if;
      print(" " & integer'image(COINS(k)) & HT & "| " & integer'image(credit) & HT & HT & "| " &
            to_string(disp) & "        " & to_string(chg));
      if disp /= e_disp or chg /= e_chg then errors := errors + 1; report "vending output wrong" severity error; end if;
      if disp = '1' then items := items + 1; end if;
      if chg = '1' then change := change + 5; end if;
    end loop;
    print("items dispensed = " & integer'image(items) & ", change returned = Rs " & integer'image(change));
    if errors = 0 and items = 5 then print("PASS: vending machine FSM verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
