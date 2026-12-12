-- Course: CSC213 Computer Architecture
-- Unit 7: Computer Arithmetic - Addition and Subtraction with Signed-Magnitude Data
-- Mano's hardware algorithm: registers A (As, magnitude), B (Bs, magnitude),
-- E (carry) and AVF (overflow). For subtraction Bs is complemented. If the
-- signs are equal the magnitudes are added (E = 1 -> overflow); otherwise
-- A + B' + 1 is formed: E = 1 means A >= B, E = 0 means the result must be
-- 2's complemented and As complemented. A zero result gets a + sign.
-- Run: ghdl -a --std=08 ca_signed_magnitude_addsub.vhd && ghdl -e --std=08 ca_signed_magnitude_addsub_tb
--      && ghdl -r --std=08 ca_signed_magnitude_addsub_tb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ca_signed_magnitude_addsub is
  port (as_in, bs_in : in std_logic;               -- signs
        a_mag, b_mag : in unsigned(6 downto 0);    -- 7-bit magnitudes
        subtract     : in std_logic;
        rs           : out std_logic;
        r_mag        : out unsigned(6 downto 0);
        avf          : out std_logic);             -- overflow
end entity;

architecture behavioral of ca_signed_magnitude_addsub is
begin
  process (all)
    variable bs, as_v, e : std_logic;
    variable ea : unsigned(7 downto 0);             -- E & A
    variable a : unsigned(6 downto 0);
  begin
    bs := bs_in xor subtract;                      -- subtract: complement sign of B
    as_v := as_in;
    avf <= '0';
    if as_v = bs then
      ea := ('0' & a_mag) + ('0' & b_mag);         -- EA <- A + B
      e := ea(7); a := ea(6 downto 0);
      avf <= e;                                    -- AVF <- E
    else
      ea := ('0' & a_mag) + ('0' & not b_mag) + 1; -- EA <- A + B' + 1
      e := ea(7); a := ea(6 downto 0);
      if e = '0' then                              -- A < B
        a := (not a) + 1;                          -- A <- A' + 1
        as_v := not as_v;                          -- As <- As'
      end if;
      if a = 0 then as_v := '0'; end if;           -- +0
    end if;
    rs <= as_v; r_mag <= a;
  end process;
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity ca_signed_magnitude_addsub_tb is
end entity;

architecture sim of ca_signed_magnitude_addsub_tb is
  signal as_in, bs_in, sub, rs, avf : std_logic := '0';
  signal a_mag, b_mag, r_mag : unsigned(6 downto 0) := (others => '0');
  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;
  function sm(s : std_logic; m : unsigned) return integer is
  begin
    if s = '1' then return -to_integer(m); else return to_integer(m); end if;
  end function;
begin
  uut: entity work.ca_signed_magnitude_addsub port map (as_in, bs_in, a_mag, b_mag, sub, rs, r_mag, avf);

  stim: process
    variable errors : natural := 0;
    variable x, y, r : integer;
    procedure apply(xv, yv : integer; op : std_logic; show : boolean) is
    begin
      if xv < 0 then as_in <= '1'; else as_in <= '0'; end if;
      if yv < 0 then bs_in <= '1'; else bs_in <= '0'; end if;
      a_mag <= to_unsigned(abs xv, 7); b_mag <= to_unsigned(abs yv, 7); sub <= op;
      wait for 1 ns;
      if op = '1' then r := xv - yv; else r := xv + yv; end if;
      if show then
        if op = '1' then
          print("(" & integer'image(xv) & ") - (" & integer'image(yv) & ") = " & to_string(rs) & " " &
                to_string(r_mag) & " = " & integer'image(sm(rs, r_mag)) & "  AVF=" & to_string(avf));
        else
          print("(" & integer'image(xv) & ") + (" & integer'image(yv) & ") = " & to_string(rs) & " " &
                to_string(r_mag) & " = " & integer'image(sm(rs, r_mag)) & "  AVF=" & to_string(avf));
        end if;
      end if;
      if abs r > 127 then
        if avf /= '1' then errors := errors + 1; report "overflow missed" severity error; end if;
      elsif avf /= '0' or sm(rs, r_mag) /= r or (r = 0 and rs /= '0') then
        errors := errors + 1; report "signed-magnitude result wrong" severity error;
      end if;
    end procedure;
  begin
    apply(25, -40, '0', true);
    apply(-25, -40, '1', true);
    apply(100, 50, '0', true);
    apply(-60, 60, '0', true);
    apply(-90, 40, '1', true);
    for xv in -127 to 127 loop
      for yv in -127 to 127 loop
        if (xv mod 7 = 0) and (yv mod 3 = 0) then
          apply(xv, yv, '0', false); apply(xv, yv, '1', false);
        end if;
      end loop;
    end loop;
    if errors = 0 then print("PASS: signed-magnitude add/subtract verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
