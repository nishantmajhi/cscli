-- Course: CSC116 Digital Logic
-- Unit 7: Registers and Counters - Universal Shift Register (74194 style)
-- 4-bit register whose mode inputs S1 S0 select: 00 hold, 01 shift right
-- (serial input SIR enters at the MSB), 10 shift left (SIL enters at the LSB),
-- 11 parallel load. Each stage is a 4:1 mux feeding a D flip-flop.
-- Run: ghdl -a --std=08 dl_universal_shift_register.vhd
--      && ghdl -e --std=08 dl_universal_shift_register_tb && ghdl -r --std=08 dl_universal_shift_register_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_universal_shift_register is
  port (clk, clear : in std_logic;
        s        : in std_logic_vector(1 downto 0);
        sir, sil : in std_logic;                       -- serial inputs
        d        : in std_logic_vector(3 downto 0);
        q        : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of dl_universal_shift_register is
  signal r : std_logic_vector(3 downto 0) := "0000";
begin
  process (clk, clear)
  begin
    if clear = '1' then
      r <= "0000";
    elsif rising_edge(clk) then
      case s is
        when "00"   => null;                          -- no change
        when "01"   => r <= sir & r(3 downto 1);      -- shift right
        when "10"   => r <= r(2 downto 0) & sil;      -- shift left
        when others => r <= d;                        -- parallel load
      end case;
    end if;
  end process;
  q <= r;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_universal_shift_register_tb is
end entity;

architecture sim of dl_universal_shift_register_tb is
  signal clk, clear, sir, sil : std_logic := '0';
  signal s : std_logic_vector(1 downto 0) := "00";
  signal d, q : std_logic_vector(3 downto 0) := "0000";
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_universal_shift_register port map (clk, clear, s, sir, sil, d, q);

  stim: process
    variable errors : natural := 0;
    procedure op(mode : std_logic_vector(1 downto 0); r_in, l_in : std_logic;
                 dv, exp : std_logic_vector(3 downto 0); name : string) is
    begin
      wait until falling_edge(clk);
      s <= mode; sir <= r_in; sil <= l_in; d <= dv;
      wait until rising_edge(clk); wait for 1 ns;
      print(name & " (S1S0=" & to_string(mode) & ") -> Q = " & to_string(q));
      if q /= exp then errors := errors + 1; report "universal shift register error" severity error; end if;
    end procedure;
  begin
    clear <= '1'; wait for 3 ns; clear <= '0';
    op("11", '0', '0', "1001", "1001", "parallel load 1001  ");
    op("00", '1', '1', "0000", "1001", "hold                ");
    op("01", '1', '0', "0000", "1100", "shift right, SIR=1  ");
    op("01", '0', '0', "0000", "0110", "shift right, SIR=0  ");
    op("10", '0', '1', "0000", "1101", "shift left, SIL=1   ");
    op("10", '0', '0', "0000", "1010", "shift left, SIL=0   ");
    if errors = 0 then print("PASS: universal shift register verified in all four modes");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
