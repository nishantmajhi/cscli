-- Course: CSC417 Digital System Design
-- Unit 8: Design for Testability - Built-In Self-Test (BIST)
-- A 4-bit maximal-length LFSR (x^4 + x^3 + 1) generates pseudo-random test
-- patterns for a circuit under test (a 2-bit multiplier); a 4-bit MISR
-- (multiple-input signature register) compresses the responses into one
-- signature. The golden signature from the fault-free circuit is compared
-- with the signature of a circuit containing an injected stuck-at fault.
-- Note: a short MISR can alias. With a stuck-at-0 on product bit 1 instead,
-- the faulty signature equals the golden one (try it on the FAULT line).
-- Run: ghdl -a --std=08 dsd_lfsr_bist.vhd && ghdl -e --std=08 dsd_lfsr_bist_tb
--      && ghdl -r --std=08 dsd_lfsr_bist_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dsd_lfsr_bist is
  generic (FAULT : boolean := false);           -- inject a stuck-at-1 on product bit 0
  port (clk, rst : in std_logic;
        run      : in std_logic;
        pattern  : out std_logic_vector(3 downto 0);
        response : out std_logic_vector(3 downto 0);
        signature: out std_logic_vector(3 downto 0));
end entity;

architecture rtl of dsd_lfsr_bist is
  signal lfsr : std_logic_vector(3 downto 0) := "0001";   -- must not start at 0000
  signal misr : std_logic_vector(3 downto 0) := "0000";
  signal p    : std_logic_vector(3 downto 0);
begin
  -- circuit under test: 2-bit x 2-bit multiplier
  process (lfsr)
    variable prod : unsigned(3 downto 0);
  begin
    prod := unsigned(lfsr(3 downto 2)) * unsigned(lfsr(1 downto 0));
    p <= std_logic_vector(prod);
    if FAULT then p(0) <= '1'; end if;                    -- injected fault
  end process;

  process (clk, rst)
  begin
    if rst = '1' then
      lfsr <= "0001"; misr <= "0000";
    elsif rising_edge(clk) and run = '1' then
      -- LFSR: shift left, feedback = bit3 xor bit2 (taps for x^4 + x^3 + 1)
      lfsr <= lfsr(2 downto 0) & (lfsr(3) xor lfsr(2));
      -- MISR: same shift/feedback, with the response XORed into every stage
      misr <= (misr(2 downto 0) & (misr(3) xor misr(2))) xor p;
    end if;
  end process;
  pattern <= lfsr; response <= p; signature <= misr;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dsd_lfsr_bist_tb is
end entity;

architecture sim of dsd_lfsr_bist_tb is
  signal clk, rst, run : std_logic := '0';
  signal pat_g, resp_g, sig_g, pat_f, resp_f, sig_f : std_logic_vector(3 downto 0);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  good:   entity work.dsd_lfsr_bist generic map (false) port map (clk, rst, run, pat_g, resp_g, sig_g);
  faulty: entity work.dsd_lfsr_bist generic map (true)  port map (clk, rst, run, pat_f, resp_f, sig_f);

  stim: process
    variable errors : natural := 0;
    variable seen : std_logic_vector(0 to 15) := (others => '0');
    variable idx : natural;
  begin
    rst <= '1'; wait for 2 ns; rst <= '0';
    wait until falling_edge(clk); run <= '1';
    print("step pattern | good resp  faulty resp");
    for n in 1 to 15 loop                       -- maximal length: 2^4 - 1 patterns
      idx := 0;
      for k in 3 downto 0 loop
        idx := idx * 2; if pat_g(k) = '1' then idx := idx + 1; end if;
      end loop;
      if seen(idx) = '1' then errors := errors + 1; report "pattern repeated early" severity error; end if;
      seen(idx) := '1';
      print(" " & integer'image(n) & HT & to_string(pat_g) & " | " & to_string(resp_g) & "       " & to_string(resp_f));
      wait until falling_edge(clk);
    end loop;
    run <= '0';
    print("15 distinct non-zero patterns generated (maximal-length LFSR)");
    print("golden signature = " & to_string(sig_g) & ", faulty circuit signature = " & to_string(sig_f));
    if seen(0) = '1' or seen(1 to 15) /= "111111111111111" then errors := errors + 1; end if;
    if sig_g = sig_f then errors := errors + 1; report "fault not detected by BIST" severity error; end if;
    if errors = 0 then print("PASS: BIST detects the injected fault (signatures differ)");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
