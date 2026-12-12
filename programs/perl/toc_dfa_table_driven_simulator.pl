#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: DFA - formal definition (Q, Sigma, delta, q0, F) and language of a DFA
# A generic table-driven DFA simulator. A DFA is described as plain text
# (one transition per line); the program checks that it is complete and
# deterministic, then lists every accepted string up to length 4.
# Run: perl -w toc_dfa_table_driven_simulator.pl
use strict;
use warnings;

# DFA over {a,b} accepting strings in which every 'a' is followed by 'b'.
my $spec = <<'DFA';
start: A
final: A B
A a C
A b B
B a C
B b B
C a D
C b B
D a D
D b D
DFA

my (%delta, %final, %states, %sigma, $start);
for my $line (split /\n/, $spec) {
    if    ($line =~ /^start:\s*(\w+)/) { $start = $1; $states{$1} = 1 }
    elsif ($line =~ /^final:\s*(.*)/)  { $final{$_} = 1 for split ' ', $1 }
    elsif ($line =~ /^(\w+)\s+(\S)\s+(\w+)$/) {
        die "Not deterministic: two moves from $1 on $2\n" if exists $delta{$1}{$2};
        $delta{$1}{$2} = $3;
        @states{$1, $3} = (1, 1);
        $sigma{$2} = 1;
    }
}
my @Q = sort keys %states;
my @S = sort keys %sigma;
for my $q (@Q) { for my $a (@S) { die "Incomplete: no move from $q on $a\n" unless exists $delta{$q}{$a} } }

print "Q = {@Q}, Sigma = {@S}, q0 = $start, F = {", join(' ', sort keys %final), "}\n";
print "DFA is complete and deterministic.\n\n";

sub accepts {
    my $w = shift;
    my $q = $start;
    $q = $delta{$q}{$_} for split //, $w;
    return $final{$q} ? 1 : 0;
}

# Enumerate L(M) restricted to strings of length <= 4 (in shortlex order).
my @level = ('');
my @accepted;
for my $len (0 .. 4) {
    push @accepted, grep { accepts($_) } @level;
    @level = map { my $w = $_; map { $w . $_ } @S } @level;
}
print "Accepted strings of length <= 4:\n  ", join(' ', map { $_ eq '' ? 'e' : $_ } @accepted), "\n";
