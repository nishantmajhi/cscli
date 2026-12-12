-- Course: CSC213 Computer Architecture
-- Unit 9: Cache Memory - Locality of Reference, Hit and Miss Ratio, Mapping
-- Direct-mapped cache of 8 lines (one word per line) in front of a 64-word
-- main memory. The 6-bit address splits into TAG (3 bits) and INDEX (3 bits);
-- hit = valid(index) and tag(index) = TAG. On a miss the word is fetched from
-- memory into the line. Write-through policy for stores. The testbench runs
-- an address trace with a loop (locality) and reports the hit ratio.
-- Run: ghdl -a --std=08 ca_direct_mapped_cache.vhd && ghdl -e --std=08 ca_direct_mapped_cache_tb
--      && ghdl -r --std=08 ca_direct_mapped_cache_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_direct_mapped_cache is
  port (clk, rst : in std_logic;
        req      : in std_logic;                      -- access request this cycle
        we       : in std_logic;                      -- 1 = write, 0 = read
        addr     : in std_logic_vector(5 downto 0);
        wdata    : in std_logic_vector(7 downto 0);
        rdata    : out std_logic_vector(7 downto 0);
        hit      : out std_logic);                    -- combinational hit logic
end entity;

architecture rtl of ca_direct_mapped_cache is
  type mem_t is array (0 to 63) of std_logic_vector(7 downto 0);
  function mem_init return mem_t is
    variable m : mem_t;
  begin
    for i in 0 to 63 loop m(i) := std_logic_vector(to_unsigned(i + 128, 8)); end loop;
    return m;
  end function;
  signal mem : mem_t := mem_init;

  type data_t is array (0 to 7) of std_logic_vector(7 downto 0);
  type tag_t  is array (0 to 7) of std_logic_vector(2 downto 0);
  signal cdata : data_t := (others => (others => '0'));
  signal ctag  : tag_t := (others => "000");
  signal valid : std_logic_vector(0 to 7) := (others => '0');

  signal tag_f   : std_logic_vector(2 downto 0);
  signal index   : natural range 0 to 7;
  signal hit_i   : std_logic;
begin
  tag_f <= addr(5 downto 3);
  index <= to_integer(unsigned(addr(2 downto 0)));

  -- the hit logic: valid bit AND tag comparator
  hit_i <= valid(index) and (ctag(index) ?= tag_f);
  hit <= hit_i;

  -- read data: from the cache on a hit, otherwise straight from memory
  rdata <= cdata(index) when hit_i = '1' else mem(to_integer(unsigned(addr)));

  process (clk, rst)
  begin
    if rst = '1' then
      valid <= (others => '0');
    elsif rising_edge(clk) and req = '1' then
      if we = '1' then
        mem(to_integer(unsigned(addr))) <= wdata;          -- write-through to memory
        cdata(index) <= wdata; ctag(index) <= tag_f; valid(index) <= '1';
      elsif hit_i = '0' then                               -- read miss: fill the line
        cdata(index) <= mem(to_integer(unsigned(addr)));
        ctag(index) <= tag_f; valid(index) <= '1';
      end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_direct_mapped_cache_tb is
end entity;

architecture sim of ca_direct_mapped_cache_tb is
  signal clk, rst, req, we, hit : std_logic := '0';
  signal addr : std_logic_vector(5 downto 0) := (others => '0');
  signal wdata, rdata : std_logic_vector(7 downto 0) := (others => '0');
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_direct_mapped_cache port map (clk, rst, req, we, addr, wdata, rdata, hit);

  stim: process
    variable errors, hits, total : natural := 0;
    variable model : integer;
    type trace_t is array (natural range <>) of natural;
    -- a loop over 4 words run 3 times, then two conflicting addresses (same index)
    constant TRACE : trace_t := (0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 8, 0, 8, 0, 9, 9);
    constant EXPECT_HIT : std_logic_vector(TRACE'range) := "000011111111" & "000001";
    procedure access_word(a : natural; w : std_logic; d : natural) is
    begin
      wait until falling_edge(clk);
      addr <= std_logic_vector(to_unsigned(a, 6)); we <= w; req <= '1';
      wdata <= std_logic_vector(to_unsigned(d, 8));
      wait for 1 ns;
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    print("addr tag index | hit | data");
    for k in TRACE'range loop
      access_word(TRACE(k), '0', 0);
      total := total + 1;
      if hit = '1' then hits := hits + 1; end if;
      print(" " & integer'image(TRACE(k)) & HT & to_string(addr(5 downto 3)) & "  " &
            to_string(addr(2 downto 0)) & "  |  " & to_string(hit) & "  | " &
            integer'image(to_integer(unsigned(rdata))));
      if hit /= EXPECT_HIT(k) or to_integer(unsigned(rdata)) /= TRACE(k) + 128 then
        errors := errors + 1; report "cache behaviour wrong" severity error;
      end if;
    end loop;
    wait until falling_edge(clk); req <= '0';
    print("hit ratio = " & integer'image(hits) & "/" & integer'image(total));
    -- write-through: store 77 at address 9 (cached) then read it back
    access_word(9, '1', 77);
    access_word(9, '0', 0);
    print("after write-through store of 77 to address 9: read " &
          integer'image(to_integer(unsigned(rdata))) & " hit=" & to_string(hit));
    if to_integer(unsigned(rdata)) /= 77 or hit /= '1' then errors := errors + 1; end if;
    wait until falling_edge(clk); req <= '0';
    if errors = 0 then print("PASS: direct-mapped cache hit logic verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
