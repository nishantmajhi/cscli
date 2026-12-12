-- Course: CSC213 Computer Architecture
-- Unit 3: Basic Computer Organization and Design - hardwired control unit
-- Mano's Basic Computer (16-bit words, 12-bit addresses) with a hardwired
-- control unit: sequence counter SC + 4x16 decoder give timing signals
-- T0..T15, a 3x8 decoder on IR(14-12) gives D0..D7. Implements the fetch /
-- decode / indirect cycle, all memory-reference instructions (AND ADD LDA
-- STA BUN BSA ISZ) and the register-reference instructions (CLA CLE CMA CME
-- CIR CIL INC SPA SNA SZA SZE HLT). I/O and interrupts are omitted.
-- The testbench runs a program that sums an array (indirect addressing, ISZ
-- loop) and negates the sum in a BSA subroutine.
-- Run: ghdl -a --std=08 ca_basic_computer.vhd && ghdl -e --std=08 ca_basic_computer_tb
--      && ghdl -r --std=08 ca_basic_computer_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_basic_computer is
  port (clk, rst : in std_logic;
        halted   : out std_logic;
        ac_out   : out std_logic_vector(15 downto 0);
        dbg_addr : in  std_logic_vector(11 downto 0);   -- memory peek port for the testbench
        dbg_data : out std_logic_vector(15 downto 0));
end entity;

