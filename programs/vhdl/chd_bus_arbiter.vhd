-- Course: CSC384 Computer Hardware Design
-- Unit 6: Connecting Processors, Memory and I/O Devices; Unit 7: Shared
-- Memory Multiprocessors - bus arbitration
-- Four bus masters (processors / DMA devices) request a shared bus. Two
-- arbiters are compared: fixed priority (master 0 always wins, others may
-- starve) and round-robin (the most recent winner gets the lowest priority,
-- so every requester is served within 4 grants). Grants are one-hot.
-- Run: ghdl -a --std=08 chd_bus_arbiter.vhd && ghdl -e --std=08 chd_bus_arbiter_tb && ghdl -r --std=08 chd_bus_arbiter_tb

library ieee;
use ieee.std_logic_1164.all;

entity chd_bus_arbiter is
  port (clk, rst : in std_logic;
        req      : in std_logic_vector(3 downto 0);
        grant_fixed : out std_logic_vector(3 downto 0);
        grant_rr    : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of chd_bus_arbiter is
  signal last : natural range 0 to 3 := 3;          -- last round-robin winner
  signal g_rr : std_logic_vector(3 downto 0);
begin
  -- fixed priority: lowest index wins
  process (req)
  begin
    grant_fixed <= "0000";
    for i in 3 downto 0 loop
      if req(i) = '1' then grant_fixed <= (others => '0'); grant_fixed(i) <= '1'; end if;
    end loop;
  end process;

  -- round robin: search starting just after the last winner
  process (req, last)
    variable k : natural range 0 to 3;
  begin
    g_rr <= "0000";
    for n in 1 to 4 loop
      k := (last + n) mod 4;
      if req(k) = '1' then
        g_rr <= (others => '0'); g_rr(k) <= '1';
        exit;
      end if;
    end loop;
  end process;
  grant_rr <= g_rr;

  process (clk, rst)
  begin
    if rst = '1' then last <= 3;
    elsif rising_edge(clk) then
      for i in 0 to 3 loop
        if g_rr(i) = '1' then last <= i; end if;    -- remember who used the bus
      end loop;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity chd_bus_arbiter_tb is
end entity;

architecture sim of chd_bus_arbiter_tb is
  signal clk, rst : std_logic := '0';
  signal req, gf, gr : std_logic_vector(3 downto 0) := "0000";
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function ones(x : std_logic_vector) return natural is
    variable n : natural := 0;
  begin
    for i in x'range loop if x(i) = '1' then n := n + 1; end if; end loop;
    return n;
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_bus_arbiter port map (clk, rst, req, gf, gr);

  stim: process
    type cnt_t is array (0 to 3) of natural;
    variable won_f, won_r, waiting : cnt_t := (others => 0);
    variable errors : natural := 0;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    req <= "1111";                         -- every master wants the bus all the time
    print("cycle | fixed-priority grant | round-robin grant   (req = 1111)");
    for c in 1 to 12 loop
      wait until falling_edge(clk);
      if c <= 6 then print("  " & integer'image(c) & HT & "| " & to_string(gf) & HT & HT & "       | " & to_string(gr)); end if;
      for i in 0 to 3 loop
        if gf(i) = '1' then won_f(i) := won_f(i) + 1; end if;
        if gr(i) = '1' then won_r(i) := won_r(i) + 1; end if;
      end loop;
      if ones(gf) /= 1 or ones(gr) /= 1 then errors := errors + 1; report "grant not one-hot" severity error; end if;
    end loop;
    print("grants in 12 cycles, fixed: M0=" & integer'image(won_f(0)) & " M1=" & integer'image(won_f(1)) &
          " M2=" & integer'image(won_f(2)) & " M3=" & integer'image(won_f(3)));
    print("grants in 12 cycles, round-robin: M0=" & integer'image(won_r(0)) & " M1=" & integer'image(won_r(1)) &
          " M2=" & integer'image(won_r(2)) & " M3=" & integer'image(won_r(3)));
    if won_f(3) /= 0 or won_r(0) /= 3 or won_r(3) /= 3 then errors := errors + 1; end if;
    -- irregular requests: a requester must never wait more than 3 cycles under round robin
    for c in 1 to 60 loop
      wait until falling_edge(clk);
      req <= "1111" when c mod 7 /= 0 else "0101";
      wait for 1 ns;
      for i in 0 to 3 loop
        if req(i) = '1' and gr(i) = '0' then waiting(i) := waiting(i) + 1; else waiting(i) := 0; end if;
        if waiting(i) > 3 then errors := errors + 1; report "starvation" severity error; end if;
      end loop;
    end loop;
    req <= "0000"; wait until falling_edge(clk);
    if gr /= "0000" or gf /= "0000" then errors := errors + 1; end if;
    if errors = 0 then print("PASS: arbiters verified (round robin is fair, fixed priority starves M3)");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
