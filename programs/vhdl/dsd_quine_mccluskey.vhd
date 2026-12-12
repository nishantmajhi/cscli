-- Course: CSC417 Digital System Design
-- Unit 4: Quine-McCluskey Method - Minimization of Boolean Expressions
-- The testbench runs the Quine-McCluskey tabulation method (written as VHDL
-- procedures) on F(A,B,C,D) = sum m(0,1,2,5,6,7,8,9,10,14): it combines
-- implicants differing in one bit, collects the prime implicants, finds the
-- essential primes from the prime implicant chart and covers what is left.
-- The design entity is the resulting minimal circuit F = B'C' + CD' + A'BD,
-- and the testbench checks both the circuit and the computed cover against
-- the minterm list.
-- Run: ghdl -a --std=08 dsd_quine_mccluskey.vhd && ghdl -e --std=08 dsd_quine_mccluskey_tb
--      && ghdl -r --std=08 dsd_quine_mccluskey_tb

library ieee;
use ieee.std_logic_1164.all;

entity dsd_quine_mccluskey is
  port (a, b, c, d : in std_logic; f : out std_logic);
end entity;

architecture minimal of dsd_quine_mccluskey is
begin
  f <= (not b and not c) or (c and not d) or (not a and b and d);
end architecture;

-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity dsd_quine_mccluskey_tb is
end entity;

