-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Subtractors
-- Full subtractor computing A - B - Bin:
--   D = A xor B xor Bin,  Bout = (not A)B + (not A)Bin + B.Bin
-- Testbench checks A - B - Bin = D - 2*Bout for all 8 inputs.
-- Run: ghdl -a --std=08 dl_full_subtractor.vhd && ghdl -e --std=08 dl_full_subtractor_tb
--      && ghdl -r --std=08 dl_full_subtractor_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_full_subtractor is
  port (a, b, bin : in std_logic; diff, bout : out std_logic);
end entity;

architecture dataflow of dl_full_subtractor is
begin
  diff <= a xor b xor bin;
  bout <= ((not a) and b) or ((not a) and bin) or (b and bin);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_full_subtractor_tb is
end entity;

architecture sim of dl_full_subtractor_tb is
  signal a, b, bin, diff, bout : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function b2i(x : std_logic) return integer is
  begin
    if x = '1' then return 1; else return 0; end if;
  end function;
begin
  uut: entity work.dl_full_subtractor port map (a, b, bin, diff, bout);

  stim: process
    variable v : unsigned(2 downto 0);
    variable errors : natural := 0;
  begin
    print("A B Bin | D Bout");
    for i in 0 to 7 loop
      v := to_unsigned(i, 3);
      a <= v(2); b <= v(1); bin <= v(0);
      wait for 10 ns;
      print(to_string(a) & " " & to_string(b) & "  " & to_string(bin) & "  | " &
            to_string(diff) & "  " & to_string(bout));
      if b2i(a) - b2i(b) - b2i(bin) /= b2i(diff) - 2 * b2i(bout) then
        errors := errors + 1;
        report "full subtractor wrong" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: full subtractor verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
