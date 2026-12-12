-- Course: CSC213 Computer Architecture
-- Unit 8: Priority Interrupt - Daisy-Chaining and Parallel Priority Interrupt
-- (1) Daisy chain: each device passes the acknowledge (PI -> PO) on unless it
-- is requesting, in which case it blocks it and places its vector address
-- (VAD) on the bus. (2) Parallel priority interrupt (Mano Fig. 11-14):
-- interrupt register AND mask register feed a 4-input priority encoder; IST
-- (interrupt status) AND IEN raise INTR, and the encoder output x y forms
-- the vector address 000xy0 (hex 00, 02, 04, 06 for I0 .. I3).
-- Run: ghdl -a --std=08 ca_priority_interrupt.vhd && ghdl -e --std=08 ca_priority_interrupt_tb
--      && ghdl -r --std=08 ca_priority_interrupt_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- one stage of the daisy chain
entity ca_daisy_stage is
  generic (VAD : natural);
  port (req, pi : in std_logic;
        po      : out std_logic;
        vad_out : out std_logic_vector(7 downto 0));   -- 'Z' unless this device answers
end entity;
architecture rtl of ca_daisy_stage is
begin
  po <= pi and not req;                                  -- pass on only if not requesting
  vad_out <= std_logic_vector(to_unsigned(VAD, 8)) when (pi and req) = '1' else (others => 'Z');
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_priority_interrupt is
  port (-- daisy chain with 3 devices (device 1 nearest the CPU = highest priority)
        dreq   : in  std_logic_vector(1 to 3);
        inta   : in  std_logic;                          -- CPU interrupt acknowledge
        dintr  : out std_logic;                          -- shared interrupt request line
        vad_bus: out std_logic_vector(7 downto 0);
        -- parallel priority interrupt
        irq    : in  std_logic_vector(0 to 3);           -- I0 highest priority
        mask   : in  std_logic_vector(0 to 3);           -- 1 = enabled
        ien    : in  std_logic;                          -- interrupt enable flip-flop
        intr   : out std_logic;
        vector : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of ca_priority_interrupt is
  signal chain : std_logic_vector(1 to 4);
  signal pending : std_logic_vector(0 to 3);
  signal x, y, ist : std_logic;
begin
  ---------------- daisy chain ----------------
  dintr <= dreq(1) or dreq(2) or dreq(3);                -- wired-OR request line
  chain(1) <= inta;
  vad_bus <= (others => 'Z');                            -- default driver (resolved bus)
  st1: entity work.ca_daisy_stage generic map (16#20#) port map (dreq(1), chain(1), chain(2), vad_bus);
  st2: entity work.ca_daisy_stage generic map (16#24#) port map (dreq(2), chain(2), chain(3), vad_bus);
  st3: entity work.ca_daisy_stage generic map (16#28#) port map (dreq(3), chain(3), chain(4), vad_bus);

  ---------------- parallel priority ----------------
  pending <= irq and mask;
  -- priority encoder truth table: x = I0'I1', y = I0'I1 + I0'I2'
  x <= not pending(0) and not pending(1);
  y <= (not pending(0) and pending(1)) or (not pending(0) and not pending(2));
  ist <= pending(0) or pending(1) or pending(2) or pending(3);
  intr <= ist and ien;
  vector <= "00000" & x & y & '0';
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity ca_priority_interrupt_tb is
end entity;

architecture sim of ca_priority_interrupt_tb is
  signal dreq : std_logic_vector(1 to 3) := "000";
  signal inta, dintr, ien, intr : std_logic := '0';
  signal vad_bus, vector : std_logic_vector(7 downto 0);
  signal irq, mask : std_logic_vector(0 to 3) := "0000";
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.ca_priority_interrupt port map (dreq, inta, dintr, vad_bus, irq, mask, ien, intr, vector);

  stim: process
    variable errors : natural := 0;
    procedure daisy(r : std_logic_vector(1 to 3); exp : std_logic_vector(7 downto 0)) is
    begin
      dreq <= r; inta <= '0'; wait for 1 ns;
      inta <= dintr; wait for 1 ns;                      -- CPU acknowledges if INT is high
      print("daisy chain requests " & to_string(r) & ": INT=" & to_string(dintr) &
            " VAD on bus = " & to_hstring(vad_bus));
      if vad_bus /= exp then errors := errors + 1; report "daisy chain wrong" severity error; end if;
    end procedure;
    procedure parallel(i, m : std_logic_vector(0 to 3); e : std_logic;
                       exp_intr : std_logic; exp_v : std_logic_vector(7 downto 0)) is
    begin
      irq <= i; mask <= m; ien <= e; wait for 1 ns;
      print("parallel: I0..I3=" & to_string(i) & " mask=" & to_string(m) & " IEN=" & to_string(e) &
            " -> INTR=" & to_string(intr) & " vector=" & to_hstring(vector));
      if intr /= exp_intr or (exp_intr = '1' and vector /= exp_v) then
        errors := errors + 1; report "parallel priority wrong" severity error;
      end if;
    end procedure;
  begin
    daisy("001", x"28");
    daisy("011", x"24");      -- device 2 blocks device 3
    daisy("111", x"20");
    daisy("000", "ZZZZZZZZ");
    parallel("0001", "1111", '1', '1', x"06");
    parallel("0101", "1111", '1', '1', x"02");
    parallel("1111", "1111", '1', '1', x"00");
    parallel("1111", "0011", '1', '1', x"04");   -- I0, I1 masked off
    parallel("0011", "1111", '0', '0', x"04");   -- interrupts disabled
    parallel("0000", "1111", '1', '0', x"00");
    if errors = 0 then print("PASS: daisy-chain and parallel priority interrupt verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