architecture sim of dsd_quine_mccluskey_tb is
  constant NV : positive := 4;                       -- number of variables
  subtype imp_t is string(1 to NV);                  -- implicant such as "0-10"
  type imp_list is array (1 to 64) of imp_t;
  type int_list is array (natural range <>) of natural;
  constant MINTERMS : int_list := (0, 1, 2, 5, 6, 7, 8, 9, 10, 14);
  constant VARS : string(1 to NV) := "ABCD";

  signal a, b, c, d, f : std_logic := '0';

  procedure print(msg : string) is
    variable l : line;
  begin
    write(l, msg); writeline(output, l);
  end procedure;

  function to_imp(m : natural) return imp_t is
    variable r : imp_t;
    variable u : unsigned(NV-1 downto 0) := to_unsigned(m, NV);
  begin
    for i in 1 to NV loop
      if u(NV - i) = '1' then r(i) := '1'; else r(i) := '0'; end if;
    end loop;
    return r;
  end function;

  -- does implicant p cover minterm m?
  function covers(p : imp_t; m : natural) return boolean is
    constant t : imp_t := to_imp(m);
  begin
    for i in 1 to NV loop
      if p(i) /= '-' and p(i) /= t(i) then return false; end if;
    end loop;
    return true;
  end function;

  -- product term in letters, e.g. "0-10" -> "A'CD'"
  function term_name(p : imp_t) return string is
    variable l : line;
  begin
    for i in 1 to NV loop
      if p(i) = '1' then write(l, VARS(i));
      elsif p(i) = '0' then write(l, VARS(i) & ''');
      end if;
    end loop;
    if l = null then return "1"; end if;
    return l.all;
  end function;
begin
  uut: entity work.dsd_quine_mccluskey port map (a, b, c, d, f);

  stim: process
    variable cur, nxt, primes : imp_list;
    variable ncur, nnxt, nprime : natural := 0;
    variable used : boolean_vector(1 to 64);
    variable diff, pos : natural;
    variable comb : imp_t;
    variable dup : boolean;
    variable chosen : boolean_vector(1 to 64) := (others => false);
    variable covered : boolean_vector(MINTERMS'range) := (others => false);
    variable cnt, last, best, best_n, n, errors, pass : natural := 0;
    variable l : line;
    variable fv : boolean;
    variable v : unsigned(3 downto 0);
  begin
    -- step 1: list the minterms
    for k in MINTERMS'range loop
      ncur := ncur + 1; cur(ncur) := to_imp(MINTERMS(k));
    end loop;

    -- step 2: repeatedly combine pairs that differ in exactly one position
    while ncur > 0 loop
      pass := pass + 1;
      used := (others => false); nnxt := 0;
      for i in 1 to ncur loop
        for j in i + 1 to ncur loop
          diff := 0; pos := 0;
          for k in 1 to NV loop
            if cur(i)(k) /= cur(j)(k) then
              diff := diff + 1; pos := k;
              if cur(i)(k) = '-' or cur(j)(k) = '-' then diff := 99; end if;  -- dashes must line up
            end if;
          end loop;
          if diff = 1 then
            comb := cur(i); comb(pos) := '-';
            used(i) := true; used(j) := true;
            dup := false;
            for k in 1 to nnxt loop
              if nxt(k) = comb then dup := true; end if;
            end loop;
            if not dup then nnxt := nnxt + 1; nxt(nnxt) := comb; end if;
          end if;
        end loop;
      end loop;
      -- anything that could not be combined is a prime implicant
      write(l, "pass " & integer'image(pass) & ": ");
      for i in 1 to ncur loop
        write(l, cur(i) & " ");
        if not used(i) then nprime := nprime + 1; primes(nprime) := cur(i); end if;
      end loop;
      writeline(output, l);
      cur := nxt; ncur := nnxt;
    end loop;

    write(l, string'("prime implicants: "));
    for p in 1 to nprime loop
      write(l, primes(p) & "=" & term_name(primes(p)) & "  ");
    end loop;
    writeline(output, l);

    -- step 3: essential prime implicants (only prime covering some minterm)
    for k in MINTERMS'range loop
      cnt := 0;
      for p in 1 to nprime loop
        if covers(primes(p), MINTERMS(k)) then cnt := cnt + 1; last := p; end if;
      end loop;
      if cnt = 1 then chosen(last) := true; end if;
    end loop;
    write(l, string'("essential primes: "));
    for p in 1 to nprime loop
      if chosen(p) then write(l, term_name(primes(p)) & " "); end if;
    end loop;
    writeline(output, l);

    -- step 4: cover remaining minterms greedily (prime covering most of them)
    loop
      for k in MINTERMS'range loop
        covered(k) := false;
        for p in 1 to nprime loop
          if chosen(p) and covers(primes(p), MINTERMS(k)) then covered(k) := true; end if;
        end loop;
      end loop;
      best := 0; best_n := 0;
      for p in 1 to nprime loop
        n := 0;
        if not chosen(p) then
          for k in MINTERMS'range loop
            if not covered(k) and covers(primes(p), MINTERMS(k)) then n := n + 1; end if;
          end loop;
        end if;
        if n > best_n then best := p; best_n := n; end if;
      end loop;
      exit when best = 0;
      chosen(best) := true;
    end loop;

    write(l, string'("minimal cover: F = "));
    n := 0;
    for p in 1 to nprime loop
      if chosen(p) then
        if n > 0 then write(l, string'(" + ")); end if;
        write(l, term_name(primes(p))); n := n + 1;
      end if;
    end loop;
    writeline(output, l);

    -- step 5: verify the cover and the hardware against the minterm list
    for i in 0 to 15 loop
      fv := false;
      for p in 1 to nprime loop
        if chosen(p) and covers(primes(p), i) then fv := true; end if;
      end loop;
      dup := false;
      for k in MINTERMS'range loop
        if MINTERMS(k) = i then dup := true; end if;   -- dup = "i is a minterm"
      end loop;
      v := to_unsigned(i, 4);
      a <= v(3); b <= v(2); c <= v(1); d <= v(0); wait for 1 ns;
      if fv /= dup or (f = '1') /= dup then
        errors := errors + 1; report "cover or circuit wrong at m" & integer'image(i) severity error;
      end if;
    end loop;
    print("circuit F = B'C' + CD' + A'BD checked for all 16 inputs");
    if errors = 0 then print("PASS: Quine-McCluskey minimization verified");
    else print("FAIL: " & integer'image(errors) & " errors"); end if;
    wait;
  end process;
end architecture;
