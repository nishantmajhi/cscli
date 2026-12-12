-- Course: CSC213 Computer Architecture
-- Unit 9: Memory Organization - RAM and ROM Chips, Memory Address Map,
-- Memory Connection to CPU
-- Mano's 10-bit address map: four 128 x 8 RAM chips at 0000-01FF (address
-- lines 8-7 go to a 2x4 decoder that selects one chip, line 9 = 0) and one
-- 512 x 8 ROM at 0200-03FF (line 9 = 1). The ROM is preloaded; the RAMs are
-- written and read through the CPU's address and data buses.
-- Run: ghdl -a --std=08 ca_memory_address_map.vhd && ghdl -e --std=08 ca_memory_address_map_tb
--      && ghdl -r --std=08 ca_memory_address_map_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_memory_address_map is
  port (clk     : in  std_logic;
        addr    : in  std_logic_vector(9 downto 0);
        rd, wr  : in  std_logic;
        din     : in  std_logic_vector(7 downto 0);
        dout    : out std_logic_vector(7 downto 0);
        chip    : out string(1 to 4));              -- which chip answered (for display)
end entity;

architecture rtl of ca_memory_address_map is
  type ram_t is array (0 to 127) of std_logic_vector(7 downto 0);
  type ram_bank_t is array (0 to 3) of ram_t;
  type rom_t is array (0 to 511) of std_logic_vector(7 downto 0);
  function rom_init return rom_t is
    variable r : rom_t;
  begin
    for i in 0 to 511 loop
      r(i) := std_logic_vector(to_unsigned((i * 7) mod 256, 8));  -- sample contents
    end loop;
    return r;
  end function;
  constant ROM : rom_t := rom_init;
  signal rams : ram_bank_t := (others => (others => (others => '0')));
  signal cs : std_logic_vector(3 downto 0);          -- RAM chip selects from the decoder
  signal rom_sel : std_logic;
begin
  -- address decoding
  rom_sel <= addr(9);
  dec: for k in 0 to 3 generate
    cs(k) <= '1' when addr(9) = '0' and to_integer(unsigned(addr(8 downto 7))) = k else '0';
  end generate;

  process (clk)
  begin
    if rising_edge(clk) and wr = '1' then
      for k in 0 to 3 loop
        if cs(k) = '1' then rams(k)(to_integer(unsigned(addr(6 downto 0)))) <= din; end if;
      end loop;                                        -- writes to ROM are ignored
    end if;
  end process;

  process (all)
  begin
    dout <= (others => 'Z'); chip <= "none";
    if rd = '1' then
      if rom_sel = '1' then
        dout <= ROM(to_integer(unsigned(addr(8 downto 0)))); chip <= "ROM ";
      else
        for k in 0 to 3 loop
          if cs(k) = '1' then
            dout <= rams(k)(to_integer(unsigned(addr(6 downto 0))));
            chip <= "RAM" & character'val(character'pos('1') + k);
          end if;
        end loop;
      end if;
    end if;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_memory_address_map_tb is
end entity;

architecture sim of ca_memory_address_map_tb is
  signal clk, rd, wr : std_logic := '0';
  signal addr : std_logic_vector(9 downto 0) := (others => '0');
  signal din, dout : std_logic_vector(7 downto 0) := (others => '0');
  signal chip : string(1 to 4);
  signal done : boolean := false;
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  clk <= not clk after 5 ns when not done;
  uut: entity work.ca_memory_address_map port map (clk, addr, rd, wr, din, dout, chip);

  stim: process
    variable errors : natural := 0;
    type addr_list is array (natural range <>) of natural;
    constant PROBE : addr_list := (16#000#, 16#07F#, 16#080#, 16#100#, 16#1FF#, 16#200#, 16#3FF#);
  begin
    -- write a different value into every RAM location (0000-01FF)
    for a in 0 to 511 loop
      wait until falling_edge(clk);
      addr <= std_logic_vector(to_unsigned(a, 10)); din <= std_logic_vector(to_unsigned((a + 100) mod 256, 8));
      wr <= '1';
    end loop;
    wait until falling_edge(clk); wr <= '0'; rd <= '1';
    -- read the whole 1K address space back
    for a in 0 to 1023 loop
      addr <= std_logic_vector(to_unsigned(a, 10)); wait for 1 ns;
      if a < 512 and to_integer(unsigned(dout)) /= (a + 100) mod 256 then
        errors := errors + 1; report "RAM error" severity error;
      elsif a >= 512 and to_integer(unsigned(dout)) /= ((a - 512) * 7) mod 256 then
        errors := errors + 1; report "ROM error" severity error;
      end if;
    end loop;
    print("address (hex) | chip | data");
    for k in PROBE'range loop
      addr <= std_logic_vector(to_unsigned(PROBE(k), 10)); wait for 1 ns;
      print("    " & to_hstring(addr) & "       | " & chip & " | " & to_hstring(dout));
    end loop;
    if errors = 0 then print("PASS: memory address map (4 RAM chips + ROM) verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    done <= true; wait;
  end process;
end architecture;
