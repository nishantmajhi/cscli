#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Deterministic Finite Automata (DFA)
# DFA accepting binary numbers divisible by 3. State = value mod 3; reading
# bit b moves from remainder r to (2r + b) mod 3. Results are checked
# against Perl's own arithmetic.
# Run: perl -w toc_dfa_divisible_by_3.pl [binary ...]
use strict;
use warnings;

my %delta;
for my $r (0 .. 2) {
    for my $b (0, 1) {
        $delta{"q$r"}{$b} = 'q' . ((2 * $r + $b) % 3);
    }
}

print "Transition table (q0 is start and final)\n";
printf "  %-4s | %-4s %-4s\n", 'q', '0', '1';
printf "  %-4s | %-4s %-4s\n", $_, $delta{$_}{0}, $delta{$_}{1} for qw(q0 q1 q2);
print "\n";

my @inputs = @ARGV ? @ARGV : map { sprintf '%b', $_ } 0 .. 13;
for my $w (@inputs) {
    my $q = 'q0';
    $q = $delta{$q}{$_} for split //, $w;
    my $accepted = $q eq 'q0';
    my $value = oct("0b$w");
    printf "%-8s (=%3d) ends in %s : %-8s (%d mod 3 = %d)\n",
        $w, $value, $q, $accepted ? 'ACCEPT' : 'REJECT', $value, $value % 3;
}
