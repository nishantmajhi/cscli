-- Course: CSC213 Computer Architecture
-- Unit 8: Asynchronous Data Transfer - Strobe and Handshaking
-- Source-initiated handshake between two units with no common clock:
--   source puts data on the bus and raises DATA_VALID; destination latches
--   the data and raises DATA_ACCEPTED; source drops DATA_VALID; destination
--   drops DATA_ACCEPTED. Both sides wait for each edge, so any delays work.
-- A strobe-only transfer (no reply) is also shown for comparison.
-- Run: ghdl -a --std=08 ca_handshaking.vhd && ghdl -e --std=08 ca_handshaking_tb
--      && ghdl -r --std=08 ca_handshaking_tb

library ieee;
use ieee.std_logic_1164.all;

-- destination unit: responds to the handshake, with its own (slow) timing
entity ca_handshaking is
  generic (RESPONSE : time := 37 ns);
  port (data_bus      : in  std_logic_vector(7 downto 0);
        data_valid    : in  std_logic;
        data_accepted : out std_logic;
        received      : out std_logic_vector(7 downto 0);
        strobe        : in  std_logic;
        strobed       : out std_logic_vector(7 downto 0));
end entity;

architecture behavioral of ca_handshaking is
begin
  handshake: process
  begin
    data_accepted <= '0';
    loop
      wait until data_valid = '1';
      wait for RESPONSE;                 -- destination is slow: the source simply waits
      received <= data_bus;              -- accept the data
      data_accepted <= '1';
      wait until data_valid = '0';
      wait for RESPONSE / 2;
      data_accepted <= '0';              -- ready for the next word
    end loop;
  end process;

  -- strobe transfer: latch on the falling edge of the strobe, no reply
  strobe_p: process (strobe)
  begin
    if falling_edge(strobe) then strobed <= data_bus; end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_handshaking_tb is
end entity;

architecture sim of ca_handshaking_tb is
  signal data_bus : std_logic_vector(7 downto 0) := (others => '0');
  signal dv, da, strobe : std_logic := '0';
  signal received, strobed : std_logic_vector(7 downto 0);
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  dest: entity work.ca_handshaking generic map (37 ns)
    port map (data_bus, dv, da, received, strobe, strobed);

  -- the source unit
  source: process
    type words_t is array (natural range <>) of natural;
    constant WORDS : words_t := (16#3A#, 16#C5#, 16#7E#);
    variable errors : natural := 0;
  begin
    for k in WORDS'range loop
      data_bus <= std_logic_vector(to_unsigned(WORDS(k), 8));
      wait for 5 ns;                       -- let the bus settle
      dv <= '1';
      print(to_string(now, ns) & ": source  - data " & to_hstring(data_bus) & " valid");
      wait until da = '1';
      print(to_string(now, ns) & ": dest    - data accepted, latched " & to_hstring(received));
      if received /= data_bus then errors := errors + 1; report "handshake transfer wrong" severity error; end if;
      dv <= '0';
      data_bus <= (others => 'X');         -- source may now change the bus
      wait until da = '0';
      print(to_string(now, ns) & ": dest    - ready for next word");
    end loop;
    -- strobe transfer
    data_bus <= x"99"; wait for 5 ns;
    strobe <= '1'; wait for 10 ns; strobe <= '0'; wait for 1 ns;
    print("strobe transfer latched " & to_hstring(strobed) & " (source gets no confirmation)");
    if strobed /= x"99" then errors := errors + 1; end if;
    if errors = 0 then print("PASS: handshaking and strobe transfers verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
