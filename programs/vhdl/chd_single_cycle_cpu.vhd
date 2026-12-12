-- Course: CSC384 Computer Hardware Design
-- Unit 4: The Processor - Building a Datapath, A Simple Implementation Scheme
-- Single-cycle MIPS processor (Patterson & Hennessy Fig. 4.24 plus jump):
-- PC, instruction memory, register file, sign extension, ALU with ALU
-- control, data memory, and the main control unit (RegDst, ALUSrc, MemtoReg,
-- RegWrite, MemRead, MemWrite, Branch, Jump, ALUOp). Supports add, sub, and,
-- or, slt, lw, sw, beq, addi and j. Each instruction completes in one clock.
-- The program (assembled by VHDL functions) sums an array of five words.
-- Run: ghdl -a --std=08 chd_single_cycle_cpu.vhd && ghdl -e --std=08 chd_single_cycle_cpu_tb
--      && ghdl -r --std=08 chd_single_cycle_cpu_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package chd_single_cycle_cpu_asm is
  subtype word is std_logic_vector(31 downto 0);
  -- tiny "assembler": build machine words from fields
  function r_type(rs, rt, rd, funct : natural) return word;
  function i_type(op, rs, rt : natural; imm : integer) return word;
  function j_type(op, target_word : natural) return word;
  constant OP_R : natural := 0;  constant OP_LW : natural := 35; constant OP_SW : natural := 43;
  constant OP_BEQ : natural := 4; constant OP_ADDI : natural := 8; constant OP_J : natural := 2;
  constant F_ADD : natural := 32; constant F_SUB : natural := 34; constant F_AND : natural := 36;
  constant F_OR  : natural := 37; constant F_SLT : natural := 42;
end package;

package body chd_single_cycle_cpu_asm is
  function r_type(rs, rt, rd, funct : natural) return word is
  begin
    return "000000" & std_logic_vector(to_unsigned(rs, 5)) & std_logic_vector(to_unsigned(rt, 5)) &
           std_logic_vector(to_unsigned(rd, 5)) & "00000" & std_logic_vector(to_unsigned(funct, 6));
  end function;
  function i_type(op, rs, rt : natural; imm : integer) return word is
  begin
    return std_logic_vector(to_unsigned(op, 6)) & std_logic_vector(to_unsigned(rs, 5)) &
           std_logic_vector(to_unsigned(rt, 5)) & std_logic_vector(to_signed(imm, 16));
  end function;
  function j_type(op, target_word : natural) return word is
  begin
    return std_logic_vector(to_unsigned(op, 6)) & std_logic_vector(to_unsigned(target_word, 26));
  end function;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.chd_single_cycle_cpu_asm.all;

entity chd_single_cycle_cpu is
  port (clk, rst : in std_logic;
        pc_out   : out word;
        instr_out: out word;
        dbg_reg  : in natural range 0 to 31;
        dbg_reg_val : out word;
        dbg_mem  : in natural range 0 to 63;      -- word index into data memory
        dbg_mem_val : out word);
end entity;

