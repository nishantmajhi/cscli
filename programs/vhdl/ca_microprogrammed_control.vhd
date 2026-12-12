-- Course: CSC213 Computer Architecture
-- Unit 4: Microprogrammed Control - Control Memory, CAR, Sequencer, Mapping
-- Mano's microprogrammed computer (Chapter 7): 20-bit microinstructions with
-- fields F1 F2 F3 (microoperations), CD (condition U/I/S/Z), BR (JMP, CALL,
-- RET, MAP) and AD (address). The control memory holds the textbook
-- microprogram: FETCH, INDRCT subroutine and the routines for ADD, BRANCH,
-- STORE and EXCHANGE. The sequencer picks the next CAR each clock.
-- (MAP is a VHDL reserved word and READ/WRITE clash with library names,
-- so those symbols are spelled MAPOP, READM and WRITEM here.)
-- Run: ghdl -a --std=08 ca_microprogrammed_control.vhd && ghdl -e --std=08 ca_microprogrammed_control_tb
--      && ghdl -r --std=08 ca_microprogrammed_control_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package ca_microprogrammed_control_pkg is
  -- F1 field
  constant NOP   : std_logic_vector(2 downto 0) := "000";
  constant ADD   : std_logic_vector(2 downto 0) := "001";  -- AC <- AC + DR
  constant CLRAC : std_logic_vector(2 downto 0) := "010";
  constant INCAC : std_logic_vector(2 downto 0) := "011";
  constant DRTAC : std_logic_vector(2 downto 0) := "100";  -- AC <- DR
  constant DRTAR : std_logic_vector(2 downto 0) := "101";  -- AR <- DR(10-0)
  constant PCTAR : std_logic_vector(2 downto 0) := "110";  -- AR <- PC
  constant WRITEM : std_logic_vector(2 downto 0) := "111";  -- M[AR] <- DR
  -- F2 field
  constant SUBB   : std_logic_vector(2 downto 0) := "001";
  constant ORR   : std_logic_vector(2 downto 0) := "010";
  constant ANDD  : std_logic_vector(2 downto 0) := "011";
  constant READM  : std_logic_vector(2 downto 0) := "100";  -- DR <- M[AR]
  constant ACTDR : std_logic_vector(2 downto 0) := "101";  -- DR <- AC
  constant INCDR : std_logic_vector(2 downto 0) := "110";
  constant PCTDR : std_logic_vector(2 downto 0) := "111";
  -- F3 field
  constant XORR  : std_logic_vector(2 downto 0) := "001";
  constant COM   : std_logic_vector(2 downto 0) := "010";
  constant SHL   : std_logic_vector(2 downto 0) := "011";
  constant SHR   : std_logic_vector(2 downto 0) := "100";
  constant INCPC : std_logic_vector(2 downto 0) := "101";
  constant ARTPC : std_logic_vector(2 downto 0) := "110";  -- PC <- AR
  -- CD field
  constant U : std_logic_vector(1 downto 0) := "00";       -- always true
  constant I : std_logic_vector(1 downto 0) := "01";       -- indirect bit DR(15)
  constant S : std_logic_vector(1 downto 0) := "10";       -- sign AC(15)
  constant Z : std_logic_vector(1 downto 0) := "11";       -- AC = 0
  -- BR field
  constant JMP  : std_logic_vector(1 downto 0) := "00";
  constant CALL : std_logic_vector(1 downto 0) := "01";
  constant RET  : std_logic_vector(1 downto 0) := "10";
  constant MAPOP : std_logic_vector(1 downto 0) := "11";

  subtype micro_t is std_logic_vector(19 downto 0);
  function mi(f1, f2, f3 : std_logic_vector(2 downto 0); cd, br : std_logic_vector(1 downto 0);
              ad : natural) return micro_t;
end package;

package body ca_microprogrammed_control_pkg is
  function mi(f1, f2, f3 : std_logic_vector(2 downto 0); cd, br : std_logic_vector(1 downto 0);
              ad : natural) return micro_t is
  begin
    return f1 & f2 & f3 & cd & br & std_logic_vector(to_unsigned(ad, 7));
  end function;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ca_microprogrammed_control_pkg.all;

entity ca_microprogrammed_control is
  port (clk, rst : in std_logic;
        pc_out   : out std_logic_vector(10 downto 0);
        ac_out   : out std_logic_vector(15 downto 0);
        car_out  : out std_logic_vector(6 downto 0);
        dbg_addr : in  std_logic_vector(10 downto 0);
        dbg_data : out std_logic_vector(15 downto 0));
