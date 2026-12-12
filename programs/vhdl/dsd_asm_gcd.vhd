-- Course: CSC417 Digital System Design
-- Unit 6: Realization with ASM Diagrams (datapath + controller)
-- GCD calculator designed from an ASM chart:
--   IDLE : wait for START; load A <- X, B <- Y
--   TEST : if A = B -> DONE; if A > B -> A <- A - B else B <- B - A; repeat
--   DONE : raise READY with the result, go back to IDLE when START is low
-- The controller (state box decisions) and the datapath (registers,
-- subtractor, comparator) are separate processes, as in the ASM method.
-- Run: ghdl -a --std=08 dsd_asm_gcd.vhd && ghdl -e --std=08 dsd_asm_gcd_tb
--      && ghdl -r --std=08 dsd_asm_gcd_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_asm_gcd is
  port (clk, rst, start : in std_logic;
        x, y   : in unsigned(7 downto 0);
        result : out unsigned(7 downto 0);
        ready  : out std_logic);
end entity;

architecture asm of dsd_asm_gcd is
  type state_t is (IDLE, TEST, DONE);
  signal state : state_t := IDLE;
  signal a, b : unsigned(7 downto 0) := (others => '0');
  -- control signals from the controller to the datapath
  signal load, sub_a, sub_b : std_logic;
  -- status signals from the datapath to the controller
  signal eq, gt : std_logic;
begin
  ---------------- datapath ----------------
  eq <= '1' when a = b else '0';
  gt <= '1' when a > b else '0';
  process (clk)
  begin
    if rising_edge(clk) then
      if load = '1' then a <= x; b <= y;
      elsif sub_a = '1' then a <= a - b;
      elsif sub_b = '1' then b <= b - a;
      end if;
    end if;
  end process;
  result <= a;

  ---------------- controller ----------------
  process (clk, rst)
  begin
    if rst = '1' then state <= IDLE;
    elsif rising_edge(clk) then
      case state is
        when IDLE => if start = '1' then state <= TEST; end if;
        when TEST => if eq = '1' then state <= DONE; end if;
        when DONE => if start = '0' then state <= IDLE; end if;
      end case;
    end if;
  end process;
  -- conditional outputs of the ASM chart
  load  <= '1' when state = IDLE and start = '1' else '0';
  sub_a <= '1' when state = TEST and eq = '0' and gt = '1' else '0';
  sub_b <= '1' when state = TEST and eq = '0' and gt = '0' else '0';
  ready <= '1' when state = DONE else '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_asm_gcd_tb is
end entity;

architecture sim of dsd_asm_gcd_tb is
  signal clk, rst, start, ready : std_logic := '0';
  signal x, y, result : unsigned(7 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function gcd(p, q : natural) return natural is
    variable a : natural := p; variable b : natural := q; variable t : natural;
  begin
    while b /= 0 loop t := a mod b; a := b; b := t; end loop;
    return a;
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_asm_gcd port map (clk, rst, start, x, y, result, ready);

  stim: process
    variable errors, cycles, count : natural := 0;
    procedure run(p, q : natural; show : boolean) is
    begin
      wait until falling_edge(clk);
      x <= to_unsigned(p, 8); y <= to_unsigned(q, 8); start <= '1';
      cycles := 0;
      loop
        wait until rising_edge(clk); wait for 1 ns; cycles := cycles + 1;
        exit when ready = '1';
      end loop;
      if show then
        print("GCD(" & integer'image(p) & ", " & integer'image(q) & ") = " &
              integer'image(to_integer(result)) & "  in " & integer'image(cycles) & " clocks");
      end if;
      if to_integer(result) /= gcd(p, q) then errors := errors + 1; report "GCD wrong" severity error; end if;
      count := count + 1;
      wait until falling_edge(clk); start <= '0';
      wait until rising_edge(clk);
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    run(48, 18, true); run(252, 105, true); run(17, 5, true); run(100, 100, true); run(1, 255, true);
    for p in 1 to 255 loop
      if p mod 17 = 0 then
        for q in 1 to 255 loop
          if q mod 23 = 0 then run(p, q, false); end if;
        end loop;
      end if;
    end loop;
    print(integer'image(count) & " GCD computations checked");
    if errors = 0 then print("PASS: ASM-based GCD processor verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
