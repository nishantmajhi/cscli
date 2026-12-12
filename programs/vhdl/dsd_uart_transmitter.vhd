-- Course: CSC417 Digital System Design
-- Unit 6: FSM design - UART transmitter (8 data bits, no parity, 1 stop bit)
-- On START the byte is sent as: start bit (0), 8 data bits LSB first, stop
-- bit (1); the line idles high. A baud counter holds each bit for
-- CLKS_PER_BIT clocks (e.g. 50 MHz / 115200 = 434; small here for simulation).
-- The testbench decodes the serial line like a receiving terminal would.
-- Run: ghdl -a --std=08 dsd_uart_transmitter.vhd && ghdl -e --std=08 dsd_uart_transmitter_tb
--      && ghdl -r --std=08 dsd_uart_transmitter_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_uart_transmitter is
  generic (CLKS_PER_BIT : positive := 8);
  port (clk, rst : in std_logic;
        start    : in std_logic;                      -- pulse: send data
        data     : in std_logic_vector(7 downto 0);
        tx       : out std_logic;                     -- serial line
        busy     : out std_logic);
end entity;

architecture fsm of dsd_uart_transmitter is
  type state_t is (IDLE, START_BIT, DATA_BITS, STOP_BIT);
  signal state : state_t := IDLE;
  signal baud  : natural range 0 to CLKS_PER_BIT - 1 := 0;
  signal bit_i : natural range 0 to 7 := 0;
  signal shreg : std_logic_vector(7 downto 0) := (others => '0');
begin
  process (clk, rst)
  begin
    if rst = '1' then
      state <= IDLE; tx <= '1'; baud <= 0;
    elsif rising_edge(clk) then
      case state is
        when IDLE =>
          tx <= '1';
          if start = '1' then
            shreg <= data; state <= START_BIT; baud <= 0;
            tx <= '0';                                -- start bit begins now
          end if;
        when START_BIT =>
          if baud = CLKS_PER_BIT - 1 then
            baud <= 0; bit_i <= 0; state <= DATA_BITS;
            tx <= shreg(0);
          else baud <= baud + 1; end if;
        when DATA_BITS =>
          if baud = CLKS_PER_BIT - 1 then
            baud <= 0;
            if bit_i = 7 then
              state <= STOP_BIT; tx <= '1';
            else
              bit_i <= bit_i + 1; tx <= shreg(bit_i + 1);
            end if;
          else baud <= baud + 1; end if;
        when STOP_BIT =>
          if baud = CLKS_PER_BIT - 1 then
            baud <= 0; state <= IDLE;
          else baud <= baud + 1; end if;
      end case;
    end if;
  end process;
  busy <= '0' when state = IDLE else '1';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_uart_transmitter_tb is
end entity;

architecture sim of dsd_uart_transmitter_tb is
  constant CPB : positive := 8;
  constant T_CLK : time := 10 ns;
  constant T_BIT : time := CPB * T_CLK;
  signal clk, rst, start, tx, busy : std_logic := '0';
  signal data : std_logic_vector(7 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after T_CLK / 2 when not done;
  uut: entity work.dsd_uart_transmitter generic map (CPB) port map (clk, rst, start, data, tx, busy);

  stim: process
    constant MSG : string := "Hi CSIT";
    variable errors : natural := 0;
    variable rx : std_logic_vector(7 downto 0);
    variable l : line;
  begin
    rst <= '1'; wait for 12 ns; rst <= '0';
    write(l, string'("received on the serial line: "));
    for k in MSG'range loop
      wait until falling_edge(clk);
      data <= std_logic_vector(to_unsigned(character'pos(MSG(k)), 8)); start <= '1';
      wait until falling_edge(clk); start <= '0';
      -- act as the receiver: find the start bit, sample in the middle of each bit
      if tx /= '0' then wait until tx = '0'; end if;
      wait for T_BIT / 2;
      if tx /= '0' then errors := errors + 1; report "bad start bit" severity error; end if;
      for b in 0 to 7 loop
        wait for T_BIT; rx(b) := tx;
      end loop;
      wait for T_BIT;
      if tx /= '1' then errors := errors + 1; report "bad stop bit" severity error; end if;
      write(l, character'val(to_integer(unsigned(rx))));
      if rx /= data then errors := errors + 1; report "wrong byte" severity error; end if;
      wait until busy = '0';
    end loop;
    writeline(output, l);
    print("bit time = " & to_string(T_BIT, ns) & " (" & integer'image(CPB) & " clocks per bit)");
    if errors = 0 then print("PASS: UART transmitter verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
