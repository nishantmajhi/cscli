-- Course: CSC116 Digital Logic
-- Unit 5: Combinational Logic with MSI and LSI - Binary Parallel Adder and Subtractor
-- 4-bit ripple-carry parallel adder/subtractor built from four full adders
-- (for-generate). M = 0 adds, M = 1 subtracts (B is XORed with M and M is the
-- carry-in, giving A + B' + 1). V flags signed overflow (C3 xor C4).
-- Run: ghdl -a --std=08 dl_parallel_adder_subtractor.vhd
--      && ghdl -e --std=08 dl_parallel_adder_subtractor_tb && ghdl -r --std=08 dl_parallel_adder_subtractor_tb

library ieee;
use ieee.std_logic_1164.all;

entity dl_pas_full_adder is
  port (a, b, cin : in std_logic; s, cout : out std_logic);
end entity;
architecture dataflow of dl_pas_full_adder is
begin
  s    <= a xor b xor cin;
  cout <= (a and b) or (cin and (a xor b));
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity dl_parallel_adder_subtractor is
  generic (N : positive := 4);
  port (a, b : in  std_logic_vector(N-1 downto 0);
        m    : in  std_logic;                       -- 0: add, 1: subtract
        s    : out std_logic_vector(N-1 downto 0);
        cout : out std_logic;                       -- carry out (no-borrow for subtract)
        v    : out std_logic);                      -- signed overflow
end entity;

architecture structural of dl_parallel_adder_subtractor is
  signal c  : std_logic_vector(N downto 0);         -- carry chain
  signal bx : std_logic_vector(N-1 downto 0);
begin
  c(0) <= m;
  stage: for i in 0 to N-1 generate
    bx(i) <= b(i) xor m;                            -- complement B when subtracting
    fa: entity work.dl_pas_full_adder port map (a(i), bx(i), c(i), s(i), c(i+1));
  end generate;
  cout <= c(N);
  v    <= c(N) xor c(N-1);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dl_parallel_adder_subtractor_tb is
end entity;

architecture sim of dl_parallel_adder_subtractor_tb is
  signal a, b, s : std_logic_vector(3 downto 0) := (others => '0');
  signal m, cout, v : std_logic := '0';
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.dl_parallel_adder_subtractor generic map (4) port map (a, b, m, s, cout, v);

  stim: process
    variable errors : natural := 0;
    variable exp_u : unsigned(4 downto 0);
    variable exp_s : integer;
    variable exp_v : std_logic;
  begin
    -- exhaustive check of all 2 x 16 x 16 cases
    for mode in 0 to 1 loop
      for i in 0 to 15 loop
        for j in 0 to 15 loop
          a <= std_logic_vector(to_unsigned(i, 4));
          b <= std_logic_vector(to_unsigned(j, 4));
          if mode = 0 then m <= '0'; else m <= '1'; end if;
          wait for 5 ns;
          if mode = 0 then
            exp_u := to_unsigned(i + j, 5);
            exp_s := to_integer(signed(a)) + to_integer(signed(b));
          else
            exp_u := to_unsigned(i + 16 - j, 5);      -- A + (2^4 - B)
            exp_s := to_integer(signed(a)) - to_integer(signed(b));
          end if;
          if exp_s > 7 or exp_s < -8 then exp_v := '1'; else exp_v := '0'; end if;
          if s /= std_logic_vector(exp_u(3 downto 0)) or cout /= exp_u(4) or v /= exp_v then
            errors := errors + 1;
            report "mismatch a=" & integer'image(i) & " b=" & integer'image(j) severity error;
          end if;
        end loop;
      end loop;
    end loop;

    -- a few printed examples
    print("  A    B   M |  S   Cout V | signed meaning");
    for k in 0 to 3 loop
      case k is
        when 0 => a <= "0101"; b <= "0011"; m <= '0';   --  5 + 3
        when 1 => a <= "0110"; b <= "0011"; m <= '0';   --  6 + 3 overflow
        when 2 => a <= "0101"; b <= "0111"; m <= '1';   --  5 - 7
        when others => a <= "1000"; b <= "0001"; m <= '1';  -- -8 - 1 overflow
      end case;
      wait for 5 ns;
      print(to_string(a) & " " & to_string(b) & " " & to_string(m) & " | " &
            to_string(s) & "  " & to_string(cout) & "   " & to_string(v) & " | " &
            integer'image(to_integer(signed(a))) & " op " & integer'image(to_integer(signed(b))) &
            " = " & integer'image(to_integer(signed(s))));
    end loop;
    if errors = 0 then print("PASS: 512 add/subtract cases verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
