-- Course: CSC384 Computer Hardware Design
-- Unit 2: Operands of the Computer Hardware; Unit 4: Building a Datapath
-- MIPS register file: 32 registers of 32 bits, two read ports (rs, rt) and
-- one write port (rd) written on the rising clock edge when RegWrite = 1.
-- Register $zero is hard-wired to 0. Reads during a write return the new
-- value (write-first bypass), as the pipelined datapath assumes (write in
-- the first half of the cycle, read in the second).
-- Run: ghdl -a --std=08 chd_register_file.vhd && ghdl -e --std=08 chd_register_file_tb
--      && ghdl -r --std=08 chd_register_file_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_register_file is
  port (clk       : in std_logic;
        reg_write : in std_logic;
        rs, rt, rd: in std_logic_vector(4 downto 0);
        wdata     : in std_logic_vector(31 downto 0);
        rdata1, rdata2 : out std_logic_vector(31 downto 0));
end entity;

architecture rtl of chd_register_file is
  type regs_t is array (0 to 31) of std_logic_vector(31 downto 0);
  signal regs : regs_t := (others => (others => '0'));
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if reg_write = '1' and rd /= "00000" then        -- $zero cannot be written
        regs(to_integer(unsigned(rd))) <= wdata;
      end if;
    end if;
  end process;

  -- read ports with internal bypass of a write in the same cycle
  rdata1 <= x"00000000" when rs = "00000" else
            wdata when reg_write = '1' and rs = rd else
            regs(to_integer(unsigned(rs)));
  rdata2 <= x"00000000" when rt = "00000" else
            wdata when reg_write = '1' and rt = rd else
            regs(to_integer(unsigned(rt)));
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_register_file_tb is
end entity;

architecture sim of chd_register_file_tb is
  signal clk, we : std_logic := '0';
  signal rs, rt, rd : std_logic_vector(4 downto 0) := (others => '0');
  signal wdata, r1, r2 : std_logic_vector(31 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function r(n : natural) return std_logic_vector is
  begin
    return std_logic_vector(to_unsigned(n, 5));
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_register_file port map (clk, we, rs, rt, rd, wdata, r1, r2);

  stim: process
    variable errors : natural := 0;
  begin
    -- write $i = i * 0x01010101 for all registers (including an attempt on $0)
    for i in 0 to 31 loop
      wait until falling_edge(clk);
      we <= '1'; rd <= r(i); wdata <= std_logic_vector(to_unsigned(i * 16#01010101# mod 2**30, 32));
    end loop;
    wait until falling_edge(clk); we <= '0';
    for i in 0 to 31 loop
      rs <= r(i); rt <= r(31 - i); wait for 1 ns;
      if (i = 0 and r1 /= x"00000000") or
         (i > 0 and to_integer(unsigned(r1)) /= i * 16#01010101# mod 2**30) then
        errors := errors + 1; report "read port 1 wrong" severity error;
      end if;
    end loop;
    rs <= r(0); rt <= r(8); wait for 1 ns;
    print("$zero = " & to_hstring(r1) & " (write ignored), $t0 ($8) = " & to_hstring(r2));
    -- write-then-read in the same cycle returns the new value
    wait until falling_edge(clk);
    we <= '1'; rd <= r(9); wdata <= x"CAFEBABE"; rs <= r(9); wait for 1 ns;
    print("reading $t1 while it is being written: " & to_hstring(r1));
    if r1 /= x"CAFEBABE" then errors := errors + 1; end if;
    wait until falling_edge(clk); we <= '0'; wait for 1 ns;
    print("after the clock edge: $t1 = " & to_hstring(r1));
    if r1 /= x"CAFEBABE" then errors := errors + 1; end if;
    if errors = 0 then print("PASS: register file verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
