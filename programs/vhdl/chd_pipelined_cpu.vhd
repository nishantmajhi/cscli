-- Course: CSC384 Computer Hardware Design
-- Unit 4: Pipelined Datapath and Control, Data Hazards: Forwarding versus
-- Stalling, Control Hazards
-- Five-stage MIPS pipeline IF ID EX MEM WB (Patterson & Hennessy Ch. 4.6-4.8)
-- with pipeline registers IF/ID, ID/EX, EX/MEM, MEM/WB and
--   * a forwarding unit (EX/MEM and MEM/WB results bypass to the ALU inputs),
--   * a hazard detection unit (load-use: stall one cycle, insert a bubble),
--   * branches resolved in EX with "predict not taken": a taken beq flushes
--     the two younger instructions; j is resolved in ID (one bubble).
-- Instructions: add sub and or slt lw sw beq addi j. The testbench prints
-- the pipeline diagram and checks the registers and memory.
-- Run: ghdl -a --std=08 chd_pipelined_cpu.vhd && ghdl -e --std=08 chd_pipelined_cpu_tb
--      && ghdl -r --std=08 chd_pipelined_cpu_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package chd_pipelined_cpu_asm is
  subtype word is std_logic_vector(31 downto 0);
  function r_type(rs, rt, rd, funct : natural) return word;
  function i_type(op, rs, rt : natural; imm : integer) return word;
  function j_type(op, target_word : natural) return word;
  constant OP_R : natural := 0;  constant OP_LW : natural := 35; constant OP_SW : natural := 43;
  constant OP_BEQ : natural := 4; constant OP_ADDI : natural := 8; constant OP_J : natural := 2;
  constant F_ADD : natural := 32; constant F_SUB : natural := 34; constant F_AND : natural := 36;
  constant F_OR  : natural := 37; constant F_SLT : natural := 42;
  constant NOP : word := (others => '0');          -- sll $0,$0,0
end package;

package body chd_pipelined_cpu_asm is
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
use work.chd_pipelined_cpu_asm.all;

entity chd_pipelined_cpu is
  port (clk, rst : in std_logic;
        -- instruction number in each stage (-1 = bubble), for the diagram
        s_if, s_id, s_ex, s_mem, s_wb : out integer;
        stall_out, flush_out : out std_logic;
        dbg_reg : in natural range 0 to 31;  dbg_reg_val : out word;
        dbg_mem : in natural range 0 to 63;  dbg_mem_val : out word);
end entity;

