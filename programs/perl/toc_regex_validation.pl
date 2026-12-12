#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Regular Languages and their applications - input validation
# Uses Perl regular expressions to recognise identifiers, integers, real
# numbers, e-mail addresses, dates, Nepali mobile numbers and IPv4 addresses.
# Run: perl -w toc_regex_validation.pl
use strict;
use warnings;

my %patterns = (
    '1 identifier'  => qr/^[A-Za-z_][A-Za-z0-9_]*$/,
    '2 integer'     => qr/^[+-]?\d+$/,
    '3 real number' => qr/^[+-]?(?:\d+\.\d*|\.\d+|\d+)(?:[eE][+-]?\d+)?$/,
    '4 email'       => qr/^[\w.+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$/,
    '5 date (YYYY-MM-DD)' => qr/^(\d{4})-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$/,
    '6 mobile (NP)' => qr/^(?:\+977-?)?9[78]\d{8}$/,
    '7 IPv4'        => qr/^(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)$/,
);

my %tests = (
    '1 identifier'  => ['count', '_tmp1', 'x', '2abc', 'my-var', 'total_sum'],
    '2 integer'     => ['42', '-17', '+0', '3.0', '12a', ''],
    '3 real number' => ['3.14', '-0.5', '.5', '6.02e23', '1e-9', '1.2.3', 'e5'],
    '4 email'       => ['ram@tu.edu.np', 'a.b+c@mail.com', 'no-at.com', 'x@y', '@gmail.com'],
    '5 date (YYYY-MM-DD)' => ['2079-04-15', '2024-13-01', '2024-02-30', '1999-12-31', '24-1-1'],
    '6 mobile (NP)' => ['9841234567', '+977-9801234567', '9612345678', '98412345'],
    '7 IPv4'        => ['192.168.1.1', '255.255.255.255', '256.1.1.1', '10.0.0'],
);

for my $kind (sort keys %patterns) {
    print "\u$kind:  /", $patterns{$kind} =~ s/^\(\?\^:(.*)\)$/$1/r, "/\n";
    for my $s (@{ $tests{$kind} }) {
        my @cap = $s =~ $patterns{$kind};    # list context: captures (or 1)
        my $ok = @cap;
        my $note = '';
        # Regular expressions check FORM only; e.g. 2024-02-30 matches the
        # date pattern even though February has no 30th (a semantic check).
        if ($ok && $kind =~ /date/) {
            my ($y, $m, $d) = @cap;
            my @days = (31, ($y % 4 == 0 && $y % 100 != 0) || $y % 400 == 0 ? 29 : 28,
                        31, 30, 31, 30, 31, 31, 30, 31, 30, 31);
            $note = $d > $days[$m - 1] ? '  (but not a real calendar date)' : '';
        }
        printf "    %-18s %s%s\n", "'$s'", $ok ? 'valid' : 'invalid', $note;
    }
    print "\n";
}
