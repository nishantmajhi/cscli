-- Course: CSC384 Computer Hardware Design
-- Unit 4: The Processor - Building a Datapath (ALU and ALU control)
-- 32-bit MIPS ALU (Patterson & Hennessy Fig. 4.12): ALU control lines
-- 0000 AND, 0001 OR, 0010 add, 0110 subtract, 0111 set-on-less-than,
-- 1100 NOR, with a Zero output for beq. The ALU control unit derives these
-- lines from the 2-bit ALUOp of the main control and the funct field.
-- Run: ghdl -a --std=08 chd_mips_alu.vhd && ghdl -e --std=08 chd_mips_alu_tb && ghdl -r --std=08 chd_mips_alu_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_alu_control is
  port (alu_op : in std_logic_vector(1 downto 0);   -- 00 lw/sw, 01 beq, 10 R-type
        funct  : in std_logic_vector(5 downto 0);
        ctrl   : out std_logic_vector(3 downto 0));
end entity;
architecture rtl of chd_alu_control is
begin
  process (alu_op, funct)
  begin
    case alu_op is
      when "00" => ctrl <= "0010";                        -- add (address calculation)
      when "01" => ctrl <= "0110";                        -- subtract (beq compare)
      when others =>
        case funct is
          when "100000" => ctrl <= "0010";                -- add
          when "100010" => ctrl <= "0110";                -- sub
          when "100100" => ctrl <= "0000";                -- and
          when "100101" => ctrl <= "0001";                -- or
          when "101010" => ctrl <= "0111";                -- slt
          when "100111" => ctrl <= "1100";                -- nor
          when others   => ctrl <= "1111";                -- undefined
        end case;
    end case;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_mips_alu is
  port (a, b   : in  std_logic_vector(31 downto 0);
        ctrl   : in  std_logic_vector(3 downto 0);
        result : out std_logic_vector(31 downto 0);
        zero   : out std_logic;
        overflow : out std_logic);                       -- signed overflow on add/sub
end entity;
architecture rtl of chd_mips_alu is
  signal r : std_logic_vector(31 downto 0);
begin
  process (a, b, ctrl)
    variable sum : signed(31 downto 0);
  begin
    overflow <= '0';
    case ctrl is
      when "0000" => r <= a and b;
      when "0001" => r <= a or b;
      when "0010" =>
        sum := signed(a) + signed(b); r <= std_logic_vector(sum);
        overflow <= (a(31) xnor b(31)) and (a(31) xor sum(31));
      when "0110" =>
        sum := signed(a) - signed(b); r <= std_logic_vector(sum);
        overflow <= (a(31) xor b(31)) and (a(31) xor sum(31));
      when "0111" =>
        if signed(a) < signed(b) then r <= x"00000001"; else r <= x"00000000"; end if;
      when "1100" => r <= a nor b;
      when others => r <= (others => '0');
    end case;
  end process;
  result <= r;
  zero <= '1' when r = x"00000000" else '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_mips_alu_tb is
end entity;

architecture sim of chd_mips_alu_tb is
  signal alu_op : std_logic_vector(1 downto 0) := "10";
  signal funct  : std_logic_vector(5 downto 0) := "100000";
  signal ctrl   : std_logic_vector(3 downto 0);
  signal a, b, result : std_logic_vector(31 downto 0) := (others => '0');
  signal zero, ovf : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  ac:  entity work.chd_alu_control port map (alu_op, funct, ctrl);
  alu: entity work.chd_mips_alu port map (a, b, ctrl, result, zero, ovf);

  stim: process
    variable errors : natural := 0;
    procedure t(op : std_logic_vector(1 downto 0); fn : std_logic_vector(5 downto 0);
                x, y : integer; name : string; expect : std_logic_vector(31 downto 0); ez : std_logic) is
    begin
      alu_op <= op; funct <= fn;
      a <= std_logic_vector(to_signed(x, 32)); b <= std_logic_vector(to_signed(y, 32));
      wait for 1 ns;
      print(name & " a=" & integer'image(x) & " b=" & integer'image(y) & "  ctrl=" & to_string(ctrl) &
            " result=" & to_hstring(result) & " zero=" & to_string(zero) & " ovf=" & to_string(ovf));
      if result /= expect or zero /= ez then errors := errors + 1; report name & " wrong" severity error; end if;
    end procedure;
  begin
    t("10", "100000", 100, -30, "add ", x"00000046", '0');
    t("10", "100010", 100, 100, "sub ", x"00000000", '1');
    t("10", "100100", 16#0F0F#, 16#00FF#, "and ", x"0000000F", '0');
    t("10", "100101", 16#0F00#, 16#00F0#, "or  ", x"00000FF0", '0');
    t("10", "101010", -5, 3, "slt ", x"00000001", '0');
    t("10", "101010", 5, -3, "slt ", x"00000000", '1');
    t("10", "100111", 0, 0, "nor ", x"FFFFFFFF", '0');
    t("00", "000000", 4000, 8, "lw/sw address (ALUOp=00)", std_logic_vector(to_unsigned(4008, 32)), '0');
    t("01", "000000", 7, 7, "beq compare (ALUOp=01)", x"00000000", '1');
    t("10", "100000", 2147483647, 1, "add overflow", x"80000000", '0');
    if ovf /= '1' then errors := errors + 1; end if;
    if errors = 0 then print("PASS: MIPS ALU and ALU control verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
