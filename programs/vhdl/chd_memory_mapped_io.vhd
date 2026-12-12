-- Course: CSC384 Computer Hardware Design
-- Unit 6: Interfacing I/O Devices to the Processor, Memory and OS
-- Memory-mapped I/O: an address decoder sends CPU loads/stores either to
-- RAM (0x000-0x0FF) or to the registers of a device (0x100-0x10F):
--   0x100 CONTROL (bit0 = start, bit1 = interrupt enable)
--   0x104 STATUS  (bit0 = ready)          0x108 DATA (result, read clears ready)
-- The device (a slow "sensor") produces a value LATENCY cycles after start.
-- The testbench plays the CPU: once with polling (busy-wait on STATUS),
-- once interrupt driven (waits for IRQ), counting the bus cycles used.
-- Run: ghdl -a --std=08 chd_memory_mapped_io.vhd && ghdl -e --std=08 chd_memory_mapped_io_tb
--      && ghdl -r --std=08 chd_memory_mapped_io_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_memory_mapped_io is
  generic (LATENCY : positive := 20);
  port (clk, rst : in std_logic;
        addr     : in unsigned(11 downto 0);
        we, re   : in std_logic;                       -- store / load strobes
        wdata    : in std_logic_vector(31 downto 0);
        rdata    : out std_logic_vector(31 downto 0);
        irq      : out std_logic);
end entity;

architecture rtl of chd_memory_mapped_io is
  type ram_t is array (0 to 63) of std_logic_vector(31 downto 0);
  signal ram : ram_t := (others => (others => '0'));
  signal sel_ram, sel_dev : std_logic;
  signal ctrl_ie, ready, busy : std_logic := '0';
  signal data_reg : std_logic_vector(31 downto 0) := (others => '0');
  signal timer : natural range 0 to LATENCY := 0;
  signal samples : natural := 0;
begin
  -- address decoder
  sel_ram <= '1' when addr < 16#100# else '0';
  sel_dev <= '1' when addr(11 downto 4) = x"10" else '0';

  process (clk, rst)
  begin
    if rst = '1' then
      ctrl_ie <= '0'; ready <= '0'; busy <= '0'; samples <= 0;
    elsif rising_edge(clk) then
      -- the device's own activity
      if busy = '1' then
        if timer = LATENCY - 1 then
          busy <= '0'; ready <= '1';
          data_reg <= std_logic_vector(to_unsigned(1000 + 7 * samples, 32));
          samples <= samples + 1;
        else timer <= timer + 1; end if;
      end if;
      -- CPU stores
      if we = '1' and sel_ram = '1' then ram(to_integer(addr(7 downto 2))) <= wdata; end if;
      if we = '1' and sel_dev = '1' and addr(3 downto 0) = x"0" then
        ctrl_ie <= wdata(1);
        if wdata(0) = '1' then busy <= '1'; timer <= 0; ready <= '0'; end if;   -- start command
      end if;
      -- reading DATA acknowledges the device
      if re = '1' and sel_dev = '1' and addr(3 downto 0) = x"8" then ready <= '0'; end if;
    end if;
  end process;

  -- CPU loads (combinational read mux)
  rdata <= ram(to_integer(addr(7 downto 2))) when sel_ram = '1' else
           (31 downto 2 => '0') & ctrl_ie & busy when sel_dev = '1' and addr(3 downto 0) = x"0" else
           (31 downto 1 => '0') & ready         when sel_dev = '1' and addr(3 downto 0) = x"4" else
           data_reg                             when sel_dev = '1' and addr(3 downto 0) = x"8" else
           (others => '0');
  irq <= ready and ctrl_ie;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_memory_mapped_io_tb is
end entity;

architecture sim of chd_memory_mapped_io_tb is
  signal clk, rst, we, re, irq : std_logic := '0';
  signal addr : unsigned(11 downto 0) := (others => '0');
  signal wdata, rdata : std_logic_vector(31 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_memory_mapped_io generic map (20) port map (clk, rst, addr, we, re, wdata, rdata, irq);

  stim: process
    variable errors, bus_cycles, polls : natural := 0;
    variable v : std_logic_vector(31 downto 0);
    -- one CPU bus transaction per clock
    procedure store(a : natural; d : natural) is
    begin
      wait until falling_edge(clk);
      addr <= to_unsigned(a, 12); wdata <= std_logic_vector(to_unsigned(d, 32)); we <= '1'; re <= '0';
      wait until rising_edge(clk); wait for 1 ns; we <= '0';
      bus_cycles := bus_cycles + 1;
    end procedure;
    procedure load(a : natural; d : out std_logic_vector(31 downto 0)) is
    begin
      wait until falling_edge(clk);
      addr <= to_unsigned(a, 12); re <= '1'; we <= '0'; wait for 1 ns;
      d := rdata;
      wait until rising_edge(clk); wait for 1 ns; re <= '0';
      bus_cycles := bus_cycles + 1;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    -- ordinary memory access through the same bus
    store(16#010#, 12345); load(16#010#, v);
    print("RAM[0x010] = " & integer'image(to_integer(unsigned(v))));
    if to_integer(unsigned(v)) /= 12345 then errors := errors + 1; end if;

    -- programmed I/O with polling
    bus_cycles := 0;
    store(16#100#, 1);                                   -- CONTROL: start, no interrupts
    loop
      load(16#104#, v); polls := polls + 1;              -- read STATUS
      exit when v(0) = '1';
    end loop;
    load(16#108#, v);                                    -- read DATA
    print("polling: value " & integer'image(to_integer(unsigned(v))) & " after " & integer'image(polls) &
          " status reads; CPU used the bus for " & integer'image(bus_cycles) & " cycles");
    if to_integer(unsigned(v)) /= 1000 then errors := errors + 1; end if;

    -- interrupt-driven I/O: start, then the CPU is free until IRQ
    bus_cycles := 0;
    store(16#100#, 3);                                   -- start + interrupt enable
    wait until irq = '1';                                -- CPU does other work meanwhile
    print("interrupt received at " & to_string(now, ns));
    load(16#108#, v);                                    -- the handler reads DATA
    wait for 1 ns;
    print("interrupt-driven: value " & integer'image(to_integer(unsigned(v))) & ", CPU used the bus for " &
          integer'image(bus_cycles) & " cycles, IRQ now " & to_string(irq));
    if to_integer(unsigned(v)) /= 1007 or irq /= '0' or bus_cycles /= 2 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: memory-mapped I/O with polling and interrupts verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