end entity;

architecture rtl of ca_microprogrammed_control is
  type cm_t is array (0 to 127) of micro_t;
  constant FETCH : natural := 64;
  constant INDRCT : natural := 67;
  -- the symbolic microprogram of Mano Table 7-2, assembled with mi()
  constant CM : cm_t := (
    -- ADD routine (opcode 0000 -> address 0)
    0  => mi(NOP,   NOP,   NOP,   I, CALL, INDRCT),
    1  => mi(NOP,   READM,  NOP,   U, JMP,  2),
    2  => mi(ADD,   NOP,   NOP,   U, JMP,  FETCH),
    -- BRANCH routine (opcode 0001 -> address 4): branch if AC < 0
    4  => mi(NOP,   NOP,   NOP,   S, JMP,  6),
    5  => mi(NOP,   NOP,   NOP,   U, JMP,  FETCH),
    6  => mi(NOP,   NOP,   NOP,   I, CALL, INDRCT),
    7  => mi(NOP,   NOP,   ARTPC, U, JMP,  FETCH),
    -- STORE routine (opcode 0010 -> address 8)
    8  => mi(NOP,   NOP,   NOP,   I, CALL, INDRCT),
    9  => mi(NOP,   ACTDR, NOP,   U, JMP,  10),
    10 => mi(WRITEM, NOP,   NOP,   U, JMP,  FETCH),
    -- EXCHANGE routine (opcode 0011 -> address 12)
    12 => mi(NOP,   NOP,   NOP,   I, CALL, INDRCT),
    13 => mi(NOP,   READM,  NOP,   U, JMP,  14),
    14 => mi(DRTAC, ACTDR, NOP,   U, JMP,  15),   -- AC <- DR and DR <- AC at once
    15 => mi(WRITEM, NOP,   NOP,   U, JMP,  FETCH),
    -- FETCH routine
    64 => mi(PCTAR, NOP,   NOP,   U, JMP,  65),
    65 => mi(NOP,   READM,  INCPC, U, JMP,  66),
    66 => mi(DRTAR, NOP,   NOP,   U, MAPOP, 0),
    -- INDRCT subroutine
    67 => mi(NOP,   READM,  NOP,   U, JMP,  68),
    68 => mi(DRTAR, NOP,   NOP,   U, RET,  0),
    others => (others => '0'));

  type mem_t is array (0 to 2047) of std_logic_vector(15 downto 0);
  -- instruction format: I(15) opcode(14-11) address(10-0)
  function init_mem return mem_t is
    variable m : mem_t := (others => x"0000");
  begin
    m(0) := x"0064";   -- ADD 100
    m(1) := x"8065";   -- ADD I 101   (M[101] = 102)
    m(2) := x"1067";   -- STORE 103
    m(3) := x"1868";   -- EXCHANGE 104
    m(4) := x"0807";   -- BRANCH 7    (not taken: AC >= 0)
    m(5) := x"186A";   -- EXCHANGE 106 (AC becomes negative)
    m(6) := x"0809";   -- BRANCH 9    (taken)
    m(7) := x"0064";   -- ADD 100     (skipped)
    m(8) := x"0064";   -- ADD 100     (skipped)
    m(9) := x"0809";   -- BRANCH 9    (loop here forever = "halt")
    m(100) := x"0007";
    m(101) := x"0066";  -- pointer to 102
    m(102) := x"0005";
    m(104) := x"0021";
    m(106) := x"8000";
    return m;
  end function;
  signal mem : mem_t := init_mem;

  signal car, sbr : unsigned(6 downto 0) := to_unsigned(FETCH, 7);
  signal ar, pc : unsigned(10 downto 0) := (others => '0');
  signal dr, ac : std_logic_vector(15 downto 0) := (others => '0');
