-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Encoders
-- Octal-to-binary (8:3) encoder with OR-gate equations: A2 = D4+D5+D6+D7,
-- A1 = D2+D3+D6+D7, A0 = D1+D3+D5+D7. Assumes exactly one input is high.
-- Run: ghdl -a --std=08 dl_encoder_8to3.vhd && ghdl -e --std=08 dl_encoder_8to3_tb
--      && ghdl -r --std=08 dl_encoder_8to3_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_encoder_8to3 is
  port (d : in std_logic_vector(7 downto 0); a : out std_logic_vector(2 downto 0));
end entity;

architecture dataflow of dl_encoder_8to3 is
begin
  a(2) <= d(4) or d(5) or d(6) or d(7);
  a(1) <= d(2) or d(3) or d(6) or d(7);
  a(0) <= d(1) or d(3) or d(5) or d(7);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_encoder_8to3_tb is
end entity;

architecture sim of dl_encoder_8to3_tb is
  signal d : std_logic_vector(7 downto 0) := (others => '0');
  signal a : std_logic_vector(2 downto 0);
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_encoder_8to3 port map (d, a);

  stim: process
    variable errors : natural := 0;
  begin
    print("D7..D0   | A2 A1 A0");
    for k in 0 to 7 loop
      d <= (others => '0');
      d(k) <= '1';                 -- one-hot input
      wait for 5 ns;
      print(to_string(d) & " | " & to_string(a));
      if to_integer(unsigned(a)) /= k then
        errors := errors + 1; report "encoder error" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: 8:3 encoder verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
