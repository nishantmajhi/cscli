-- Course: CSC213 Computer Architecture
-- Unit 9: Associative Memory - Hardware Organization, Match Logic, Read, Write
-- Content-addressable memory of 8 words x 8 bits. Argument register A and key
-- register K: word i matches when every bit j with Kj = 1 equals Aj
--   Mi = AND over j of (Aj Fij + Aj' Fij' + Kj')
-- The match register M holds one bit per word; a read outputs the first
-- matching word; a write stores into the first empty (tag = 0) word.
-- Run: ghdl -a --std=08 ca_associative_memory.vhd && ghdl -e --std=08 ca_associative_memory_tb
--      && ghdl -r --std=08 ca_associative_memory_tb

library ieee;
use ieee.std_logic_1164.all;

entity ca_associative_memory is
  port (clk     : in  std_logic;
        arg     : in  std_logic_vector(7 downto 0);   -- argument register A
        key     : in  std_logic_vector(7 downto 0);   -- key (mask) register K
        wr      : in  std_logic;                      -- write A into the first empty word
        match   : out std_logic_vector(0 to 7);       -- match register M
        rdata   : out std_logic_vector(7 downto 0);   -- first matching word
        found   : out std_logic);
end entity;

architecture rtl of ca_associative_memory is
  type cam_t is array (0 to 7) of std_logic_vector(7 downto 0);
  signal f : cam_t := (others => (others => '0'));
  signal tag : std_logic_vector(0 to 7) := (others => '0');   -- 1 = word in use
  signal m : std_logic_vector(0 to 7);
begin
  -- match logic, one cell per bit
  cells: for i in 0 to 7 generate
    process (arg, key, f, tag)
      variable mi : std_logic;
    begin
      mi := tag(i);                                  -- empty words never match
      for j in 0 to 7 loop
        mi := mi and ((arg(j) and f(i)(j)) or (not arg(j) and not f(i)(j)) or not key(j));
      end loop;
      m(i) <= mi;
    end process;
  end generate;
  match <= m;

  -- read: output the first matching word
  process (m, f)
  begin
    rdata <= (others => '0'); found <= '0';
    for i in 7 downto 0 loop
      if m(i) = '1' then rdata <= f(i); found <= '1'; end if;
    end loop;
  end process;

  -- write: store A in the first unused word
  process (clk)
  begin
    if rising_edge(clk) and wr = '1' then
      for i in 0 to 7 loop
        if tag(i) = '0' then
          f(i) <= arg; tag(i) <= '1';
          exit;
        end if;
      end loop;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity ca_associative_memory_tb is
end entity;

architecture sim of ca_associative_memory_tb is
  signal clk, wr, found : std_logic := '0';
  signal arg, key, rdata : std_logic_vector(7 downto 0) := (others => '0');
  signal match : std_logic_vector(0 to 7);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_associative_memory port map (clk, arg, key, wr, match, rdata, found);

  stim: process
    type words_t is array (natural range <>) of std_logic_vector(7 downto 0);
    constant WORDS : words_t := ("10011100", "10110001", "01011100", "10010000", "11111100");
    variable errors : natural := 0;
    procedure search(a, k : std_logic_vector(7 downto 0); exp_m : std_logic_vector(0 to 7)) is
    begin
      arg <= a; key <= k; wait for 1 ns;
      print("A=" & to_string(a) & " K=" & to_string(k) & " -> M=" & to_string(match) &
            "  first match=" & to_string(rdata) & " found=" & to_string(found));
      if match /= exp_m then errors := errors + 1; report "match logic wrong" severity error; end if;
    end procedure;
  begin
    for i in WORDS'range loop
      wait until falling_edge(clk); arg <= WORDS(i); wr <= '1';
    end loop;
    wait until falling_edge(clk); wr <= '0';
    print("stored words 0..4: 10011100 10110001 01011100 10010000 11111100");
    -- Mano's example: A = 101 111100, K = 111 000000 -> compare the 3 leftmost bits
    search("10111100", "11100000", "01000000");
    search("00011100", "00011111", "10101000");   -- low 5 bits = 11100
    search("11111111", "00000000", "11111000");   -- K = 0: every used word matches
    search("10010000", "11111111", "00010000");   -- exact match
    search("00000001", "00001111", "01000000");
    search("01100110", "11111111", "00000000");   -- no match
    if found /= '0' then errors := errors + 1; end if;
    if errors = 0 then print("PASS: associative memory match logic verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
