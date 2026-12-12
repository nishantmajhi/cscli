-- Course: CSC116 Digital Logic
-- Unit 4: Combinational Logic - Subtractors
-- Half subtractor computing A - B: Difference = A xor B, Borrow = (not A) and B.
-- Testbench checks A - B = D - 2*Bout for all inputs.
-- Run: ghdl -a --std=08 dl_half_subtractor.vhd && ghdl -e --std=08 dl_half_subtractor_tb
--      && ghdl -r --std=08 dl_half_subtractor_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_half_subtractor is
  port (a, b : in std_logic; diff, borrow : out std_logic);
end entity;

architecture dataflow of dl_half_subtractor is
begin
  diff   <= a xor b;
  borrow <= (not a) and b;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_half_subtractor_tb is
end entity;

architecture sim of dl_half_subtractor_tb is
  signal a, b, diff, borrow : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function bit2int(x : std_logic) return integer is
  begin
    if x = '1' then return 1; else return 0; end if;
  end function;
begin
  uut: entity work.dl_half_subtractor port map (a, b, diff, borrow);

  stim: process
    constant v : std_logic_vector(0 to 1) := "01";
    variable errors : natural := 0;
  begin
    print("A B | D Bout");
    for i in 0 to 1 loop
      for j in 0 to 1 loop
        a <= v(i); b <= v(j);
        wait for 10 ns;
        print(to_string(a) & " " & to_string(b) & " | " & to_string(diff) & "  " & to_string(borrow));
        if bit2int(a) - bit2int(b) /= bit2int(diff) - 2 * bit2int(borrow) then
          errors := errors + 1;
          report "half subtractor wrong" severity error;
        end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: half subtractor verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