architecture rtl of chd_single_cycle_cpu is
  constant T0 : natural := 8; constant T1 : natural := 9; constant T2 : natural := 10;
  constant T3 : natural := 11; constant T4 : natural := 12; constant T5 : natural := 13;
  constant T6 : natural := 14; constant S0 : natural := 16; constant ZERO : natural := 0;

  type rom_t is array (0 to 63) of word;
  constant IMEM : rom_t := (
    0  => i_type(OP_ADDI, ZERO, T0, 0),        -- addi $t0, $zero, 0   pointer
    1  => i_type(OP_ADDI, ZERO, T1, 5),        -- addi $t1, $zero, 5   count
    2  => i_type(OP_ADDI, ZERO, S0, 0),        -- addi $s0, $zero, 0   sum
    3  => i_type(OP_LW, T0, T2, 0),            -- loop: lw  $t2, 0($t0)
    4  => r_type(S0, T2, S0, F_ADD),           --       add $s0, $s0, $t2
    5  => i_type(OP_ADDI, T0, T0, 4),          --       addi $t0, $t0, 4
    6  => i_type(OP_ADDI, T1, T1, -1),         --       addi $t1, $t1, -1
    7  => i_type(OP_BEQ, T1, ZERO, 1),         --       beq $t1, $zero, done
    8  => j_type(OP_J, 3),                     --       j loop
    9  => i_type(OP_SW, ZERO, S0, 20),         -- done: sw  $s0, 20($zero)
    10 => r_type(T2, S0, T3, F_SLT),           --       slt $t3, $t2, $s0
    11 => r_type(ZERO, S0, T4, F_SUB),         --       sub $t4, $zero, $s0
    12 => r_type(S0, T1, T5, F_AND),           --       and $t5, $s0, $t1
    13 => r_type(S0, T3, T6, F_OR),            --       or  $t6, $s0, $t3
    14 => j_type(OP_J, 14),                    -- halt: j halt
    others => (others => '0'));

  type ram_t is array (0 to 63) of word;
  signal dmem : ram_t := (0 => x"00000003", 1 => x"00000009", 2 => x"0000001B",
                          3 => x"00000051", 4 => x"00000005", others => (others => '0'));
  type regs_t is array (0 to 31) of word;
  signal regs : regs_t := (others => (others => '0'));

  signal pc, pc4, instr, imm_ext, rd1, rd2, alu_b, alu_res, slt_res, mem_data, wb_data : word := (others => '0');
  signal write_reg : natural range 0 to 31;
  -- control signals
  signal reg_dst, alu_src, mem_to_reg, reg_write, mem_read, mem_write, branch, jump, zero_f : std_logic;
  signal alu_op : std_logic_vector(1 downto 0);
  signal alu_ctrl : std_logic_vector(3 downto 0);
begin
  -- instruction fetch
  instr <= IMEM(to_integer(unsigned(pc(7 downto 2))));
  pc4 <= std_logic_vector(unsigned(pc) + 4);

  -- main control unit (truth table of Fig. 4.22, plus addi and j)
  process (instr)
  begin
    reg_dst <= '0'; alu_src <= '0'; mem_to_reg <= '0'; reg_write <= '0';
    mem_read <= '0'; mem_write <= '0'; branch <= '0'; jump <= '0'; alu_op <= "00";
    case to_integer(unsigned(instr(31 downto 26))) is
      when OP_R    => reg_dst <= '1'; reg_write <= '1'; alu_op <= "10";
      when OP_LW   => alu_src <= '1'; mem_to_reg <= '1'; reg_write <= '1'; mem_read <= '1';
      when OP_SW   => alu_src <= '1'; mem_write <= '1';
      when OP_BEQ  => branch <= '1'; alu_op <= "01";
      when OP_ADDI => alu_src <= '1'; reg_write <= '1';
      when OP_J    => jump <= '1';
      when others  => null;
    end case;
  end process;

  -- register file read, sign extension, write register mux
  rd1 <= regs(to_integer(unsigned(instr(25 downto 21))));
  rd2 <= regs(to_integer(unsigned(instr(20 downto 16))));
  imm_ext <= std_logic_vector(resize(signed(instr(15 downto 0)), 32));
  write_reg <= to_integer(unsigned(instr(15 downto 11))) when reg_dst = '1'
               else to_integer(unsigned(instr(20 downto 16)));

  -- ALU control and ALU
  process (alu_op, instr)
  begin
    case alu_op is
      when "00" => alu_ctrl <= "0010";
      when "01" => alu_ctrl <= "0110";
      when others =>
        case to_integer(unsigned(instr(5 downto 0))) is
          when F_ADD => alu_ctrl <= "0010"; when F_SUB => alu_ctrl <= "0110";
          when F_AND => alu_ctrl <= "0000"; when F_OR  => alu_ctrl <= "0001";
          when F_SLT => alu_ctrl <= "0111"; when others => alu_ctrl <= "1111";
        end case;
    end case;
  end process;
  alu_b <= imm_ext when alu_src = '1' else rd2;
  slt_res <= x"00000001" when signed(rd1) < signed(alu_b) else x"00000000";
  with alu_ctrl select
    alu_res <= rd1 and alu_b                                       when "0000",
               rd1 or alu_b                                        when "0001",
               std_logic_vector(signed(rd1) + signed(alu_b))       when "0010",
               std_logic_vector(signed(rd1) - signed(alu_b))       when "0110",
               slt_res                                             when "0111",
               x"00000000"                                         when others;
  zero_f <= '1' when alu_res = x"00000000" else '0';

  -- data memory read and write-back mux
  mem_data <= dmem(to_integer(unsigned(alu_res(7 downto 2))));
  wb_data <= mem_data when mem_to_reg = '1' else alu_res;

  -- state elements are written at the end of the cycle
  process (clk, rst)
    variable next_pc : word;
  begin
    if rst = '1' then
      pc <= (others => '0');
    elsif rising_edge(clk) then
      -- next PC: jump, branch target or PC + 4
      if jump = '1' then
        next_pc := pc4(31 downto 28) & instr(25 downto 0) & "00";
      elsif branch = '1' and zero_f = '1' then
        next_pc := std_logic_vector(unsigned(pc4) + shift_left(unsigned(imm_ext), 2));  -- offset x 4
      else
        next_pc := pc4;
      end if;
      pc <= next_pc;
      if reg_write = '1' and write_reg /= 0 then regs(write_reg) <= wb_data; end if;
      if mem_write = '1' then dmem(to_integer(unsigned(alu_res(7 downto 2)))) <= rd2; end if;
    end if;
  end process;

  pc_out <= pc; instr_out <= instr;
  dbg_reg_val <= regs(dbg_reg);
  dbg_mem_val <= dmem(dbg_mem);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.chd_single_cycle_cpu_asm.all;