architecture rtl of chd_pipelined_cpu is
  constant T0 : natural := 8;  constant T1 : natural := 9;  constant T2 : natural := 10;
  constant T3 : natural := 11; constant T4 : natural := 12; constant T5 : natural := 13;
  constant T6 : natural := 14; constant S0 : natural := 16; constant S1 : natural := 17;
  constant S2 : natural := 18; constant S3 : natural := 19; constant Z : natural := 0;

  type rom_t is array (0 to 63) of word;
  constant IMEM : rom_t := (
    0  => i_type(OP_LW, Z, T0, 0),          -- lw  $t0, 0($zero)
    1  => i_type(OP_LW, Z, T1, 4),          -- lw  $t1, 4($zero)
    2  => r_type(T0, T1, T2, F_ADD),        -- add $t2, $t0, $t1   load-use on $t1: stall
    3  => r_type(T2, T0, T3, F_SUB),        -- sub $t3, $t2, $t0   forward $t2 from EX/MEM
    4  => r_type(T3, T2, T4, F_AND),        -- and $t4, $t3, $t2   forward from EX/MEM and MEM/WB
    5  => r_type(T4, T0, T5, F_OR),         -- or  $t5, $t4, $t0
    6  => i_type(OP_SW, Z, T5, 8),          -- sw  $t5, 8($zero)   forward the store data
    7  => r_type(T0, T1, T6, F_SLT),        -- slt $t6, $t0, $t1
    8  => i_type(OP_BEQ, T6, Z, 2),         -- beq $t6, $zero, +2  (not taken)
    9  => i_type(OP_ADDI, Z, S0, 7),        -- addi $s0, $zero, 7
    10 => i_type(OP_BEQ, S0, S0, 2),        -- beq $s0, $s0, +2    (taken: flush 11, 12)
    11 => i_type(OP_ADDI, Z, S1, 99),       -- addi $s1, $zero, 99 (flushed)
    12 => i_type(OP_ADDI, Z, S2, 99),       -- addi $s2, $zero, 99 (flushed)
    13 => i_type(OP_ADDI, Z, S3, 1),        -- addi $s3, $zero, 1
    14 => j_type(OP_J, 14),                 -- halt: j halt
    others => NOP);

  type ram_t is array (0 to 63) of word;
  signal dmem : ram_t := (0 => x"0000000A", 1 => x"00000014", others => (others => '0'));
  type regs_t is array (0 to 31) of word;
  signal regs : regs_t := (others => (others => '0'));

  type ctrl_t is record
    reg_write, mem_to_reg, mem_read, mem_write, branch, alu_src, reg_dst : std_logic;
    alu_op : std_logic_vector(1 downto 0);
  end record;
  constant BUBBLE : ctrl_t := ('0', '0', '0', '0', '0', '0', '0', "00");

  signal pc : unsigned(31 downto 0) := (others => '0');
  -- IF/ID
  signal ifid_instr : word := NOP;
  signal ifid_pc4 : unsigned(31 downto 0) := (others => '0');
  signal ifid_n : integer := -1;
  -- ID/EX
  signal idex_c : ctrl_t := BUBBLE;
  signal idex_rd1, idex_rd2, idex_imm : word := (others => '0');
  signal idex_rs, idex_rt, idex_rd : natural range 0 to 31 := 0;
  signal idex_funct : std_logic_vector(5 downto 0) := (others => '0');
  signal idex_pc4 : unsigned(31 downto 0) := (others => '0');
  signal idex_n : integer := -1;
  -- EX/MEM
  signal exmem_c : ctrl_t := BUBBLE;
  signal exmem_alu, exmem_wdata : word := (others => '0');
  signal exmem_dst : natural range 0 to 31 := 0;
  signal exmem_n : integer := -1;
  -- MEM/WB
  signal memwb_c : ctrl_t := BUBBLE;
  signal memwb_alu, memwb_mem : word := (others => '0');
  signal memwb_dst : natural range 0 to 31 := 0;
  signal memwb_n : integer := -1;

  -- combinational signals
  signal id_c : ctrl_t;
  signal id_rs, id_rt : natural range 0 to 31;
  signal id_rd1, id_rd2, wb_data : word;
  signal stall, ex_taken, id_jump : std_logic;
  signal fwd_a, fwd_b : std_logic_vector(1 downto 0);
  signal alu_a, alu_b_reg, alu_b, alu_res : word;
  signal alu_ctrl : std_logic_vector(3 downto 0);
  signal ex_dst : natural range 0 to 31;
  signal ex_target : unsigned(31 downto 0);
