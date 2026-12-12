-- Course: CSC384 Computer Hardware Design
-- Unit 5: Using a Finite-State Machine to Control a Simple Cache
-- The cache controller of Patterson & Hennessy Section 5.7: a direct-mapped,
-- write-back, write-allocate cache with four states
--   IDLE -> COMPARE_TAG -> (hit) IDLE
--                       -> (miss, clean) ALLOCATE -> COMPARE_TAG
--                       -> (miss, dirty) WRITE_BACK -> ALLOCATE -> COMPARE_TAG
-- Memory takes MEM_LATENCY cycles and signals READY. 8 lines of one word,
-- 64-word memory. The testbench counts hits, misses and write-backs.
-- Run: ghdl -a --std=08 chd_cache_controller_fsm.vhd && ghdl -e --std=08 chd_cache_controller_fsm_tb
--      && ghdl -r --std=08 chd_cache_controller_fsm_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_cache_controller_fsm is
  generic (MEM_LATENCY : positive := 4);
  port (clk, rst : in std_logic;
        -- processor side
        cpu_req   : in  std_logic;
        cpu_write : in  std_logic;
        cpu_addr  : in  unsigned(5 downto 0);
        cpu_wdata : in  std_logic_vector(15 downto 0);
        cpu_rdata : out std_logic_vector(15 downto 0);
        cpu_ready : out std_logic;
        -- statistics
        hit_pulse, miss_pulse, wb_pulse : out std_logic;
        dbg_addr  : in  natural range 0 to 63;            -- peek into main memory
        dbg_mem   : out std_logic_vector(15 downto 0));
end entity;

architecture fsm of chd_cache_controller_fsm is
  type state_t is (IDLE, COMPARE_TAG, WRITE_BACK, ALLOCATE);
  signal state : state_t := IDLE;

  type data_t is array (0 to 7) of std_logic_vector(15 downto 0);
  type tag_t is array (0 to 7) of unsigned(2 downto 0);
  signal cdata : data_t := (others => (others => '0'));
  signal ctag  : tag_t := (others => "000");
  signal valid, dirty : std_logic_vector(0 to 7) := (others => '0');

  type mem_t is array (0 to 63) of std_logic_vector(15 downto 0);
  function mem_init return mem_t is
    variable m : mem_t;
  begin
    for i in 0 to 63 loop m(i) := std_logic_vector(to_unsigned(1000 + i, 16)); end loop;
    return m;
  end function;
  signal mem : mem_t := mem_init;
  signal mem_cnt : natural range 0 to MEM_LATENCY := 0;

  signal index : natural range 0 to 7;
  signal tag : unsigned(2 downto 0);
  signal hit : std_logic;
begin
  index <= to_integer(cpu_addr(2 downto 0));
  tag <= cpu_addr(5 downto 3);
  hit <= '1' when valid(index) = '1' and ctag(index) = tag else '0';
  cpu_rdata <= cdata(index);
  dbg_mem <= mem(dbg_addr);

  process (clk, rst)
  begin
    if rst = '1' then
      state <= IDLE; valid <= (others => '0'); dirty <= (others => '0');
      cpu_ready <= '0'; hit_pulse <= '0'; miss_pulse <= '0'; wb_pulse <= '0';
    elsif rising_edge(clk) then
      cpu_ready <= '0'; hit_pulse <= '0'; miss_pulse <= '0'; wb_pulse <= '0';
      case state is
        when IDLE =>
          if cpu_req = '1' then state <= COMPARE_TAG; end if;

        when COMPARE_TAG =>
          if hit = '1' then
            if cpu_write = '1' then                     -- write hit: update cache, mark dirty
              cdata(index) <= cpu_wdata; dirty(index) <= '1';
            end if;
            cpu_ready <= '1'; hit_pulse <= '1';
            state <= IDLE;
          else
            miss_pulse <= '1'; mem_cnt <= 0;
            if valid(index) = '1' and dirty(index) = '1' then
              state <= WRITE_BACK;                      -- old block must be written first
            else
              state <= ALLOCATE;
            end if;
          end if;

        when WRITE_BACK =>                              -- write the old block to memory
          if mem_cnt = MEM_LATENCY - 1 then
            mem(to_integer(ctag(index) & to_unsigned(index, 3))) <= cdata(index);
            dirty(index) <= '0'; wb_pulse <= '1';
            mem_cnt <= 0; state <= ALLOCATE;
          else mem_cnt <= mem_cnt + 1; end if;

        when ALLOCATE =>                                -- fetch the new block
          if mem_cnt = MEM_LATENCY - 1 then
            cdata(index) <= mem(to_integer(cpu_addr));
            ctag(index) <= tag; valid(index) <= '1'; dirty(index) <= '0';
            state <= COMPARE_TAG;                       -- retry: now it hits
          else mem_cnt <= mem_cnt + 1; end if;
      end case;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_cache_controller_fsm_tb is
