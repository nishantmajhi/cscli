-- Course: CSC213 Computer Architecture
-- Unit 6: Pipelining - Four-Segment Instruction Pipeline, Pipeline Conflicts
-- A 4-segment instruction pipeline FI (fetch instruction), DA (decode and
-- calculate address), FO (fetch operands) and EX (execute) for a tiny
-- register machine. Data conflicts are solved by operand forwarding from EX
-- to FO; a JMP is resolved in EX and the three younger instructions are
-- flushed (branch penalty). The testbench prints the space-time diagram and
-- the speedup equation S = nk / (k + n - 1).
-- Instruction: op(15-12) rd(11-8) rs(7-4) rt(3-0), imm = bits 7-0.
--   0 NOP | 1 ADD rd,rs,rt | 2 SUB rd,rs,rt | 3 LDI rd,imm | 4 JMP imm | 5 HALT
-- Run: ghdl -a --std=08 ca_instruction_pipeline.vhd && ghdl -e --std=08 ca_instruction_pipeline_tb
--      && ghdl -r --std=08 ca_instruction_pipeline_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_instruction_pipeline is
  port (clk, rst : in std_logic;
        halted   : out std_logic;
        fi_pc, da_pc, fo_pc, ex_pc : out integer;    -- address in each segment, -1 = empty
        dbg_reg  : in  natural range 0 to 15;
        dbg_val  : out integer);
end entity;

architecture rtl of ca_instruction_pipeline is
  type imem_t is array (0 to 15) of std_logic_vector(15 downto 0);
  constant IMEM : imem_t := (
    0 => x"3105",   -- LDI R1, 5
    1 => x"3207",   -- LDI R2, 7
    2 => x"1312",   -- ADD R3, R1, R2   (R2 forwarded from EX)
    3 => x"2431",   -- SUB R4, R3, R1   (R3 forwarded from EX)
    4 => x"4007",   -- JMP 7
    5 => x"3563",   -- LDI R5, 99       (flushed)
    6 => x"3663",   -- LDI R6, 99       (flushed)
    7 => x"1743",   -- ADD R7, R4, R3
    8 => x"5000",   -- HALT
    others => x"0000");

  type regs_t is array (0 to 15) of integer;
  signal regs : regs_t := (others => 0);
  signal pc : natural range 0 to 15 := 0;
  signal stop : std_logic := '0';

  -- pipeline registers between the segments
  signal da_ir : std_logic_vector(15 downto 0) := (others => '0');
  signal da_v  : boolean := false;  signal da_a : integer := -1;
  signal fo_op, fo_rd, fo_rs, fo_rt : natural range 0 to 15 := 0;
  signal fo_imm : natural range 0 to 255 := 0;
  signal fo_v  : boolean := false;  signal fo_a : integer := -1;
  signal ex_op, ex_rd : natural range 0 to 15 := 0;
  signal ex_x, ex_y : integer := 0;
  signal ex_imm : natural range 0 to 255 := 0;
  signal ex_v  : boolean := false;  signal ex_a : integer := -1;

  signal ex_result : integer;
  signal ex_writes, ex_jump : boolean;
begin
  -- EX segment (combinational part): the ALU
  with ex_op select
    ex_result <= ex_x + ex_y when 1,
                 ex_x - ex_y when 2,
                 ex_imm      when 3,
                 0           when others;
  ex_writes <= ex_v and (ex_op = 1 or ex_op = 2 or ex_op = 3);
  ex_jump   <= ex_v and ex_op = 4;

  process (clk, rst)
    variable x, y : integer;
  begin
    if rst = '1' then
      pc <= 0; da_v <= false; fo_v <= false; ex_v <= false; stop <= '0';
      da_a <= -1; fo_a <= -1; ex_a <= -1;
    elsif rising_edge(clk) and stop = '0' then
      -- EX: write back the result / take the jump / halt
      if ex_writes then regs(ex_rd) <= ex_result; end if;
      if ex_v and ex_op = 5 then stop <= '1'; end if;

      -- FO -> EX: read operands, forwarding the result being produced in EX
      x := regs(fo_rs); y := regs(fo_rt);
      if ex_writes and ex_rd = fo_rs then x := ex_result; end if;
      if ex_writes and ex_rd = fo_rt then y := ex_result; end if;
      ex_op <= fo_op; ex_rd <= fo_rd; ex_x <= x; ex_y <= y; ex_imm <= fo_imm;
      ex_v <= fo_v; ex_a <= fo_a;

      -- DA -> FO: decode the fields
      fo_op <= to_integer(unsigned(da_ir(15 downto 12)));
      fo_rd <= to_integer(unsigned(da_ir(11 downto 8)));
      fo_rs <= to_integer(unsigned(da_ir(7 downto 4)));
      fo_rt <= to_integer(unsigned(da_ir(3 downto 0)));
      fo_imm <= to_integer(unsigned(da_ir(7 downto 0)));
      fo_v <= da_v; fo_a <= da_a;

      -- FI -> DA: fetch the next instruction
      da_ir <= IMEM(pc); da_v <= true; da_a <= pc;
      if pc < 15 then pc <= pc + 1; end if;

      -- a jump in EX flushes the three instructions behind it
      if ex_jump then
        pc <= ex_imm;
        da_v <= false; fo_v <= false; ex_v <= false;
        da_a <= -1; fo_a <= -1; ex_a <= -1;
        da_ir <= (others => '0'); fo_op <= 0;
      end if;
    end if;
  end process;

  halted <= stop;
  fi_pc <= pc when stop = '0' else -1;
  da_pc <= da_a when da_v else -1;
  fo_pc <= fo_a when fo_v else -1;
  ex_pc <= ex_a when ex_v else -1;
  dbg_val <= regs(dbg_reg);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity ca_instruction_pipeline_tb is
end entity;

architecture sim of ca_instruction_pipeline_tb is
  signal clk, rst, halted : std_logic := '0';
  signal fi, da, fo, ex, val : integer;
  signal reg : natural range 0 to 15 := 0;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function cell(a : integer) return string is
  begin
    if a < 0 then return "  -   ";
    elsif a < 10 then return " I" & integer'image(a) & "   ";
    else return " I" & integer'image(a) & "  "; end if;
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_instruction_pipeline port map (clk, rst, halted, fi, da, fo, ex, reg, val);

  stim: process
    variable errors, cycle : natural := 0;
    type exp_t is array (1 to 7) of integer;
    constant EXPECT : exp_t := (5, 7, 12, 7, 0, 0, 19);
    variable s : real;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("space-time diagram (Ik = instruction at address k)");
    print("cycle |  FI    DA    FO    EX");
    while halted = '0' and cycle < 40 loop
      cycle := cycle + 1;
      print("  " & integer'image(cycle) & HT & "| " & cell(fi) & cell(da) & cell(fo) & cell(ex));
      wait until rising_edge(clk); wait for 1 ns;
    end loop;
    print("halted after " & integer'image(cycle) & " cycles; 3 cycles lost to the JMP flush");
    for r in 1 to 7 loop
      reg <= r; wait for 1 ns;
      print("R" & integer'image(r) & " = " & integer'image(val));
      if val /= EXPECT(r) then errors := errors + 1; report "register wrong" severity error; end if;
    end loop;
    -- speedup of an ideal k-segment pipeline over n tasks (no conflicts)
    s := real(100 * 4) / real(4 + 100 - 1);
    print("ideal speedup for k=4, n=100: S = nk/(k+n-1) = " & real'image(s));
    if errors = 0 then print("PASS: pipeline with forwarding and branch flush verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
