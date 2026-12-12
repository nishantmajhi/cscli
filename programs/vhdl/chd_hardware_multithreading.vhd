-- Course: CSC384 Computer Hardware Design
-- Unit 7: Hardware Multithreading (fine-grained)
-- A tiny accumulator processor with a 2-stage pipeline (fetch, execute)
-- holding TWO hardware threads: each thread has its own PC, accumulator and
-- counter register (replicated state); the instruction memory and the
-- execute unit are shared. Fine-grained multithreading switches thread
-- every cycle (round robin, skipping halted threads), so a taken branch in
-- one thread never stalls the pipeline: the other thread's instruction
-- fills the slot. Run with MT = false, the single thread must flush after
-- each taken branch. Thread 0 sums 1..5, thread 1 computes 5!.
-- ISA: 0 LDA imm | 1 LDC imm | 2 ADDC (A+=C) | 3 MULC (A*=C) | 4 DJNZ addr | 5 HALT
-- Run: ghdl -a --std=08 chd_hardware_multithreading.vhd && ghdl -e --std=08 chd_hardware_multithreading_tb
--      && ghdl -r --std=08 chd_hardware_multithreading_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_hardware_multithreading is
  generic (MT : boolean := true);               -- false: run thread 0 alone
  port (clk, rst : in std_logic;
        acc0, acc1 : out integer;
        halted   : out std_logic;
        issue_thread : out integer);            -- thread whose instruction executes (-1 = bubble)
end entity;

architecture rtl of chd_hardware_multithreading is
  type instr_t is record op : natural range 0 to 7; arg : natural range 0 to 255; end record;
  type imem_t is array (0 to 31) of instr_t;
  constant IMEM : imem_t := (
    -- thread 0 at address 0: A = 1 + 2 + 3 + 4 + 5
    0 => (0, 0), 1 => (1, 5), 2 => (2, 0), 3 => (4, 2), 4 => (5, 0),
    -- thread 1 at address 16: A = 5!
    16 => (0, 1), 17 => (1, 5), 18 => (3, 0), 19 => (4, 18), 20 => (5, 0),
    others => (5, 0));

  type int2 is array (0 to 1) of integer;
  type pc2 is array (0 to 1) of natural range 0 to 31;
  signal pc   : pc2 := (0, 16);
  signal acc, cnt : int2 := (0, 0);
  signal halt : std_logic_vector(0 to 1) := "00";
  signal fetch_t : natural range 0 to 1 := 0;     -- thread to fetch next
  -- fetch/execute pipeline register
  signal ex_valid : boolean := false;
  signal ex_t : natural range 0 to 1 := 0;
  signal ex_i : instr_t := (5, 0);
  signal ex_pc : natural range 0 to 31 := 0;
begin
  process (clk, rst)
    variable redirect : boolean;
    variable t, nt : natural range 0 to 1;
    variable c : integer;
  begin
    if rst = '1' then
      pc <= (0, 16); acc <= (0, 0); cnt <= (0, 0); ex_valid <= false; fetch_t <= 0;
      if MT then halt <= "00"; else halt <= "01"; end if;     -- single-thread mode: thread 1 off
    elsif rising_edge(clk) then
      ------------------------------------------ execute stage
      redirect := false;
      if ex_valid then
        t := ex_t;
        case ex_i.op is
          when 0 => acc(t) <= ex_i.arg;
          when 1 => cnt(t) <= ex_i.arg;
          when 2 => acc(t) <= acc(t) + cnt(t);
          when 3 => acc(t) <= acc(t) * cnt(t);
          when 4 =>
            c := cnt(t) - 1; cnt(t) <= c;
            if c /= 0 then pc(t) <= ex_i.arg; redirect := true; end if;   -- taken branch
          when others => halt(t) <= '1';
        end case;
      end if;

      ------------------------------------------ fetch stage
      -- a taken branch squashes a younger instruction of the SAME thread only
      t := fetch_t;
      if halt(t) = '1' or (ex_valid and ex_i.op = 5 and ex_t = t) then
        ex_valid <= false;
      elsif redirect and ex_t = t then
        ex_valid <= false;                     -- bubble: wrong-path instruction dropped
      else
        ex_valid <= true; ex_t <= t; ex_i <= IMEM(pc(t)); ex_pc <= pc(t);
        pc(t) <= pc(t) + 1;
      end if;
      -- choose the next thread (round robin over the threads still running)
      nt := 1 - t;
      if MT and halt(nt) = '0' then fetch_t <= nt; else fetch_t <= t; end if;
    end if;
  end process;

  acc0 <= acc(0); acc1 <= acc(1);
  halted <= '1' when halt = "11" else '0';
  issue_thread <= ex_t when ex_valid else -1;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity chd_hardware_multithreading_tb is
end entity;

architecture sim of chd_hardware_multithreading_tb is
  signal clk, rst : std_logic := '0';
  signal a0m, a1m, a0s, a1s, itm, its : integer;
  signal hm, hs : std_logic;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  mt: entity work.chd_hardware_multithreading generic map (true)  port map (clk, rst, a0m, a1m, hm, itm);
  st: entity work.chd_hardware_multithreading generic map (false) port map (clk, rst, a0s, a1s, hs, its);

  stim: process
    variable errors, cyc_m, cyc_s, bub_m, bub_s, cyc : natural := 0;
    variable lm, ls : line;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    write(lm, string'("multithreaded issue:  "));
    write(ls, string'("single-thread issue:  "));
    while (hm = '0' or hs = '0') and cyc < 100 loop
      wait until rising_edge(clk); wait for 1 ns; cyc := cyc + 1;
      if hm = '0' then
        cyc_m := cyc;
        if itm < 0 then write(lm, string'("-")); bub_m := bub_m + 1; else write(lm, integer'image(itm)); end if;
      end if;
      if hs = '0' then
        cyc_s := cyc;
        if its < 0 then write(ls, string'("-")); bub_s := bub_s + 1; else write(ls, integer'image(its)); end if;
      end if;
    end loop;
    writeline(output, lm); writeline(output, ls);
    print("(digit = thread whose instruction executes, - = bubble)");
    print("2 threads: thread0 A=" & integer'image(a0m) & " (1+..+5), thread1 A=" & integer'image(a1m) &
          " (5!) in " & integer'image(cyc_m) & " cycles, bubbles " & integer'image(bub_m));
    print("1 thread : thread0 A=" & integer'image(a0s) & " in " & integer'image(cyc_s) &
          " cycles, bubbles " & integer'image(bub_s));
    if a0m /= 15 or a1m /= 120 or a0s /= 15 then errors := errors + 1; report "wrong results" severity error; end if;
    if bub_s <= bub_m then errors := errors + 1; report "multithreading should hide branch bubbles" severity error; end if;
    if errors = 0 then print("PASS: fine-grained multithreading hides the branch bubbles");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
