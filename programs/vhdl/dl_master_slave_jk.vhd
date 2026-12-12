-- Course: CSC116 Digital Logic
-- Unit 6: Synchronous and Asynchronous Sequential Logic - Master-Slave Flip-Flop
-- Master-slave JK flip-flop made of two gated SR latches: the master follows
-- J/K while CLK = 1, the slave copies the master while CLK = 0, so the output
-- changes only on the falling edge (no race-around when J = K = 1).
-- Run: ghdl -a --std=08 dl_master_slave_jk.vhd && ghdl -e --std=08 dl_master_slave_jk_tb
--      && ghdl -r --std=08 dl_master_slave_jk_tb

library ieee;
use ieee.std_logic_1164.all;

-- level-sensitive gated SR latch (behavioural)
entity dl_ms_gated_sr is
  port (en, s, r : in std_logic; q, qn : out std_logic);
end entity;
architecture behavioral of dl_ms_gated_sr is
  signal qi : std_logic := '0';
begin
  process (en, s, r)
  begin
    if en = '1' then
      if s = '1' and r = '0' then qi <= '1';
      elsif r = '1' and s = '0' then qi <= '0';
      end if;
    end if;
  end process;
  q <= qi; qn <= not qi;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_master_slave_jk is
  port (clk, j, k : in std_logic; q, qn : out std_logic);
end entity;
architecture structural of dl_master_slave_jk is
  signal ym, ymn, qs, qsn, sm, rm, clk_n : std_logic;
begin
  -- feedback from the slave output steers the master (gives the toggle)
  sm <= j and qsn;
  rm <= k and qs;
  clk_n <= not clk;
  master: entity work.dl_ms_gated_sr port map (clk,   sm, rm,  ym, ymn);
  slave:  entity work.dl_ms_gated_sr port map (clk_n, ym, ymn, qs, qsn);
  q <= qs; qn <= qsn;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity dl_master_slave_jk_tb is
end entity;

architecture sim of dl_master_slave_jk_tb is
  signal clk, j, k : std_logic := '0';
  signal q, qn : std_logic;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 10 ns when not done;
  uut: entity work.dl_master_slave_jk port map (clk, j, k, q, qn);

  stim: process
    type jk_arr is array (natural range <>) of std_logic_vector(1 downto 0);
    constant SEQ : jk_arr := ("10", "00", "01", "11", "11", "11", "10", "01");
    variable errors : natural := 0;
    variable model, qbefore : std_logic := '0';
  begin
    wait until falling_edge(clk);
    for n in SEQ'range loop
      wait for 2 ns;
      j <= SEQ(n)(1); k <= SEQ(n)(0);     -- inputs set while CLK = 0
      wait until rising_edge(clk);        -- master samples during CLK = 1
      qbefore := q;
      wait for 5 ns;
      if q /= qbefore then
        errors := errors + 1; report "output changed while CLK = 1" severity error;
      end if;
      wait until falling_edge(clk); wait for 1 ns;   -- slave updates on the falling edge
      case SEQ(n) is
        when "10" => model := '1';
        when "01" => model := '0';
        when "11" => model := not model;
        when others => null;
      end case;
      print("J=" & to_string(SEQ(n)(1)) & " K=" & to_string(SEQ(n)(0)) &
            "  Q before=" & to_string(qbefore) & "  Q after falling edge=" & to_string(q));
      if q /= model or qn /= not model then
        errors := errors + 1; report "master-slave JK wrong" severity error;
      end if;
    end loop;
    if errors = 0 then print("PASS: master-slave JK flip-flop verified (changes only on falling edge)");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true;
    wait;
  end process;
end architecture;