begin
  process (clk, rst)
    variable w : micro_t;
    variable f1, f2, f3 : std_logic_vector(2 downto 0);
    variable cd, br : std_logic_vector(1 downto 0);
    variable ad : unsigned(6 downto 0);
    variable cond : std_logic;
  begin
    if rst = '1' then
      car <= to_unsigned(FETCH, 7); pc <= (others => '0'); ac <= (others => '0');
    elsif rising_edge(clk) then
      w := CM(to_integer(car));                     -- control data register
      f1 := w(19 downto 17); f2 := w(16 downto 14); f3 := w(13 downto 11);
      cd := w(10 downto 9);  br := w(8 downto 7);   ad := unsigned(w(6 downto 0));

      -- execute the microoperations of F1, F2, F3 in parallel
      case f1 is
        when ADD   => ac <= std_logic_vector(unsigned(ac) + unsigned(dr));
        when CLRAC => ac <= (others => '0');
        when INCAC => ac <= std_logic_vector(unsigned(ac) + 1);
        when DRTAC => ac <= dr;
        when DRTAR => ar <= unsigned(dr(10 downto 0));
        when PCTAR => ar <= pc;
        when WRITEM => mem(to_integer(ar)) <= dr;
        when others => null;
      end case;
      case f2 is
        when SUBB   => ac <= std_logic_vector(unsigned(ac) - unsigned(dr));
        when ORR   => ac <= ac or dr;
        when ANDD  => ac <= ac and dr;
        when READM  => dr <= mem(to_integer(ar));
        when ACTDR => dr <= ac;
        when INCDR => dr <= std_logic_vector(unsigned(dr) + 1);
        when PCTDR => dr(10 downto 0) <= std_logic_vector(pc);
        when others => null;
      end case;
      case f3 is
        when XORR  => ac <= ac xor dr;
        when COM   => ac <= not ac;
        when SHL   => ac <= ac(14 downto 0) & '0';
        when SHR   => ac <= '0' & ac(15 downto 1);
        when INCPC => pc <= pc + 1;
        when ARTPC => pc <= ar;
        when others => null;
      end case;

      -- condition select multiplexer
      case cd is
        when U => cond := '1';
        when I => cond := dr(15);
        when S => cond := ac(15);
        when others => if unsigned(ac) = 0 then cond := '1'; else cond := '0'; end if;
      end case;

      -- sequencer: next control address
      case br is
        when JMP =>
          if cond = '1' then car <= ad; else car <= car + 1; end if;
        when CALL =>
          if cond = '1' then sbr <= car + 1; car <= ad; else car <= car + 1; end if;
        when RET =>
          car <= sbr;
        when others =>                               -- MAP: CAR <- 0 opcode 00
          car <= unsigned(std_logic_vector'('0' & dr(14 downto 11) & "00"));
      end case;
    end if;
  end process;

  pc_out <= std_logic_vector(pc);
  ac_out <= ac;
  car_out <= std_logic_vector(car);
  dbg_data <= mem(to_integer(unsigned(dbg_addr)));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_microprogrammed_control_tb is
end entity;

architecture sim of ca_microprogrammed_control_tb is
  signal clk, rst : std_logic := '0';
  signal pc : std_logic_vector(10 downto 0);
  signal ac, dbg_data : std_logic_vector(15 downto 0);
  signal car : std_logic_vector(6 downto 0);
  signal dbg_addr : std_logic_vector(10 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_microprogrammed_control port map (clk, rst, pc, ac, car, dbg_addr, dbg_data);

  stim: process
    variable errors : natural := 0;
    procedure peek(a : natural; expect : std_logic_vector(15 downto 0); name : string) is
    begin
      dbg_addr <= std_logic_vector(to_unsigned(a, 11)); wait for 1 ns;
      print(name & " = " & to_hstring(dbg_data));
      if dbg_data /= expect then errors := errors + 1; report name & " wrong" severity error; end if;
    end procedure;
  begin
    rst <= '1'; wait for 12 ns; rst <= '0';
    -- trace the control address register at each instruction fetch
    for n in 1 to 80 loop
      wait until rising_edge(clk); wait for 1 ns;
      if to_integer(unsigned(car)) = 64 then
        print("FETCH: PC=" & integer'image(to_integer(unsigned(pc))) & "  AC=" & to_hstring(ac));
      end if;
    end loop;
    print("final AC = " & to_hstring(ac) & ", PC = " & integer'image(to_integer(unsigned(pc))));
    if ac /= x"8000" then errors := errors + 1; report "AC wrong" severity error; end if;
    if to_integer(unsigned(pc)) /= 9 and to_integer(unsigned(pc)) /= 10 then
      errors := errors + 1; report "program did not reach the loop at 9" severity error;
    end if;
    peek(103, x"000C", "M[103] (STORE of 7+5)");
    peek(104, x"000C", "M[104] (after EXCHANGE)");
    peek(106, x"0021", "M[106] (after EXCHANGE)");
    if errors = 0 then print("PASS: microprogrammed control unit executed the program");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