architecture rtl of ca_basic_computer is
  type mem_t is array (0 to 4095) of std_logic_vector(15 downto 0);

  -- the program in memory (hex), see the testbench for the listing
  function init_mem return mem_t is
    variable m : mem_t := (others => x"0000");
  begin
    m(16#000#) := x"7800";  -- CLA
    m(16#001#) := x"9010";  -- ADD I 010   AC <- AC + M[M[010]]
    m(16#002#) := x"6010";  -- ISZ 010     pointer++
    m(16#003#) := x"6011";  -- ISZ 011     count++, skip next when it reaches 0
    m(16#004#) := x"4001";  -- BUN 001     loop
    m(16#005#) := x"3012";  -- STA 012     SUM <- AC
    m(16#006#) := x"5030";  -- BSA 030     call NEG subroutine
    m(16#007#) := x"3013";  -- STA 013     NSUM <- AC
    m(16#008#) := x"7001";  -- HLT
    m(16#010#) := x"0020";  -- PTR: address of the array
    m(16#011#) := x"FFFD";  -- CNT: -3
    m(16#020#) := x"0005";  -- array: 5, 7, 12
    m(16#021#) := x"0007";
    m(16#022#) := x"000C";
    m(16#030#) := x"0000";  -- NEG: return address stored here by BSA
    m(16#031#) := x"7200";  --      CMA
    m(16#032#) := x"7020";  --      INC   (2's complement of AC)
    m(16#033#) := x"C030";  --      BUN I 030  return
    return m;
  end function;

  signal mem : mem_t := init_mem;
  signal ar, pc : unsigned(11 downto 0) := (others => '0');
  signal dr, ac, ir : std_logic_vector(15 downto 0) := (others => '0');
  signal e, i_bit, s : std_logic := '0';          -- S = start/stop flip-flop
  signal sc : unsigned(3 downto 0) := (others => '0');
  signal t  : std_logic_vector(15 downto 0);      -- timing signals T0..T15
  signal d  : std_logic_vector(7 downto 0);       -- decoded opcode D0..D7
begin
  -- 4x16 timing decoder and 3x8 operation decoder
  tdec: for k in 0 to 15 generate
    t(k) <= '1' when sc = k else '0';
  end generate;
  ddec: for k in 0 to 7 generate
    d(k) <= '1' when unsigned(ir(14 downto 12)) = k else '0';
  end generate;

  control: process (clk, rst)
    variable sum : unsigned(16 downto 0);
    variable b   : std_logic_vector(11 downto 0);
  begin
    if rst = '1' then
      pc <= (others => '0'); sc <= (others => '0'); s <= '1'; ac <= (others => '0'); e <= '0';
    elsif rising_edge(clk) and s = '1' then
      sc <= sc + 1;                                 -- INR SC, unless cleared below
      if t(0) = '1' then                            -- T0: AR <- PC
        ar <= pc;
      elsif t(1) = '1' then                         -- T1: IR <- M[AR], PC <- PC + 1
        ir <= mem(to_integer(ar)); pc <= pc + 1;
      elsif t(2) = '1' then                         -- T2: decode, AR <- IR(0-11), I <- IR(15)
        ar <= unsigned(ir(11 downto 0)); i_bit <= ir(15);
      elsif d(7) = '1' and t(3) = '1' then          -- register-reference (I = 0)
        b := ir(11 downto 0);
        if b(11) = '1' then ac <= (others => '0'); end if;               -- CLA
        if b(10) = '1' then e <= '0'; end if;                            -- CLE
        if b(9)  = '1' then ac <= not ac; end if;                        -- CMA
        if b(8)  = '1' then e <= not e; end if;                          -- CME
        if b(7)  = '1' then ac <= e & ac(15 downto 1); e <= ac(0); end if;  -- CIR
        if b(6)  = '1' then ac <= ac(14 downto 0) & e; e <= ac(15); end if; -- CIL
        if b(5)  = '1' then ac <= std_logic_vector(unsigned(ac) + 1); end if; -- INC
        if (b(4) = '1' and ac(15) = '0') or                              -- SPA
           (b(3) = '1' and ac(15) = '1') or                              -- SNA
           (b(2) = '1' and unsigned(ac) = 0) or                          -- SZA
           (b(1) = '1' and e = '0') then                                 -- SZE
          pc <= pc + 1;
        end if;
        if b(0) = '1' then s <= '0'; end if;                             -- HLT
        sc <= (others => '0');
      elsif d(7) = '0' and t(3) = '1' then          -- T3: indirect address
        if i_bit = '1' then ar <= unsigned(mem(to_integer(ar))(11 downto 0)); end if;
      -- memory-reference instructions, executed in T4..T6
      elsif t(4) = '1' then
        if d(0) = '1' or d(1) = '1' or d(2) = '1' or d(6) = '1' then
          dr <= mem(to_integer(ar));                -- AND, ADD, LDA, ISZ: DR <- M[AR]
        elsif d(3) = '1' then                       -- STA: M[AR] <- AC
          mem(to_integer(ar)) <= ac; sc <= (others => '0');
        elsif d(4) = '1' then                       -- BUN: PC <- AR
          pc <= ar; sc <= (others => '0');
        elsif d(5) = '1' then                       -- BSA: M[AR] <- PC, AR <- AR + 1
          mem(to_integer(ar)) <= "0000" & std_logic_vector(pc); ar <= ar + 1;
        end if;
      elsif t(5) = '1' then
        if d(0) = '1' then ac <= ac and dr; sc <= (others => '0');           -- AND
        elsif d(1) = '1' then                                                  -- ADD
          sum := ('0' & unsigned(ac)) + ('0' & unsigned(dr));
          ac <= std_logic_vector(sum(15 downto 0)); e <= sum(16); sc <= (others => '0');
        elsif d(2) = '1' then ac <= dr; sc <= (others => '0');               -- LDA
        elsif d(5) = '1' then pc <= ar; sc <= (others => '0');               -- BSA: PC <- AR
        elsif d(6) = '1' then dr <= std_logic_vector(unsigned(dr) + 1);      -- ISZ: DR <- DR+1
        end if;
      elsif t(6) = '1' and d(6) = '1' then          -- ISZ: M[AR] <- DR, skip if DR = 0
        mem(to_integer(ar)) <= dr;
        if unsigned(dr) = 0 then pc <= pc + 1; end if;
        sc <= (others => '0');
      end if;
    end if;
  end process;

  halted <= not s;
  ac_out <= ac;
  dbg_data <= mem(to_integer(unsigned(dbg_addr)));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity ca_basic_computer_tb is
end entity;

architecture sim of ca_basic_computer_tb is
  signal clk, rst, halted : std_logic := '0';
  signal ac, dbg_data : std_logic_vector(15 downto 0);
  signal dbg_addr : std_logic_vector(11 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_basic_computer port map (clk, rst, halted, ac, dbg_addr, dbg_data);

  stim: process
    variable errors, cycles : natural := 0;
  begin
    print("Program: 000 CLA / 001 ADD I 010 / 002 ISZ 010 / 003 ISZ 011 / 004 BUN 001");
    print("         005 STA 012 / 006 BSA 030 / 007 STA 013 / 008 HLT");
    print("         NEG at 030: CMA, INC, BUN I 030;  array 020..022 = 5, 7, 12");
    rst <= '1'; wait for 12 ns; rst <= '0';
    while halted = '0' and cycles < 500 loop
      wait until rising_edge(clk); cycles := cycles + 1;
    end loop;
    wait for 1 ns;
    dbg_addr <= x"012"; wait for 1 ns;
    print("halted after " & integer'image(cycles) & " clock cycles");
    print("SUM  M[012] = " & to_hstring(dbg_data));
    if dbg_data /= x"0018" then errors := errors + 1; report "SUM wrong" severity error; end if;
    dbg_addr <= x"013"; wait for 1 ns;
    print("NSUM M[013] = " & to_hstring(dbg_data) & "  (-24 in 2's complement)");
    if dbg_data /= x"FFE8" then errors := errors + 1; report "NSUM wrong" severity error; end if;
    dbg_addr <= x"030"; wait for 1 ns;
    print("return address saved by BSA at M[030] = " & to_hstring(dbg_data));
    if dbg_data /= x"0007" then errors := errors + 1; end if;
    dbg_addr <= x"011"; wait for 1 ns;
    print("loop counter M[011] = " & to_hstring(dbg_data) & ", AC = " & to_hstring(ac));
    if dbg_data /= x"0000" or ac /= x"FFE8" then errors := errors + 1; end if;
    if errors = 0 then print("PASS: basic computer executed the program correctly");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