begin
  ---------------------------------------------------------------- ID stage
  id_rs <= to_integer(unsigned(ifid_instr(25 downto 21)));
  id_rt <= to_integer(unsigned(ifid_instr(20 downto 16)));

  process (ifid_instr)
    variable c : ctrl_t;
  begin
    c := BUBBLE;
    case to_integer(unsigned(ifid_instr(31 downto 26))) is
      when OP_R    => if ifid_instr /= NOP then c.reg_dst := '1'; c.reg_write := '1'; c.alu_op := "10"; end if;
      when OP_LW   => c.alu_src := '1'; c.mem_to_reg := '1'; c.reg_write := '1'; c.mem_read := '1';
      when OP_SW   => c.alu_src := '1'; c.mem_write := '1';
      when OP_BEQ  => c.branch := '1'; c.alu_op := "01";
      when OP_ADDI => c.alu_src := '1'; c.reg_write := '1';
      when others  => null;
    end case;
    id_c <= c;
  end process;
  id_jump <= '1' when to_integer(unsigned(ifid_instr(31 downto 26))) = OP_J else '0';

  -- WB result, and register reads that see a write in the same cycle
  wb_data <= memwb_mem when memwb_c.mem_to_reg = '1' else memwb_alu;
  id_rd1 <= wb_data when memwb_c.reg_write = '1' and memwb_dst = id_rs and id_rs /= 0 else regs(id_rs);
  id_rd2 <= wb_data when memwb_c.reg_write = '1' and memwb_dst = id_rt and id_rt /= 0 else regs(id_rt);

  -- hazard detection unit: load followed by a use of its destination
  stall <= '1' when idex_c.mem_read = '1' and (idex_rt = id_rs or idex_rt = id_rt) else '0';

  ---------------------------------------------------------------- EX stage
  -- forwarding unit (Patterson Fig. 4.55 conditions)
  fwd_a <= "10" when exmem_c.reg_write = '1' and exmem_dst /= 0 and exmem_dst = idex_rs else
           "01" when memwb_c.reg_write = '1' and memwb_dst /= 0 and memwb_dst = idex_rs else "00";
  fwd_b <= "10" when exmem_c.reg_write = '1' and exmem_dst /= 0 and exmem_dst = idex_rt else
           "01" when memwb_c.reg_write = '1' and memwb_dst /= 0 and memwb_dst = idex_rt else "00";
  with fwd_a select alu_a <= exmem_alu when "10", wb_data when "01", idex_rd1 when others;
  with fwd_b select alu_b_reg <= exmem_alu when "10", wb_data when "01", idex_rd2 when others;
  alu_b <= idex_imm when idex_c.alu_src = '1' else alu_b_reg;

  process (idex_c, idex_funct)
  begin
    case idex_c.alu_op is
      when "00" => alu_ctrl <= "0010";
      when "01" => alu_ctrl <= "0110";
      when others =>
        case to_integer(unsigned(idex_funct)) is
          when F_ADD => alu_ctrl <= "0010"; when F_SUB => alu_ctrl <= "0110";
          when F_AND => alu_ctrl <= "0000"; when F_OR  => alu_ctrl <= "0001";
          when F_SLT => alu_ctrl <= "0111"; when others => alu_ctrl <= "1111";
        end case;
    end case;
  end process;

  process (alu_ctrl, alu_a, alu_b)
  begin
    case alu_ctrl is
      when "0000" => alu_res <= alu_a and alu_b;
      when "0001" => alu_res <= alu_a or alu_b;
      when "0010" => alu_res <= std_logic_vector(signed(alu_a) + signed(alu_b));
      when "0110" => alu_res <= std_logic_vector(signed(alu_a) - signed(alu_b));
      when "0111" =>
        if signed(alu_a) < signed(alu_b) then alu_res <= x"00000001"; else alu_res <= x"00000000"; end if;
      when others => alu_res <= (others => '0');
    end case;
  end process;

  ex_dst <= idex_rd when idex_c.reg_dst = '1' else idex_rt;
  ex_taken <= '1' when idex_c.branch = '1' and alu_res = x"00000000" else '0';
  ex_target <= idex_pc4 + shift_left(unsigned(idex_imm), 2);

  ---------------------------------------------------------------- clocked part
  process (clk, rst)
  begin
    if rst = '1' then
      pc <= (others => '0'); ifid_instr <= NOP; ifid_n <= -1;
      idex_c <= BUBBLE; idex_n <= -1; exmem_c <= BUBBLE; exmem_n <= -1; memwb_c <= BUBBLE; memwb_n <= -1;
    elsif rising_edge(clk) then
      -- WB: write the register file
      if memwb_c.reg_write = '1' and memwb_dst /= 0 then regs(memwb_dst) <= wb_data; end if;

      -- MEM -> WB
      memwb_c <= exmem_c; memwb_alu <= exmem_alu; memwb_dst <= exmem_dst; memwb_n <= exmem_n;
      memwb_mem <= dmem(to_integer(unsigned(exmem_alu(7 downto 2))));
      if exmem_c.mem_write = '1' then dmem(to_integer(unsigned(exmem_alu(7 downto 2)))) <= exmem_wdata; end if;

      -- EX -> MEM
      exmem_c <= idex_c; exmem_alu <= alu_res; exmem_wdata <= alu_b_reg;
      exmem_dst <= ex_dst; exmem_n <= idex_n;

      -- ID -> EX (a bubble when stalling or flushing)
      if stall = '1' or ex_taken = '1' then
        idex_c <= BUBBLE; idex_n <= -1;
      else
        idex_c <= id_c; idex_n <= ifid_n;
      end if;
      idex_rd1 <= id_rd1; idex_rd2 <= id_rd2;
      idex_imm <= std_logic_vector(resize(signed(ifid_instr(15 downto 0)), 32));
      idex_rs <= id_rs; idex_rt <= id_rt;
      idex_rd <= to_integer(unsigned(ifid_instr(15 downto 11)));
      idex_funct <= ifid_instr(5 downto 0); idex_pc4 <= ifid_pc4;

      -- IF -> ID and the PC
      if ex_taken = '1' then                      -- branch taken: flush IF/ID, redirect
        pc <= ex_target; ifid_instr <= NOP; ifid_n <= -1;
      elsif stall = '1' then                      -- load-use: hold PC and IF/ID
        null;
      elsif id_jump = '1' then                    -- jump: redirect, squash the fetched instruction
        pc <= ifid_pc4(31 downto 28) & unsigned(ifid_instr(25 downto 0)) & "00";
        ifid_instr <= NOP; ifid_n <= -1;
      else
        ifid_instr <= IMEM(to_integer(pc(7 downto 2))); ifid_pc4 <= pc + 4;
        ifid_n <= to_integer(pc(7 downto 2));
        pc <= pc + 4;
      end if;
    end if;
  end process;

  s_if <= to_integer(pc(7 downto 2)); s_id <= ifid_n; s_ex <= idex_n; s_mem <= exmem_n; s_wb <= memwb_n;
  stall_out <= stall; flush_out <= ex_taken;
  dbg_reg_val <= regs(dbg_reg);
  dbg_mem_val <= dmem(dbg_mem);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.chd_pipelined_cpu_asm.all;

