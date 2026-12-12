-- Course: CSC417 Digital System Design
-- Unit 6: FSM design - UART receiver (8N1) with synchronizer and mid-bit sampling
-- The asynchronous RX line is synchronized with two flip-flops. A falling
-- edge starts reception; the start bit is re-checked at its middle, then each
-- data bit is sampled in the middle of its bit time. VALID pulses for one
-- clock with the byte; FRAME_ERR is set if the stop bit is not 1.
-- Run: ghdl -a --std=08 dsd_uart_receiver.vhd && ghdl -e --std=08 dsd_uart_receiver_tb
--      && ghdl -r --std=08 dsd_uart_receiver_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_uart_receiver is
  generic (CLKS_PER_BIT : positive := 8);
  port (clk, rst  : in std_logic;
        rx        : in std_logic;
        data      : out std_logic_vector(7 downto 0);
        valid     : out std_logic;
        frame_err : out std_logic);
end entity;

architecture fsm of dsd_uart_receiver is
  type state_t is (IDLE, START_BIT, DATA_BITS, STOP_BIT);
  signal state : state_t := IDLE;
  signal r1, r2 : std_logic := '1';                   -- synchronizer
  signal cnt : natural range 0 to CLKS_PER_BIT - 1 := 0;
  signal bit_i : natural range 0 to 7 := 0;
  signal shreg : std_logic_vector(7 downto 0) := (others => '0');
begin
  process (clk, rst)
  begin
    if rst = '1' then
      state <= IDLE; r1 <= '1'; r2 <= '1'; valid <= '0'; frame_err <= '0';
    elsif rising_edge(clk) then
      r1 <= rx; r2 <= r1;
      valid <= '0';
      case state is
        when IDLE =>
          cnt <= 0;
          if r2 = '0' then state <= START_BIT; end if;        -- falling edge seen
        when START_BIT =>
          if cnt = CLKS_PER_BIT / 2 - 1 then                   -- middle of the start bit
            cnt <= 0;
            if r2 = '0' then state <= DATA_BITS; bit_i <= 0;
            else state <= IDLE; end if;                        -- glitch: false start
          else cnt <= cnt + 1; end if;
        when DATA_BITS =>
          if cnt = CLKS_PER_BIT - 1 then                       -- middle of a data bit
            cnt <= 0;
            shreg <= r2 & shreg(7 downto 1);                   -- LSB arrives first
            if bit_i = 7 then state <= STOP_BIT; else bit_i <= bit_i + 1; end if;
          else cnt <= cnt + 1; end if;
        when STOP_BIT =>
          if cnt = CLKS_PER_BIT - 1 then
            cnt <= 0; state <= IDLE;
            data <= shreg; valid <= '1';
            frame_err <= not r2;
          else cnt <= cnt + 1; end if;
      end case;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_uart_receiver_tb is
end entity;

architecture sim of dsd_uart_receiver_tb is
  constant CPB : positive := 8;
  constant T_BIT : time := CPB * 10 ns;
  signal clk, rst, valid, ferr : std_logic := '0';
  signal rx : std_logic := '1';
  signal data : std_logic_vector(7 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_uart_receiver generic map (CPB) port map (clk, rst, rx, data, valid, ferr);

  stim: process
    constant MSG : string := "UART ok";
    variable errors : natural := 0;
    variable l : line;
    -- behavioural serial transmitter; the bit time may be slightly off (baud mismatch)
    procedure send(b : std_logic_vector(7 downto 0); stop : std_logic; tb : time) is
    begin
      rx <= '0'; wait for tb;
      for i in 0 to 7 loop rx <= b(i); wait for tb; end loop;
      rx <= stop; wait for tb;
      rx <= '1'; wait for tb;
    end procedure;
    variable byte : std_logic_vector(7 downto 0);
  begin
    rst <= '1'; wait for 12 ns; rst <= '0'; wait for 33 ns;   -- asynchronous to the clock
    write(l, string'("received: "));
    for k in MSG'range loop
      byte := std_logic_vector(to_unsigned(character'pos(MSG(k)), 8));
      if k mod 2 = 0 then send(byte, '1', T_BIT * 1.03);      -- sender 3% slow
      else send(byte, '1', T_BIT * 0.97); end if;             -- sender 3% fast
      write(l, character'val(to_integer(unsigned(data))));
      if data /= byte or ferr /= '0' then errors := errors + 1; report "byte wrong" severity error; end if;
    end loop;
    writeline(output, l);
    -- a frame with a bad stop bit
    send(x"A5", '0', T_BIT);
    print("frame with stop bit = 0: data=" & to_hstring(data) & " frame_err=" & to_string(ferr));
    if ferr /= '1' then errors := errors + 1; report "framing error missed" severity error; end if;
    -- a short glitch on the line must not start a reception
    rx <= '0'; wait for 20 ns; rx <= '1'; wait for 3 * T_BIT;
    send(x"3C", '1', T_BIT);
    print("after a 20 ns glitch, next byte = " & to_hstring(data) & " frame_err=" & to_string(ferr));
    if data /= x"3C" or ferr /= '0' then errors := errors + 1; end if;
    if errors = 0 then print("PASS: UART receiver verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
