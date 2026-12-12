-- Course: CSC116 Digital Logic
-- Unit 6: Synchronous and Asynchronous Sequential Logic - Flip-Flops, Triggering
-- Positive-edge-triggered SR, JK, D and T flip-flops with asynchronous
-- active-high reset, each written from its characteristic table. The
-- testbench applies every input combination on successive clock edges and
-- checks Q(t+1) against the characteristic equations:
--   SR: Q+ = S + R'Q (S.R = 0)  JK: Q+ = JQ' + K'Q  D: Q+ = D  T: Q+ = T xor Q
-- Run: ghdl -a --std=08 dl_flip_flops.vhd && ghdl -e --std=08 dl_flip_flops_tb
--      && ghdl -r --std=08 dl_flip_flops_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_sr_ff is
  port (clk, rst, s, r : in std_logic; q : out std_logic);
end entity;
architecture behavioral of dl_sr_ff is
  signal qi : std_logic := '0';
begin
  process (clk, rst)
  begin
    if rst = '1' then
      qi <= '0';
    elsif rising_edge(clk) then
      if s = '1' and r = '1' then
        qi <= 'X';                      -- forbidden combination
      elsif s = '1' then
        qi <= '1';
      elsif r = '1' then
        qi <= '0';
      end if;                           -- S=R=0: no change
    end if;
  end process;
  q <= qi;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_jk_ff is
  port (clk, rst, j, k : in std_logic; q, qn : out std_logic);
end entity;
architecture behavioral of dl_jk_ff is
  signal qi : std_logic := '0';
begin
  process (clk, rst)
    variable jk : std_logic_vector(1 downto 0);
  begin
    if rst = '1' then
      qi <= '0';
    elsif rising_edge(clk) then
      jk := j & k;
      case jk is
        when "00"   => null;            -- hold
        when "01"   => qi <= '0';       -- reset
        when "10"   => qi <= '1';       -- set
        when "11"   => qi <= not qi;    -- toggle
        when others => qi <= 'X';
      end case;
    end if;
  end process;
  q <= qi; qn <= not qi;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_d_ff is
  port (clk, rst, d : in std_logic; q : out std_logic);
end entity;
architecture behavioral of dl_d_ff is
begin
  process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then q <= d;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_t_ff is
  port (clk, rst, t : in std_logic; q : out std_logic);
end entity;
architecture behavioral of dl_t_ff is
  signal qi : std_logic := '0';
begin
  process (clk, rst)
  begin
    if rst = '1' then qi <= '0';
    elsif rising_edge(clk) then
      if t = '1' then qi <= not qi; end if;
    end if;
  end process;
  q <= qi;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

-- top level groups the four flip-flops sharing clock and reset
entity dl_flip_flops is
  port (clk, rst, s, r, j, k, d, t : in std_logic;
        q_sr, q_jk, q_d, q_t : out std_logic);
end entity;
architecture structural of dl_flip_flops is
begin
  u_sr: entity work.dl_sr_ff port map (clk, rst, s, r, q_sr);
  u_jk: entity work.dl_jk_ff port map (clk, rst, j, k, q_jk, open);
  u_d:  entity work.dl_d_ff  port map (clk, rst, d, q_d);
  u_t:  entity work.dl_t_ff  port map (clk, rst, t, q_t);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_flip_flops_tb is
end entity;

architecture sim of dl_flip_flops_tb is
  signal clk, rst : std_logic := '0';
  signal s, r, j, k, d, t : std_logic := '0';
  signal q_sr, q_jk, q_d, q_t : std_logic;
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.dl_flip_flops port map (clk, rst, s, r, j, k, d, t, q_sr, q_jk, q_d, q_t);

  stim: process
    variable errors : natural := 0;
    variable v : unsigned(1 downto 0);
    variable old_sr, old_jk, old_d, old_t, e_sr, e_jk : std_logic;
  begin
    rst <= '1'; wait for 12 ns; rst <= '0';
    print("in1 in2 | SR: Q->Q+ | JK: Q->Q+ | D(in1): Q->Q+ | T(in1): Q->Q+");
    -- run the input sequence twice so each combination is seen from Q=0 and Q=1
    for pass in 1 to 2 loop
      for i in 0 to 3 loop
        v := to_unsigned(i, 2);
        wait until falling_edge(clk);           -- change inputs away from the active edge
        s <= v(1); r <= v(0); j <= v(1); k <= v(0); d <= v(1); t <= v(1);
        if i = 3 then s <= '0'; r <= '0'; end if; -- avoid forbidden S=R=1
        old_sr := q_sr; old_jk := q_jk; old_d := q_d; old_t := q_t;
        wait until rising_edge(clk); wait for 1 ns;
        e_sr := s or (not r and old_sr);
        e_jk := (j and not old_jk) or (not k and old_jk);
        print(" " & to_string(v(1)) & "   " & to_string(v(0)) & "  |   " & to_string(old_sr) & "->" &
              to_string(q_sr) & "    |   " & to_string(old_jk) & "->" & to_string(q_jk) & "    |     " &
              to_string(old_d) & "->" & to_string(q_d) & "      |     " & to_string(old_t) & "->" & to_string(q_t));
        if q_sr /= e_sr or q_jk /= e_jk or q_d /= d or q_t /= (t xor old_t) then
          errors := errors + 1; report "flip-flop characteristic equation violated" severity error;
        end if;
      end loop;
    end loop;
    -- asynchronous reset acts immediately, without a clock edge
    wait until falling_edge(clk); d <= '1'; wait until rising_edge(clk); wait for 1 ns;
    rst <= '1'; wait for 1 ns;
    if q_d /= '0' then errors := errors + 1; report "async reset failed" severity error; end if;
    print("asynchronous reset: D flip-flop Q = " & to_string(q_d) & " (cleared without a clock edge)");
    if errors = 0 then print("PASS: SR, JK, D and T flip-flops verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true;
    wait;
  end process;
end architecture;
