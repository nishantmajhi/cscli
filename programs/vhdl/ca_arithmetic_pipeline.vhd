-- Course: CSC213 Computer Architecture
-- Unit 6: Pipelining - Concept and Demonstration with Example
-- Mano's 3-segment arithmetic pipeline computing Ai * Bi + Ci for a stream
-- of operands: segment 1 R1 <- Ai, R2 <- Bi; segment 2 R3 <- R1 * R2,
-- R4 <- Ci; segment 3 R5 <- R3 + R4. After the pipeline fills (k - 1 = 2
-- clocks) one result emerges every clock.
-- Run: ghdl -a --std=08 ca_arithmetic_pipeline.vhd && ghdl -e --std=08 ca_arithmetic_pipeline_tb
--      && ghdl -r --std=08 ca_arithmetic_pipeline_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_arithmetic_pipeline is
  port (clk, rst : in std_logic;
        a, b, c  : in unsigned(7 downto 0);
        valid_in : in std_logic;
        result   : out unsigned(16 downto 0);
        valid_out: out std_logic);
end entity;

architecture rtl of ca_arithmetic_pipeline is
  signal r1, r2 : unsigned(7 downto 0) := (others => '0');
  signal r3 : unsigned(15 downto 0) := (others => '0');
  signal r4 : unsigned(7 downto 0) := (others => '0');
  signal r5 : unsigned(16 downto 0) := (others => '0');
  signal c_delay : unsigned(7 downto 0) := (others => '0');   -- Ci travels with its operands
  signal v1, v2, v3 : std_logic := '0';
begin
  process (clk, rst)
  begin
    if rst = '1' then
      v1 <= '0'; v2 <= '0'; v3 <= '0';
    elsif rising_edge(clk) then
      -- segment 1: input registers
      r1 <= a; r2 <= b; c_delay <= c; v1 <= valid_in;
      -- segment 2: multiplier
      r3 <= r1 * r2; r4 <= c_delay; v2 <= v1;
      -- segment 3: adder
      r5 <= ('0' & r3) + r4; v3 <= v2;
    end if;
  end process;
  result <= r5; valid_out <= v3;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_arithmetic_pipeline_tb is
end entity;

architecture sim of ca_arithmetic_pipeline_tb is
  signal clk, rst, vin, vout : std_logic := '0';
  signal a, b, c : unsigned(7 downto 0) := (others => '0');
  signal result : unsigned(16 downto 0);
  signal done : boolean := false;
  type arr is array (1 to 7) of natural;
  constant AV : arr := (1, 2, 3, 4, 5, 6, 7);
  constant BV : arr := (10, 20, 30, 40, 50, 60, 255);
  constant CV : arr := (3, 3, 3, 9, 9, 9, 200);
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_arithmetic_pipeline port map (clk, rst, a, b, c, vin, result, vout);

  -- feed one set of operands per clock
  feed: process
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    for i in 1 to 7 loop
      wait until falling_edge(clk);
      a <= to_unsigned(AV(i), 8); b <= to_unsigned(BV(i), 8); c <= to_unsigned(CV(i), 8); vin <= '1';
    end loop;
    wait until falling_edge(clk); vin <= '0';
    wait;
  end process;

  -- collect results and compare with the expected stream
  check: process
    variable k, errors, cycles : natural := 0;
  begin
    while k < 7 and cycles < 30 loop
      wait until rising_edge(clk); wait for 1 ns;
      cycles := cycles + 1;
      if vout = '1' then
        k := k + 1;
        print("clock " & integer'image(cycles) & ": A" & integer'image(k) & "*B" & integer'image(k) &
              "+C" & integer'image(k) & " = " & integer'image(AV(k)) & "*" & integer'image(BV(k)) & "+" &
              integer'image(CV(k)) & " = " & integer'image(to_integer(result)));
        if to_integer(result) /= AV(k) * BV(k) + CV(k) then
          errors := errors + 1; report "pipeline result wrong" severity error;
        end if;
      end if;
    end loop;
    print("first result after the 3-segment latency, then one per clock: n = 7 tasks need k + n - 1 = 9 clocks");
    if errors = 0 and k = 7 then print("PASS: arithmetic pipeline verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
