-- Course: CSC384 Computer Hardware Design
-- Unit 5: Measuring and Improving Cache Performance - set-associative caches
-- A 2-way set-associative cache with 4 sets (8 blocks) and LRU replacement:
-- the index selects a set, both ways' tags are compared in parallel, and a
-- per-set LRU bit chooses the victim on a miss. The same address trace is
-- also run on an 8-block direct-mapped cache to compare miss counts
-- (conflict misses). Block addresses only; data is not modelled.
-- Run: ghdl -a --std=08 chd_set_associative_cache.vhd && ghdl -e --std=08 chd_set_associative_cache_tb
--      && ghdl -r --std=08 chd_set_associative_cache_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_set_associative_cache is
  port (clk, rst : in std_logic;
        req      : in std_logic;
        block_addr : in unsigned(7 downto 0);
        hit2     : out std_logic;     -- 2-way set-associative hit (combinational)
        hit1     : out std_logic);    -- direct-mapped hit
end entity;

architecture rtl of chd_set_associative_cache is
  -- 2-way, 4 sets: index = addr(1 downto 0), tag = addr(7 downto 2)
  type tags2_t is array (0 to 3, 0 to 1) of unsigned(5 downto 0);
  signal tag2 : tags2_t := (others => (others => (others => '0')));
  type valid2_t is array (0 to 3) of std_logic_vector(0 to 1);
  signal valid2 : valid2_t := (others => "00");
  signal lru : std_logic_vector(0 to 3) := (others => '0');   -- way to replace next
  -- direct mapped, 8 blocks: index = addr(2 downto 0), tag = addr(7 downto 3)
  type tags1_t is array (0 to 7) of unsigned(4 downto 0);
  signal tag1 : tags1_t := (others => (others => '0'));
  signal valid1 : std_logic_vector(0 to 7) := (others => '0');

  signal set2 : natural range 0 to 3;
  signal t2 : unsigned(5 downto 0);
  signal way_hit : std_logic_vector(0 to 1);
  signal idx1 : natural range 0 to 7;
  signal t1 : unsigned(4 downto 0);
begin
  set2 <= to_integer(block_addr(1 downto 0));
  t2 <= block_addr(7 downto 2);
  -- two comparators working in parallel
  way_hit(0) <= '1' when valid2(set2)(0) = '1' and tag2(set2, 0) = t2 else '0';
  way_hit(1) <= '1' when valid2(set2)(1) = '1' and tag2(set2, 1) = t2 else '0';
  hit2 <= way_hit(0) or way_hit(1);

  idx1 <= to_integer(block_addr(2 downto 0));
  t1 <= block_addr(7 downto 3);
  hit1 <= '1' when valid1(idx1) = '1' and tag1(idx1) = t1 else '0';

  process (clk, rst)
    variable victim : natural range 0 to 1;
  begin
    if rst = '1' then
      valid2 <= (others => "00"); valid1 <= (others => '0'); lru <= (others => '0');
    elsif rising_edge(clk) and req = '1' then
      -- 2-way: update LRU on a hit, replace the LRU way on a miss
      if way_hit(0) = '1' then lru(set2) <= '1';
      elsif way_hit(1) = '1' then lru(set2) <= '0';
      else
        if lru(set2) = '1' then victim := 1; else victim := 0; end if;
        tag2(set2, victim) <= t2; valid2(set2)(victim) <= '1';
        if victim = 0 then lru(set2) <= '1'; else lru(set2) <= '0'; end if;
      end if;
      -- direct mapped: always replace on a miss
      if not (valid1(idx1) = '1' and tag1(idx1) = t1) then
        tag1(idx1) <= t1; valid1(idx1) <= '1';
      end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_set_associative_cache_tb is
end entity;

architecture sim of chd_set_associative_cache_tb is
  signal clk, rst, req, hit2, hit1 : std_logic := '0';
  signal addr : unsigned(7 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_set_associative_cache port map (clk, rst, req, addr, hit2, hit1);

  stim: process
    type trace_t is array (natural range <>) of natural;
    -- the textbook trace 0, 8, 0, 6, 8 followed by a loop over 0, 8, 16 (one set)
    constant TRACE : trace_t := (0, 8, 0, 6, 8, 0, 8, 16, 0, 8, 16, 1, 9, 1, 9);
    constant EXP2 : std_logic_vector(TRACE'range) := "001011100000011";
    variable errors, miss1, miss2 : natural := 0;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("block | 2-way | direct-mapped");
    for k in TRACE'range loop
      wait until falling_edge(clk);
      addr <= to_unsigned(TRACE(k), 8); req <= '1'; wait for 1 ns;
      if hit2 = '0' then miss2 := miss2 + 1; end if;
      if hit1 = '0' then miss1 := miss1 + 1; end if;
      print("  " & integer'image(TRACE(k)) & HT & "| " & to_string(hit2) & "     | " & to_string(hit1));
      if hit2 /= EXP2(k) then errors := errors + 1; report "2-way hit wrong" severity error; end if;
    end loop;
    wait until falling_edge(clk); req <= '0';
    print("misses: 2-way LRU = " & integer'image(miss2) & ", direct-mapped = " & integer'image(miss1) &
          " (out of " & integer'image(TRACE'length) & ")");
    if miss2 >= miss1 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: set-associative cache with LRU verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
