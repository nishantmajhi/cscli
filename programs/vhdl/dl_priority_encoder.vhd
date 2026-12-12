-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Priority Encoder
-- 4-input priority encoder (D3 highest priority) using a conditional
-- (when/else) assignment; V = 1 means at least one input is active. An 8-input
-- version uses a for loop. The testbench checks against a reference search.
-- Run: ghdl -a --std=08 dl_priority_encoder.vhd && ghdl -e --std=08 dl_priority_encoder_tb
--      && ghdl -r --std=08 dl_priority_encoder_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_priority_encoder is
  port (d : in std_logic_vector(3 downto 0);
        y : out std_logic_vector(1 downto 0);
        v : out std_logic);                 -- valid: some input is 1
end entity;

architecture dataflow of dl_priority_encoder is
begin
  -- when/else is naturally a priority structure: the first true condition wins
  y <= "11" when d(3) = '1' else
       "10" when d(2) = '1' else
       "01" when d(1) = '1' else
       "00";
  v <= d(3) or d(2) or d(1) or d(0);
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dl_priority_encoder8 is
  port (d : in std_logic_vector(7 downto 0);
        y : out std_logic_vector(2 downto 0);
        v : out std_logic);
end entity;

architecture behavioral of dl_priority_encoder8 is
begin
  process (d)
  begin
    y <= "000"; v <= '0';
    for i in 0 to 7 loop          -- later (higher) indices overwrite lower ones
      if d(i) = '1' then
        y <= std_logic_vector(to_unsigned(i, 3)); v <= '1';
      end if;
    end loop;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_priority_encoder_tb is
end entity;

architecture sim of dl_priority_encoder_tb is
  signal d4 : std_logic_vector(3 downto 0) := (others => '0');
  signal d8 : std_logic_vector(7 downto 0) := (others => '0');
  signal y4 : std_logic_vector(1 downto 0);
  signal y8 : std_logic_vector(2 downto 0);
  signal v4, v8 : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function highest(x : std_logic_vector) return integer is
  begin
    for i in x'high downto x'low loop
      if x(i) = '1' then return i; end if;
    end loop;
    return -1;
  end function;
begin
  u4: entity work.dl_priority_encoder port map (d4, y4, v4);
  u8: entity work.dl_priority_encoder8 port map (d8, y8, v8);

  stim: process
    variable errors : natural := 0;
    variable h : integer;
  begin
    print("D3..D0 | Y1 Y0 V");
    for i in 0 to 15 loop
      d4 <= std_logic_vector(to_unsigned(i, 4));
      wait for 2 ns;
      print(to_string(d4) & "   | " & to_string(y4) & "   " & to_string(v4));
      h := highest(d4);
      if (h = -1 and v4 /= '0') or (h >= 0 and (v4 /= '1' or to_integer(unsigned(y4)) /= h)) then
        errors := errors + 1; report "4-input priority encoder error" severity error;
      end if;
    end loop;
    for i in 0 to 255 loop
      d8 <= std_logic_vector(to_unsigned(i, 8));
      wait for 1 ns;
      h := highest(d8);
      if (h = -1 and v8 /= '0') or (h >= 0 and (v8 /= '1' or to_integer(unsigned(y8)) /= h)) then
        errors := errors + 1; report "8-input priority encoder error" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: 4- and 8-input priority encoders verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
