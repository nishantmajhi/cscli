-- Course: CSC384 Computer Hardware Design
-- Unit 6: Dependability, Reliability and Availability; Parallelism and I/O:
-- Redundant Arrays of Inexpensive Disks (RAID 4/5 parity)
-- A parity unit for an array of 4 data disks plus 1 parity disk:
--   * full-stripe write: P = D0 xor D1 xor D2 xor D3
--   * small write (read-modify-write): P_new = P_old xor D_old xor D_new
--   * reconstruction: a failed disk's block = xor of all surviving blocks
-- The testbench builds an array of stripes, does small writes, "fails" a
-- disk and rebuilds every one of its blocks.
-- Run: ghdl -a --std=08 chd_raid_parity.vhd && ghdl -e --std=08 chd_raid_parity_tb
--      && ghdl -r --std=08 chd_raid_parity_tb

library ieee;
use ieee.std_logic_1164.all;

package chd_raid_parity_pkg is
  subtype block_t is std_logic_vector(31 downto 0);        -- one block per disk per stripe
  type stripe_t is array (0 to 4) of block_t;              -- disks 0..3 data, 4 parity
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.chd_raid_parity_pkg.all;

entity chd_raid_parity is
  port (stripe     : in  stripe_t;                 -- blocks as read from the disks
        failed     : in  natural range 0 to 5;     -- failed disk number, 5 = none
        d_old, d_new : in block_t;                 -- for a small write
        full_parity  : out block_t;                -- parity of the 4 data blocks
        small_parity : out block_t;                -- updated parity for a small write
        rebuilt      : out block_t);               -- contents of the failed disk
end entity;

architecture rtl of chd_raid_parity is
begin
  full_parity  <= stripe(0) xor stripe(1) xor stripe(2) xor stripe(3);
  small_parity <= stripe(4) xor d_old xor d_new;    -- needs only 2 reads, not 4

  process (stripe, failed)
    variable x : block_t;
  begin
    x := (others => '0');
    for d in 0 to 4 loop
      if d /= failed then x := x xor stripe(d); end if;   -- xor of the survivors
    end loop;
    rebuilt <= x;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use work.chd_raid_parity_pkg.all;

entity chd_raid_parity_tb is
end entity;

architecture sim of chd_raid_parity_tb is
  signal stripe : stripe_t := (others => (others => '0'));
  signal failed : natural range 0 to 5 := 5;
  signal d_old, d_new, fullp, smallp, rebuilt : block_t := (others => '0');
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
begin
  uut: entity work.chd_raid_parity port map (stripe, failed, d_old, d_new, fullp, smallp, rebuilt);

  stim: process
    type array_t is array (0 to 7) of stripe_t;       -- 8 stripes on 5 disks
    variable disks : array_t;
    variable lost : stripe_t;
    variable errors : natural := 0;
    variable lfsr : std_logic_vector(31 downto 0) := x"13579BDF";
    variable st, dk : natural;
  begin
    -- 1. full-stripe writes
    for s in 0 to 7 loop
      for d in 0 to 3 loop
        for k in 1 to 32 loop
          lfsr := lfsr(30 downto 0) & (lfsr(31) xor lfsr(21) xor lfsr(1) xor lfsr(0));
        end loop;
        disks(s)(d) := lfsr;
      end loop;
      stripe <= disks(s); wait for 1 ns;
      disks(s)(4) := fullp;
    end loop;
    print("stripe 0: D0=" & to_hstring(disks(0)(0)) & " D1=" & to_hstring(disks(0)(1)) & " D2=" &
          to_hstring(disks(0)(2)) & " D3=" & to_hstring(disks(0)(3)) & "  P=" & to_hstring(disks(0)(4)));

    -- 2. small writes: update one block, parity by read-modify-write
    for n in 0 to 9 loop
      st := (n * 3) mod 8; dk := n mod 4;
      stripe <= disks(st); d_old <= disks(st)(dk);
      d_new <= std_logic_vector(to_unsigned(n * 1111, 32)); wait for 1 ns;
      disks(st)(dk) := d_new; disks(st)(4) := smallp;
      stripe <= disks(st); wait for 1 ns;
      if fullp /= disks(st)(4) then errors := errors + 1; report "small-write parity wrong" severity error; end if;
    end loop;
    print("10 small writes done with 2 reads + 2 writes each; parity still consistent");

    -- 3. disk 2 fails: rebuild every block from the survivors
    for s in 0 to 7 loop
      lost := disks(s); lost(2) := (others => 'X');    -- contents unreadable
      stripe <= lost; failed <= 2; wait for 1 ns;
      if rebuilt /= disks(s)(2) then errors := errors + 1; report "rebuild failed" severity error; end if;
      if s = 0 then print("disk 2 failed; stripe 0 block rebuilt = " & to_hstring(rebuilt)); end if;
    end loop;
    -- a failed parity disk is rebuilt the same way
    stripe <= disks(5); failed <= 4; wait for 1 ns;
    if rebuilt /= disks(5)(4) then errors := errors + 1; end if;
    print("all 8 blocks of the failed disk reconstructed, parity disk also rebuildable");
    if errors = 0 then print("PASS: RAID parity generation, small write and reconstruction verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
