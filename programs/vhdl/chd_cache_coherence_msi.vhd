-- Course: CSC384 Computer Hardware Design
-- Unit 5: Parallelism and Memory Hierarchies - Cache Coherence (snooping MSI)
-- Two processors with private caches share one bus and memory. Each cache
-- keeps the shared variable X in state M (modified), S (shared) or I
-- (invalid). A processor request may put BusRd or BusRdX on the bus; the
-- other cache snoops it: M -> S on BusRd (supplying / writing back the dirty
-- data), M or S -> I on BusRdX. One processor request is served per clock.
-- Run: ghdl -a --std=08 chd_cache_coherence_msi.vhd && ghdl -e --std=08 chd_cache_coherence_msi_tb
--      && ghdl -r --std=08 chd_cache_coherence_msi_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package chd_cache_coherence_msi_pkg is
  type msi_t is (I, S, M);
  type bus_t is (NONE, BUS_RD, BUS_RDX);
  type msi_pair is array (0 to 1) of msi_t;
  type data_pair is array (0 to 1) of unsigned(7 downto 0);
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.chd_cache_coherence_msi_pkg.all;

entity chd_cache_coherence_msi is
  port (clk, rst : in std_logic;
        go       : in std_logic;                     -- a processor request this cycle
        cpu      : in natural range 0 to 1;
        write    : in std_logic;                     -- 0 read, 1 write
        wdata    : in unsigned(7 downto 0);
        rdata    : out unsigned(7 downto 0);         -- value the processor sees
        states   : out msi_pair;
        mem_val  : out unsigned(7 downto 0);
        bus_op   : out bus_t);
end entity;

architecture rtl of chd_cache_coherence_msi is
  signal st   : msi_pair := (I, I);
  signal data : data_pair := (others => (others => '0'));
  signal mem  : unsigned(7 downto 0) := x"0A";        -- X = 10 initially
begin
  process (clk, rst)
    variable me, other : natural range 0 to 1;
    variable fresh : unsigned(7 downto 0);
  begin
    if rst = '1' then
      st <= (I, I); mem <= x"0A"; bus_op <= NONE;
    elsif rising_edge(clk) then
      bus_op <= NONE;
      if go = '1' then
        me := cpu; other := 1 - cpu;
        -- where does the latest copy live? (the other cache if it holds it in M)
        if st(other) = M then fresh := data(other); else fresh := mem; end if;
        if write = '0' then                            -------- processor read
          if st(me) = I then                           -- read miss
            bus_op <= BUS_RD;
            if st(other) = M then                      -- snoop: owner flushes, M -> S
              mem <= data(other); st(other) <= S;
            end if;
            data(me) <= fresh; st(me) <= S;
            rdata <= fresh;
          else
            rdata <= data(me);                         -- read hit in S or M
          end if;
        else                                           -------- processor write
          if st(me) /= M then                          -- write miss or upgrade from S
            bus_op <= BUS_RDX;
            if st(other) = M then mem <= data(other); end if;   -- owner flushes first
            st(other) <= I;                            -- snoop: invalidate other copy
          end if;
          data(me) <= wdata; st(me) <= M;              -- memory is now stale (write-back)
          rdata <= wdata;
        end if;
      end if;
    end if;
  end process;
  states <= st; mem_val <= mem;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.chd_cache_coherence_msi_pkg.all;

entity chd_cache_coherence_msi_tb is
end entity;

architecture sim of chd_cache_coherence_msi_tb is
  signal clk, rst, go, wr : std_logic := '0';
  signal cpu : natural range 0 to 1 := 0;
  signal wdata, rdata, memv : unsigned(7 downto 0) := (others => '0');
  signal states : msi_pair;
  signal bus_op : bus_t;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_cache_coherence_msi port map (clk, rst, go, cpu, wr, wdata, rdata, states, memv, bus_op);

  stim: process
    variable errors : natural := 0;
    variable latest : natural := 10;              -- sequential-consistency model of X
    procedure op(p : natural; w : std_logic; v : natural; e0, e1 : msi_t) is
    begin
      wait until falling_edge(clk);
      cpu <= p; wr <= w; wdata <= to_unsigned(v, 8); go <= '1';
      wait until rising_edge(clk); wait for 1 ns; go <= '0';
      if w = '1' then
        latest := v;
        print("P" & integer'image(p) & " writes X=" & integer'image(v) & HT & "bus " & bus_t'image(bus_op) &
              HT & "states P0=" & msi_t'image(states(0)) & " P1=" & msi_t'image(states(1)) &
              "  memory X=" & integer'image(to_integer(memv)));
      else
        print("P" & integer'image(p) & " reads  X=" & integer'image(to_integer(rdata)) & HT & "bus " &
              bus_t'image(bus_op) & HT & "states P0=" & msi_t'image(states(0)) & " P1=" &
              msi_t'image(states(1)) & "  memory X=" & integer'image(to_integer(memv)));
        if to_integer(rdata) /= latest then errors := errors + 1; report "stale value read!" severity error; end if;
      end if;
      if states(0) /= e0 or states(1) /= e1 then errors := errors + 1; report "MSI state wrong" severity error; end if;
      -- coherence invariant: never two M copies, never M together with S
      if states(0) = M and states(1) /= I then errors := errors + 1; end if;
      if states(1) = M and states(0) /= I then errors := errors + 1; end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    op(0, '0', 0, S, I);      -- P0 read miss: BusRd from memory
    op(1, '0', 0, S, S);      -- P1 read miss: both shared
    op(0, '1', 20, M, I);     -- P0 write: upgrade, BusRdX invalidates P1
    op(1, '0', 0, S, S);      -- P1 read miss: P0 flushes 20, both shared
    op(1, '1', 30, I, M);     -- P1 write: invalidates P0
    op(1, '1', 31, I, M);     -- write hit in M: no bus traffic
    op(0, '1', 40, M, I);     -- P0 write miss: P1 flushes, then is invalidated
    op(0, '0', 0, M, I);      -- read hit in M
    op(1, '0', 0, S, S);      -- P1 read: gets 40
    if errors = 0 then print("PASS: MSI snooping protocol keeps the caches coherent");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