entity chd_pipelined_cpu_tb is
end entity;

architecture sim of chd_pipelined_cpu_tb is
  signal clk, rst, stall, flush : std_logic := '0';
  signal s_if, s_id, s_ex, s_mem, s_wb : integer;
  signal rsel : natural range 0 to 31 := 0;
  signal msel : natural range 0 to 63 := 0;
  signal rval, mval : word;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function cell(n : integer) return string is
  begin
    if n < 0 then return "  --  ";
    elsif n < 10 then return "  I" & integer'image(n) & "  ";
    else return "  I" & integer'image(n) & " "; end if;
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_pipelined_cpu
    port map (clk, rst, s_if, s_id, s_ex, s_mem, s_wb, stall, flush, rsel, rval, msel, mval);

  stim: process
    variable errors, stalls, flushes : natural := 0;
    type exp_t is array (natural range <>) of integer;
    constant REGS_CHK : exp_t := (8, 9, 10, 11, 12, 13, 14, 16, 17, 18, 19);
    constant VALS_CHK : exp_t := (10, 20, 30, 20, 20, 30, 1, 7, 0, 0, 1);
    variable note : line;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("cyc |  IF    ID    EX    MEM   WB  |");
    for cyc in 1 to 22 loop
      wait for 1 ns;
      if stall = '1' then write(note, string'(" stall (load-use)")); stalls := stalls + 1; end if;
      if flush = '1' then write(note, string'(" branch taken: flush")); flushes := flushes + 1; end if;
      if note = null then write(note, string'("")); end if;
      print(" " & integer'image(cyc) & HT & "|" & cell(s_if) & cell(s_id) & cell(s_ex) & cell(s_mem) &
            cell(s_wb) & "|" & note.all);
      deallocate(note);
      wait until rising_edge(clk);
    end loop;
    print("stall cycles = " & integer'image(stalls) & ", taken-branch flushes = " & integer'image(flushes));
    for k in REGS_CHK'range loop
      rsel <= REGS_CHK(k); wait for 1 ns;
      print("$" & integer'image(REGS_CHK(k)) & " = " & integer'image(to_integer(signed(rval))));
      if to_integer(signed(rval)) /= VALS_CHK(k) then errors := errors + 1; report "register wrong" severity error; end if;
    end loop;
    msel <= 2; wait for 1 ns;
    print("Mem[8] = " & integer'image(to_integer(signed(mval))));
    if to_integer(signed(mval)) /= 30 then errors := errors + 1; end if;
    if stalls /= 1 or flushes /= 1 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: pipelined CPU with forwarding, stalling and flushing verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
