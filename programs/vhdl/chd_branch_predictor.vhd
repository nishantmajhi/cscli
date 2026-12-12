-- Course: CSC384 Computer Hardware Design
-- Unit 4: Control Hazards - dynamic branch prediction
-- A branch history table of 16 entries indexed by PC bits 5..2, built two
-- ways: 1-bit predictors (remember the last outcome) and 2-bit saturating
-- counters (strongly/weakly not taken, weakly/strongly taken). The
-- testbench runs a nested loop whose inner branch is taken 3 times then not
-- taken, and compares the accuracy (the 2-bit scheme mispredicts once per
-- inner loop instead of twice).
-- Run: ghdl -a --std=08 chd_branch_predictor.vhd && ghdl -e --std=08 chd_branch_predictor_tb
--      && ghdl -r --std=08 chd_branch_predictor_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_branch_predictor is
  port (clk, rst : in std_logic;
        pc       : in unsigned(31 downto 0);
        predict1, predict2 : out std_logic;      -- 1 = predict taken
        update   : in std_logic;                 -- branch resolved this cycle
        taken    : in std_logic);                -- actual outcome
end entity;

architecture rtl of chd_branch_predictor is
  type bht1_t is array (0 to 15) of std_logic;
  type bht2_t is array (0 to 15) of unsigned(1 downto 0);  -- 00 SNT, 01 WNT, 10 WT, 11 ST
  signal bht1 : bht1_t := (others => '0');
  signal bht2 : bht2_t := (others => "01");
  signal idx : natural range 0 to 15;
begin
  idx <= to_integer(pc(5 downto 2));
  predict1 <= bht1(idx);
  predict2 <= bht2(idx)(1);                     -- MSB of the counter is the prediction

  process (clk, rst)
  begin
    if rst = '1' then
      bht1 <= (others => '0'); bht2 <= (others => "01");
    elsif rising_edge(clk) and update = '1' then
      bht1(idx) <= taken;
      if taken = '1' and bht2(idx) /= "11" then bht2(idx) <= bht2(idx) + 1;    -- saturate at 3
      elsif taken = '0' and bht2(idx) /= "00" then bht2(idx) <= bht2(idx) - 1; -- saturate at 0
      end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_branch_predictor_tb is
end entity;

architecture sim of chd_branch_predictor_tb is
  signal clk, rst, update, taken, p1, p2 : std_logic := '0';
  signal pc : unsigned(31 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_branch_predictor port map (clk, rst, pc, p1, p2, update, taken);

  stim: process
    constant INNER_PC : unsigned(31 downto 0) := x"00400010";
    constant OUTER_PC : unsigned(31 downto 0) := x"00400020";
    variable miss1, miss2, total, errors : natural := 0;
    variable l1, l2 : line;
    procedure branch(addr : unsigned(31 downto 0); outcome : std_logic; trace : boolean) is
    begin
      wait until falling_edge(clk);
      pc <= addr; taken <= outcome; update <= '1'; wait for 1 ns;
      total := total + 1;
      if p1 /= outcome then miss1 := miss1 + 1; end if;
      if p2 /= outcome then miss2 := miss2 + 1; end if;
      if trace then
        write(l1, to_string(outcome) & to_string(p1) & " ");
        write(l2, to_string(outcome) & to_string(p2) & " ");
      end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    -- for (i = 0; i < 10; i++) for (j = 0; j < 4; j++) ...: inner branch T T T N
    for i in 1 to 10 loop
      for j in 1 to 4 loop
        if j < 4 then branch(INNER_PC, '1', i = 3); else branch(INNER_PC, '0', i = 3); end if;
      end loop;
      if i < 10 then branch(OUTER_PC, '1', false); else branch(OUTER_PC, '0', false); end if;
    end loop;
    wait until falling_edge(clk); update <= '0';
    print("inner loop, 3rd outer iteration (outcome,prediction):");
    print("  1-bit: " & l1.all);
    print("  2-bit: " & l2.all);
    print("branches = " & integer'image(total) & ", mispredictions: 1-bit = " & integer'image(miss1) &
          ", 2-bit = " & integer'image(miss2));
    print("accuracy: 1-bit " & integer'image(100 * (total - miss1) / total) & "%, 2-bit " &
          integer'image(100 * (total - miss2) / total) & "%");
    if miss2 >= miss1 then errors := errors + 1; report "2-bit predictor should be better" severity error; end if;
    if errors = 0 then print("PASS: branch predictors verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