entity chd_single_cycle_cpu_tb is
end entity;

architecture sim of chd_single_cycle_cpu_tb is
  signal clk, rst : std_logic := '0';
  signal pc, instr, rval, mval : word;
  signal rsel : natural range 0 to 31 := 0;
  signal msel : natural range 0 to 63 := 0;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_single_cycle_cpu port map (clk, rst, pc, instr, rsel, rval, msel, mval);

  stim: process
    variable errors, cycles : natural := 0;
    procedure check_reg(r : natural; name : string; expect : integer) is
    begin
      rsel <= r; wait for 1 ns;
      print(name & " = " & integer'image(to_integer(signed(rval))));
      if to_integer(signed(rval)) /= expect then errors := errors + 1; report name & " wrong" severity error; end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("cycle  PC        instruction");
    while to_integer(unsigned(pc)) /= 56 and cycles < 100 loop     -- 56 = address of "halt"
      if cycles < 12 then
        print(" " & integer'image(cycles + 1) & HT & to_hstring(pc) & "  " & to_hstring(instr));
      end if;
      wait until rising_edge(clk); wait for 1 ns;
      cycles := cycles + 1;
    end loop;
    print("reached halt after " & integer'image(cycles) & " cycles (CPI = 1)");
    check_reg(16, "$s0 (sum of 3,9,27,81,5)", 125);
    check_reg(11, "$t3 = slt($t2, $s0)", 1);
    check_reg(12, "$t4 = 0 - $s0", -125);
    check_reg(13, "$t5 = $s0 and $t1", 0);
    check_reg(14, "$t6 = $s0 or $t3", 125);
    msel <= 5; wait for 1 ns;
    print("Mem[20] (stored by sw) = " & integer'image(to_integer(signed(mval))));
    if to_integer(signed(mval)) /= 125 then errors := errors + 1; end if;
    -- expected cycles: 3 setup + 4 full loops of 6 + last loop of 5 + 5 tail
    if cycles /= 3 + 4 * 6 + 5 + 5 then errors := errors + 1; report "cycle count unexpected" severity error; end if;
    if errors = 0 then print("PASS: single-cycle CPU executed the program correctly");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
