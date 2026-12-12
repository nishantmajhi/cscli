-- Course: CSC384 Computer Hardware Design
-- Unit 6: Dependability - error detection and correction for memory (ECC)
-- Hamming SEC-DED code for 8 data bits: 4 check bits at positions 1, 2, 4, 8
-- of a 12-bit word plus an overall parity bit (13 bits). The decoder
-- computes the syndrome: syndrome = position of a single flipped bit, which
-- is corrected; a non-zero syndrome with correct overall parity means a
-- double error, which is detected but not corrected.
-- Run: ghdl -a --std=08 chd_hamming_ecc.vhd && ghdl -e --std=08 chd_hamming_ecc_tb && ghdl -r --std=08 chd_hamming_ecc_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_hamming_encoder is
  port (data : in std_logic_vector(7 downto 0);
        code : out std_logic_vector(12 downto 0));     -- bit 0 = overall parity, 1..12 Hamming
end entity;
architecture rtl of chd_hamming_encoder is
begin
  process (data)
    variable c : std_logic_vector(12 downto 0);
    variable k : natural;
    variable p : std_logic;
  begin
    c := (others => '0');
    -- data bits go to the non-power-of-two positions 3,5,6,7,9,10,11,12
    k := 0;
    for pos in 1 to 12 loop
      if pos /= 1 and pos /= 2 and pos /= 4 and pos /= 8 then
        c(pos) := data(k); k := k + 1;
      end if;
    end loop;
    -- check bit at position 2^j covers every position with bit j set
    for j in 0 to 3 loop
      p := '0';
      for pos in 1 to 12 loop
        if (pos / 2**j) mod 2 = 1 and pos /= 2**j then p := p xor c(pos); end if;
      end loop;
      c(2**j) := p;
    end loop;
    -- overall parity over bits 1..12 (makes the 13-bit word even)
    p := '0';
    for pos in 1 to 12 loop p := p xor c(pos); end loop;
    c(0) := p;
    code <= c;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chd_hamming_ecc is                                -- the decoder
  port (code      : in  std_logic_vector(12 downto 0);
        data      : out std_logic_vector(7 downto 0);
        syndrome  : out natural range 0 to 15;
        corrected : out std_logic;                       -- a single error was fixed
        double_err: out std_logic);                      -- uncorrectable double error
end entity;
architecture rtl of chd_hamming_ecc is
begin
  process (code)
    variable s : natural;
    variable overall : std_logic;
    variable c : std_logic_vector(12 downto 0);
    variable k : natural;
    variable p : std_logic;
  begin
    c := code;
    s := 0;
    for j in 0 to 3 loop
      p := '0';
      for pos in 1 to 12 loop
        if (pos / 2**j) mod 2 = 1 then p := p xor c(pos); end if;   -- includes the check bit
      end loop;
      if p = '1' then s := s + 2**j; end if;
    end loop;
    overall := '0';
    for pos in 0 to 12 loop overall := overall xor c(pos); end loop;

    corrected <= '0'; double_err <= '0';
    if s /= 0 and overall = '1' then          -- single error at position s
      if s <= 12 then c(s) := not c(s); end if;
      corrected <= '1';
    elsif s = 0 and overall = '1' then        -- the overall parity bit itself flipped
      corrected <= '1';
    elsif s /= 0 and overall = '0' then       -- two errors: detect only
      double_err <= '1';
    end if;
    k := 0;
    for pos in 1 to 12 loop
      if pos /= 1 and pos /= 2 and pos /= 4 and pos /= 8 then
        data(k) <= c(pos); k := k + 1;
      end if;
    end loop;
    syndrome <= s;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity chd_hamming_ecc_tb is
end entity;

architecture sim of chd_hamming_ecc_tb is
  signal data_in, data_out : std_logic_vector(7 downto 0) := (others => '0');
  signal code, rx : std_logic_vector(12 downto 0) := (others => '0');
  signal syn : natural range 0 to 15;
  signal corr, dbl : std_logic;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  enc: entity work.chd_hamming_encoder port map (data_in, code);
  dec: entity work.chd_hamming_ecc port map (rx, data_out, syn, corr, dbl);

  stim: process
    variable errors, singles, doubles : natural := 0;
  begin
    data_in <= x"B5"; wait for 1 ns;
    rx <= code; wait for 1 ns;
    print("data B5 -> code word " & to_string(code) & " (bit 0 = overall parity)");
    rx <= code; rx(6) <= not code(6); wait for 1 ns;
    print("bit 6 flipped: syndrome = " & integer'image(syn) & ", corrected data = " & to_hstring(data_out) &
          ", corrected=" & to_string(corr));
    rx <= code; rx(3) <= not code(3); rx(10) <= not code(10); wait for 1 ns;
    print("bits 3 and 10 flipped: syndrome = " & integer'image(syn) & ", double error detected = " & to_string(dbl));

    for d in 0 to 255 loop
      data_in <= std_logic_vector(to_unsigned(d, 8)); wait for 1 ns;
      rx <= code; wait for 1 ns;                              -- no error
      if data_out /= data_in or corr /= '0' or dbl /= '0' then errors := errors + 1; end if;
      for i in 0 to 12 loop                                   -- every single-bit error
        rx <= code; rx(i) <= not code(i); wait for 1 ns;
        singles := singles + 1;
        if data_out /= data_in or corr /= '1' or dbl /= '0' then
          errors := errors + 1; report "single error not corrected" severity error;
        end if;
        for j in i + 1 to 12 loop                             -- every double-bit error
          rx <= code; rx(i) <= not code(i); rx(j) <= not code(j); wait for 1 ns;
          doubles := doubles + 1;
          if dbl /= '1' then errors := errors + 1; report "double error missed" severity error; end if;
        end loop;
      end loop;
    end loop;
    print(integer'image(singles) & " single errors corrected, " & integer'image(doubles) & " double errors detected");
    if errors = 0 then print("PASS: Hamming SEC-DED code verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
