-- Course: CSC384 Computer Hardware Design
-- Unit 5: Virtual Memory - address translation with a TLB
-- 16-bit virtual addresses with 256-byte pages (8-bit VPN, 8-bit offset)
-- map to 12-bit physical addresses (4-bit PPN). A 4-entry fully
-- associative TLB is searched in parallel; on a miss a small FSM "walks"
-- the page table in memory (PT_LATENCY cycles) and refills the TLB with
-- round-robin replacement. A page-table entry with valid = 0 raises a
-- page fault.
-- Run: ghdl -a --std=08 chd_tlb.vhd && ghdl -e --std=08 chd_tlb_tb && ghdl -r --std=08 chd_tlb_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_tlb is
  generic (PT_LATENCY : positive := 3);
  port (clk, rst : in std_logic;
        req      : in std_logic;
        vaddr    : in unsigned(15 downto 0);
        paddr    : out unsigned(11 downto 0);
        ready    : out std_logic;              -- translation available
        tlb_hit  : out std_logic;              -- 1 if it came straight from the TLB
        page_fault : out std_logic);
end entity;

architecture rtl of chd_tlb is
  -- page table: VPN -> (valid, PPN); only some pages are mapped
  type pte_t is record valid : std_logic; ppn : unsigned(3 downto 0); end record;
  type pt_t is array (0 to 255) of pte_t;
  function pt_init return pt_t is
    variable t : pt_t := (others => ('0', "0000"));
  begin
    t(16#00#) := ('1', x"5"); t(16#01#) := ('1', x"2"); t(16#02#) := ('1', x"9");
    t(16#10#) := ('1', x"7"); t(16#20#) := ('1', x"C"); t(16#FF#) := ('1', x"1");
    return t;
  end function;
  constant PAGE_TABLE : pt_t := pt_init;

  type tlb_entry_t is record valid : std_logic; vpn : unsigned(7 downto 0); ppn : unsigned(3 downto 0); end record;
  type tlb_t is array (0 to 3) of tlb_entry_t;
  signal tlb : tlb_t := (others => ('0', x"00", x"0"));
  signal next_victim : natural range 0 to 3 := 0;

  type state_t is (LOOKUP, WALK, DONE);
  signal state : state_t := LOOKUP;
  signal cnt : natural range 0 to PT_LATENCY := 0;
  signal vpn : unsigned(7 downto 0);
  signal match : std_logic_vector(0 to 3);
  signal hit : std_logic;
  signal hit_ppn : unsigned(3 downto 0);
  signal fault_r, from_tlb : std_logic := '0';
  signal walk_ppn : unsigned(3 downto 0) := x"0";
begin
  vpn <= vaddr(15 downto 8);
  -- fully associative search: one comparator per entry
  cmp: for i in 0 to 3 generate
    match(i) <= '1' when tlb(i).valid = '1' and tlb(i).vpn = vpn else '0';
  end generate;
  hit <= match(0) or match(1) or match(2) or match(3);
  process (match, tlb)
  begin
    hit_ppn <= x"0";
    for i in 0 to 3 loop
      if match(i) = '1' then hit_ppn <= tlb(i).ppn; end if;
    end loop;
  end process;

  process (clk, rst)
  begin
    if rst = '1' then
      state <= LOOKUP; tlb <= (others => ('0', x"00", x"0")); next_victim <= 0;
    elsif rising_edge(clk) then
      case state is
        when LOOKUP =>
          if req = '1' then
            if hit = '1' then
              state <= DONE; from_tlb <= '1'; fault_r <= '0'; walk_ppn <= hit_ppn;
            else
              state <= WALK; cnt <= 0; from_tlb <= '0';
            end if;
          end if;
        when WALK =>                          -- page-table walk in memory
          if cnt = PT_LATENCY - 1 then
            if PAGE_TABLE(to_integer(vpn)).valid = '1' then
              tlb(next_victim) <= ('1', vpn, PAGE_TABLE(to_integer(vpn)).ppn);
              next_victim <= (next_victim + 1) mod 4;
              walk_ppn <= PAGE_TABLE(to_integer(vpn)).ppn; fault_r <= '0';
            else
              fault_r <= '1';                 -- the OS would now load the page
            end if;
            state <= DONE;
          else cnt <= cnt + 1; end if;
        when DONE =>
          if req = '0' then state <= LOOKUP; end if;
      end case;
    end if;
  end process;
  ready <= '1' when state = DONE else '0';
  tlb_hit <= from_tlb;
  page_fault <= fault_r;
  paddr <= walk_ppn & vaddr(7 downto 0);      -- PPN concatenated with the page offset
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_tlb_tb is
end entity;

architecture sim of chd_tlb_tb is
  signal clk, rst, req, ready, hit, fault : std_logic := '0';
  signal vaddr : unsigned(15 downto 0) := (others => '0');
  signal paddr : unsigned(11 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function hit_text(h : std_logic) return string is
  begin
    if h = '1' then return "hit "; else return "miss"; end if;
  end function;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.chd_tlb generic map (3) port map (clk, rst, req, vaddr, paddr, ready, hit, fault);

  stim: process
    variable errors, hits, total : natural := 0;
    procedure translate(va : unsigned(15 downto 0); e_pa : integer; e_hit : std_logic) is
      variable cycles : natural := 0;
    begin
      wait until falling_edge(clk); vaddr <= va; req <= '1';
      loop
        wait until rising_edge(clk); wait for 1 ns; cycles := cycles + 1;
        exit when ready = '1';
      end loop;
      total := total + 1;
      if fault = '1' then
        print("VA " & to_hstring(va) & " -> PAGE FAULT (" & integer'image(cycles) & " cycles)");
        if e_pa >= 0 then errors := errors + 1; end if;
      else
        if hit = '1' then hits := hits + 1; end if;
        print("VA " & to_hstring(va) & " -> PA " & to_hstring(paddr) & "  TLB " &
              hit_text(hit) & " (" & integer'image(cycles) & " cycles)");
        if to_integer(paddr) /= e_pa or hit /= e_hit then errors := errors + 1; report "translation wrong" severity error; end if;
      end if;
      wait until falling_edge(clk); req <= '0';
    end procedure;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    translate(x"0034", 16#534#, '0');    -- page 00 -> frame 5, miss then refill
    translate(x"00FF", 16#5FF#, '1');    -- same page: hit
    translate(x"0110", 16#210#, '0');
    translate(x"0200", 16#900#, '0');
    translate(x"1004", 16#704#, '0');
    translate(x"0120", 16#220#, '1');
    translate(x"2008", 16#C08#, '0');    -- 5th page: replaces the oldest entry (page 00)
    translate(x"0001", 16#501#, '0');    -- page 00 was evicted: miss again
    translate(x"3000", -1, '0');         -- unmapped page: fault
    print("TLB hits " & integer'image(hits) & " of " & integer'image(total) & " translations");
    if errors = 0 then print("PASS: TLB and page-table walk verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
