-- Course: CSC417 Digital System Design
-- Unit 7: FPGA board design - multiplexed four-digit seven-segment display
-- A 16-bit value is shown as four hex digits on a common-anode display that
-- shares one set of segment lines: a refresh counter selects one digit at a
-- time (active-low anode enable), the chosen nibble goes through a hex to
-- seven-segment decoder (active-low segments). Fast enough scanning makes
-- all digits appear lit at once.
-- Run: ghdl -a --std=08 dsd_seven_segment_mux_display.vhd
--      && ghdl -e --std=08 dsd_seven_segment_mux_display_tb && ghdl -r --std=08 dsd_seven_segment_mux_display_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_seven_segment_mux_display is
  generic (REFRESH_CLKS : positive := 4);           -- clocks each digit stays on
  port (clk, rst : in std_logic;
        value    : in std_logic_vector(15 downto 0);
        an       : out std_logic_vector(3 downto 0);   -- digit enables, active low
        seg_n    : out std_logic_vector(6 downto 0));  -- segments a..g, active low
end entity;

architecture rtl of dsd_seven_segment_mux_display is
  signal cnt : natural range 0 to REFRESH_CLKS - 1 := 0;
  signal digit : natural range 0 to 3 := 0;
  signal nibble : std_logic_vector(3 downto 0);
  signal seg : std_logic_vector(6 downto 0);          -- active high a..g
begin
  -- refresh counter and digit select
  process (clk, rst)
  begin
    if rst = '1' then cnt <= 0; digit <= 0;
    elsif rising_edge(clk) then
      if cnt = REFRESH_CLKS - 1 then
        cnt <= 0; digit <= (digit + 1) mod 4;
      else cnt <= cnt + 1; end if;
    end if;
  end process;

  -- digit multiplexer
  with digit select
    nibble <= value(3 downto 0) when 0, value(7 downto 4) when 1,
              value(11 downto 8) when 2, value(15 downto 12) when others;
  with digit select
    an <= "1110" when 0, "1101" when 1, "1011" when 2, "0111" when others;

  -- hex to seven-segment decoder
  with nibble select
    seg <= "1111110" when x"0", "0110000" when x"1", "1101101" when x"2", "1111001" when x"3",
           "0110011" when x"4", "1011011" when x"5", "1011111" when x"6", "1110000" when x"7",
           "1111111" when x"8", "1111011" when x"9", "1110111" when x"A", "0011111" when x"B",
           "1001110" when x"C", "0111101" when x"D", "1001111" when x"E", "1000111" when others;
  seg_n <= not seg;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_seven_segment_mux_display_tb is
end entity;

architecture sim of dsd_seven_segment_mux_display_tb is
  signal clk, rst : std_logic := '0';
  signal value : std_logic_vector(15 downto 0) := x"0000";
  signal an : std_logic_vector(3 downto 0);
  signal seg_n : std_logic_vector(6 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  -- inverse of the decoder, to read back which character is displayed
  function decode(s : std_logic_vector(6 downto 0)) return character is
    constant HEX : string(1 to 16) := "0123456789ABCDEF";
    type pat_t is array (1 to 16) of std_logic_vector(6 downto 0);
    constant PAT : pat_t := ("1111110", "0110000", "1101101", "1111001", "0110011", "1011011",
                             "1011111", "1110000", "1111111", "1111011", "1110111", "0011111",
                             "1001110", "0111101", "1001111", "1000111");
  begin
    for k in PAT'range loop
      if PAT(k) = s then return HEX(k); end if;
    end loop;
    return '?';
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_seven_segment_mux_display generic map (4) port map (clk, rst, value, an, seg_n);

  stim: process
    type vals_t is array (natural range <>) of std_logic_vector(15 downto 0);
    constant VALS : vals_t := (x"1234", x"BEEF", x"C0DE");
    variable shown : string(1 to 4);
    variable errors, pos : natural := 0;
    variable seen : std_logic_vector(3 downto 0);
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    for k in VALS'range loop
      value <= VALS(k); seen := "0000"; shown := "????";
      -- watch one full refresh cycle (4 digits x 4 clocks, sampled every clock)
      for c in 1 to 20 loop
        wait until falling_edge(clk);
        case an is
          when "1110" => pos := 4; when "1101" => pos := 3;
          when "1011" => pos := 2; when "0111" => pos := 1;
          when others => errors := errors + 1; report "more than one digit enabled" severity error;
        end case;
        shown(pos) := decode(not seg_n); seen(4 - pos) := '1';
      end loop;
      print("value " & to_hstring(VALS(k)) & " -> display reads " & shown);
      if shown /= to_hstring(VALS(k)) or seen /= "1111" then
        errors := errors + 1; report "display wrong" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: multiplexed seven-segment display verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
