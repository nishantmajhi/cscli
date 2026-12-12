-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Exclusive-OR Circuits (parity generation/checking)
-- Even-parity generator for a 3-bit message (P = x xor y xor z) and a 4-bit
-- even-parity checker (error C = x xor y xor z xor P). The testbench sends
-- every message, then flips each bit in turn to show single-error detection.
-- Run: ghdl -a --std=08 dl_parity_generator_checker.vhd
--      && ghdl -e --std=08 dl_parity_generator_checker_tb && ghdl -r --std=08 dl_parity_generator_checker_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_parity_generator_checker is
  port (msg      : in  std_logic_vector(2 downto 0);   -- message to transmit
        parity   : out std_logic;                      -- generated even parity bit
        received : in  std_logic_vector(3 downto 0);   -- msg & parity at receiver
        err      : out std_logic);                     -- 1 = parity error detected
end entity;

architecture dataflow of dl_parity_generator_checker is
begin
  parity <= msg(2) xor msg(1) xor msg(0);
  err    <= received(3) xor received(2) xor received(1) xor received(0);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_parity_generator_checker_tb is
end entity;

architecture sim of dl_parity_generator_checker_tb is
  signal message : std_logic_vector(2 downto 0) := "000";
  signal p, err : std_logic;
  signal rx : std_logic_vector(3 downto 0) := "0000";
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_parity_generator_checker port map (message, p, rx, err);

  stim: process
    variable errors : natural := 0;
    variable word : std_logic_vector(3 downto 0);
  begin
    print("Msg | P | sent | C (no error) | C with bit0 flipped");
    for i in 0 to 7 loop
      message <= std_logic_vector(to_unsigned(i, 3));
      wait for 2 ns;
      word := message & p;
      rx <= word; wait for 2 ns;
      if err /= '0' then errors := errors + 1; report "false error" severity error; end if;
      write(output, to_string(message) & " | " & to_string(p) & " | " & to_string(word) &
            " |      " & to_string(err));
      for b in 0 to 3 loop                 -- single-bit error in each position
        rx <= word; rx(b) <= not word(b); wait for 2 ns;
        if err /= '1' then errors := errors + 1; report "missed error" severity error; end if;
        if b = 0 then print("       |         " & to_string(err)); end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: parity generator/checker detects all single-bit errors");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
