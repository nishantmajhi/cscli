#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 6: Encoding of Turing Machines, enumerating binary strings, Universal TM
# Encodes a TM over {0,1} as a binary code: each transition
# delta(q_i, X_j) = (q_k, X_l, D_m) becomes 0^i 1 0^j 1 0^k 1 0^l 1 0^m and
# transitions are separated by 11. A "universal" simulator then takes
# <M> 111 w, DECODES the machine from the bits only, and runs it on w.
# Also shows the canonical enumeration of binary strings w1, w2, w3, ...
# Run: perl -w toc_universal_turing_machine.pl
use strict;
use warnings;

# Conventions: q1 = start, q2 = the only accepting state;
# X1 = 0, X2 = 1, X3 = blank; D1 = L, D2 = R.
my @sym = (undef, '0', '1', 'B');
my @dir = (undef, 'L', 'R');

# Example M: accepts binary strings that contain at least one 1
# (scan right over 0s; on 1 accept; on blank halt without accepting).
my @M = ([1, 1, 1, 1, 2],     # delta(q1, 0) = (q1, 0, R)
         [1, 2, 2, 2, 2]);    # delta(q1, 1) = (q2, 1, R)

sub encode { return join '11', map { join '1', map { '0' x $_ } @$_ } @_ }
my $code = encode(@M);
print "Transitions of M:\n";
printf "  delta(q%d, %s) = (q%d, %s, %s)\n", $_->[0], $sym[ $_->[1] ], $_->[2], $sym[ $_->[3] ], $dir[ $_->[4] ] for @M;
print "Code <M> = $code\n\n";

# Universal simulation: input is <M>111w
sub universal {
    my $tape = shift;
    my ($mcode, $w) = split /111/, $tape, 2;
    my %delta;
    for my $t (split /11/, $mcode) {
        my ($i, $j, $k, $l, $m) = map { length } split /1/, $t;
        $delta{"$i,$j"} = [$k, $l, $m];
    }
    my @t = map { $_ eq '0' ? 1 : 2 } split //, $w;
    my ($q, $h, $steps) = (1, 0, 0);
    while ($q != 2 && $steps++ < 1000) {
        my $x = $t[$h] // 3;
        my $r = $delta{"$q,$x"} or return 0;     # no move: halt, reject
        ($q, $t[$h]) = @$r[0, 1];
        $h += $r->[2] == 2 ? 1 : -1;
        return 0 if $h < 0;                      # fell off the left end
    }
    return $q == 2;
}
for my $w (qw(000 0010 1 0)) {
    printf "U(<M>111%s) : M %s %s\n", $w, universal("${code}111$w") ? 'accepts' : 'does not accept', $w;
}

# Enumeration of binary strings: w_i is the binary form of i without its leading 1.
print "\nCanonical ordering of binary strings (w_i = binary(i) minus leading 1):\n";
for my $i (1 .. 10) {
    my $w = substr(sprintf('%b', $i), 1);
    printf "  w%-2d = %s\n", $i, $w eq '' ? 'e' : $w;
}
my $index = oct('0b1' . $code);
print "\nThe code of M is the string w_i with i = ", ($index < 2**53 ? $index : 'a very large number'), ".\n";
print "Every TM is some w_i, so TMs can be listed M1, M2, ... (used in the diagonal argument).\n";