end entity;

architecture sim of chd_cache_controller_fsm_tb is
  signal clk, rst, req, wr, ready, hitp, missp, wbp : std_logic := '0';
  signal addr : unsigned(5 downto 0) := (others => '0');
  signal wdata, rdata, dmem : std_logic_vector(15 downto 0) := (others => '0');
  signal daddr : natural range 0 to 63 := 0;
  signal hits, misses, wbs : natural := 0;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_cache_controller_fsm generic map (4)
    port map (clk, rst, req, wr, addr, wdata, rdata, ready, hitp, missp, wbp, daddr, dmem);
  hits   <= hits + 1   when rising_edge(clk) and hitp = '1';
  misses <= misses + 1 when rising_edge(clk) and missp = '1';
  wbs    <= wbs + 1    when rising_edge(clk) and wbp = '1';

  stim: process
    variable errors, cycles : natural := 0;
    procedure access_mem(a : natural; w : std_logic; d : natural; expect : integer) is
    begin
      wait until falling_edge(clk);
      addr <= to_unsigned(a, 6); wr <= w; wdata <= std_logic_vector(to_unsigned(d, 16)); req <= '1';
      cycles := 0;
      loop
        wait until rising_edge(clk); wait for 1 ns; cycles := cycles + 1;
        exit when ready = '1';
      end loop;
      req <= '0';
      if w = '1' then
        print("write " & integer'image(d) & " to " & integer'image(a) & HT & integer'image(cycles) & " cycles");
      else
        print("read  " & integer'image(a) & " -> " & integer'image(to_integer(unsigned(rdata))) & HT &
              integer'image(cycles) & " cycles");
        if to_integer(unsigned(rdata)) /= expect then errors := errors + 1; report "read data wrong" severity error; end if;
      end if;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    access_mem(5, '0', 0, 1005);      -- miss, clean allocate
    access_mem(5, '0', 0, 1005);      -- hit
    access_mem(5, '1', 77, 0);        -- write hit: line becomes dirty
    access_mem(5, '0', 0, 77);        -- hit, new data (memory still old: write-back)
    access_mem(13, '0', 0, 1013);     -- same index, different tag: dirty miss -> write-back
    access_mem(5, '0', 0, 77);        -- miss again, value comes back from memory
    wait until rising_edge(clk); wait for 1 ns;   -- let the statistics counters catch up
    daddr <= 5; wait for 1 ns;
    print("main memory word 5 after write-back = " & integer'image(to_integer(unsigned(dmem))));
    print("(every miss ends with a hit when COMPARE_TAG is retried)");
    print("hits = " & integer'image(hits) & ", misses = " & integer'image(misses) & ", write-backs = " & integer'image(wbs));
    if to_integer(unsigned(dmem)) /= 77 or wbs /= 1 or misses /= 3 then errors := errors + 1; end if;
    if errors = 0 then print("PASS: cache controller FSM verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
