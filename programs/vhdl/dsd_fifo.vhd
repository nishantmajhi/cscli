-- Course: CSC417 Digital System Design
-- Unit 5/7: Sequential design in VHDL - synchronous FIFO buffer
-- Synchronous FIFO (first-in first-out) of DEPTH words: a circular buffer
-- with write and read pointers and an occupancy counter that gives the FULL
-- and EMPTY flags. Writes when full and reads when empty are ignored.
-- The testbench compares it against a queue model with random traffic.
-- Run: ghdl -a --std=08 dsd_fifo.vhd && ghdl -e --std=08 dsd_fifo_tb && ghdl -r --std=08 dsd_fifo_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_fifo is
  generic (WIDTH : positive := 8; DEPTH : positive := 4);
  port (clk, rst : in std_logic;
        wr_en, rd_en : in std_logic;
        din   : in  std_logic_vector(WIDTH-1 downto 0);
        dout  : out std_logic_vector(WIDTH-1 downto 0);  -- word at the head (valid when not empty)
        full, empty : out std_logic;
        count : out natural range 0 to DEPTH);
end entity;

architecture rtl of dsd_fifo is
  type mem_t is array (0 to DEPTH-1) of std_logic_vector(WIDTH-1 downto 0);
  signal mem : mem_t := (others => (others => '0'));
  signal wp, rp : natural range 0 to DEPTH-1 := 0;
  signal n : natural range 0 to DEPTH := 0;
begin
  process (clk, rst)
    variable do_wr, do_rd : boolean;
  begin
    if rst = '1' then
      wp <= 0; rp <= 0; n <= 0;
    elsif rising_edge(clk) then
      do_wr := wr_en = '1' and n < DEPTH;
      do_rd := rd_en = '1' and n > 0;
      if do_wr then
        mem(wp) <= din;
        wp <= (wp + 1) mod DEPTH;                 -- pointers wrap around
      end if;
      if do_rd then
        rp <= (rp + 1) mod DEPTH;
      end if;
      if do_wr and not do_rd then n <= n + 1;
      elsif do_rd and not do_wr then n <= n - 1;
      end if;
    end if;
  end process;
  dout  <= mem(rp);
  full  <= '1' when n = DEPTH else '0';
  empty <= '1' when n = 0 else '0';
  count <= n;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_fifo_tb is
end entity;

architecture sim of dsd_fifo_tb is
  constant DEPTH : positive := 4;
  signal clk, rst, wr_en, rd_en, full, empty : std_logic := '0';
  signal din, dout : std_logic_vector(7 downto 0) := (others => '0');
  signal count : natural range 0 to DEPTH;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dsd_fifo generic map (8, DEPTH) port map (clk, rst, wr_en, rd_en, din, dout, full, empty, count);

  stim: process
    type q_t is array (0 to 255) of natural;
    variable q : q_t;                              -- model queue
    variable head, tail, qn, errors, next_val, popped : natural := 0;
    variable lfsr : std_logic_vector(7 downto 0) := x"5B";
    variable w, r : boolean;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    -- directed test: fill until full, then empty it
    print("fill: writing 1..5 into a 4-deep FIFO");
    for k in 1 to 5 loop
      wait until falling_edge(clk); din <= std_logic_vector(to_unsigned(k, 8)); wr_en <= '1';
      wait until rising_edge(clk); wait for 1 ns;
      print("  wrote " & integer'image(k) & ": count=" & integer'image(count) & " full=" & to_string(full));
    end loop;
    wait until falling_edge(clk); wr_en <= '0';
    if full /= '1' then errors := errors + 1; end if;
    print("drain:");
    for k in 1 to 4 loop
      wait for 1 ns;
      print("  read " & integer'image(to_integer(unsigned(dout))));
      if to_integer(unsigned(dout)) /= k then errors := errors + 1; report "FIFO order wrong" severity error; end if;
      rd_en <= '1'; wait until rising_edge(clk); wait until falling_edge(clk); rd_en <= '0';
    end loop;
    wait for 1 ns;
    print("  empty=" & to_string(empty) & " (value 5 was dropped because the FIFO was full)");
    if empty /= '1' then errors := errors + 1; end if;

    -- random traffic against the model
    for t in 1 to 500 loop
      wait until falling_edge(clk);
      lfsr := lfsr(6 downto 0) & (lfsr(7) xor lfsr(5) xor lfsr(4) xor lfsr(3));
      w := lfsr(0) = '1'; r := lfsr(1) = '1';
      wr_en <= '1' when w else '0'; rd_en <= '1' when r else '0';
      din <= std_logic_vector(to_unsigned(next_val mod 256, 8));
      wait for 1 ns;
      if (qn = 0) /= (empty = '1') or (qn = DEPTH) /= (full = '1') then
        errors := errors + 1; report "flag mismatch" severity error;
      end if;
      if qn > 0 and to_integer(unsigned(dout)) /= q(head) then
        errors := errors + 1; report "data mismatch" severity error;
      end if;
      -- update the model the way the hardware will at the next edge
      if r and qn > 0 then
        -- a write is accepted only if the FIFO was not full before this edge
        if w and qn < DEPTH then
          q(tail) := next_val mod 256; tail := (tail + 1) mod 256; qn := qn + 1; next_val := next_val + 1;
        end if;
        head := (head + 1) mod 256; qn := qn - 1; popped := popped + 1;
      elsif w and qn < DEPTH then
        q(tail) := next_val mod 256; tail := (tail + 1) mod 256; qn := qn + 1; next_val := next_val + 1;
      end if;
    end loop;
    print("random test: " & integer'image(popped) & " words passed through in order");
    if errors = 0 then print("PASS: FIFO verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
