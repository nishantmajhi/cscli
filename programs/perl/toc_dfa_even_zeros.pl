#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Deterministic Finite Automata (DFA)
# DFA over {0,1} accepting strings with an even number of 0s. Shows the
# transition table and the state trace (extended transition function).
# Run: perl -w toc_dfa_even_zeros.pl [string ...]   (sample strings if none)
use strict;
use warnings;

# States: EVEN (start, accepting) and ODD.
my %delta = (
    EVEN => { '0' => 'ODD',  '1' => 'EVEN' },
    ODD  => { '0' => 'EVEN', '1' => 'ODD'  },
);
my $start  = 'EVEN';
my %final  = (EVEN => 1);

print "Transition table (* = final, -> = start)\n";
printf "%-8s %-6s %-6s\n", 'State', '0', '1';
for my $q (qw(EVEN ODD)) {
    my $mark = ($q eq $start ? '->' : '  ') . ($final{$q} ? '*' : ' ');
    printf "%-8s %-6s %-6s\n", "$mark$q", $delta{$q}{0}, $delta{$q}{1};
}
print "\n";

my @inputs = @ARGV ? @ARGV : ('', '0', '00', '1001', '0101', '000', '110100');
for my $w (@inputs) {
    my $q = $start;
    my @trace = ($q);
    my $ok = 1;
    for my $c (split //, $w) {
        unless (exists $delta{$q}{$c}) { $ok = 0; last; }   # symbol not in alphabet
        $q = $delta{$q}{$c};
        push @trace, $q;
    }
    my $result = ($ok && $final{$q}) ? 'ACCEPTED' : 'REJECTED';
    printf "%-8s : %-55s %s\n", ($w eq '' ? 'e' : $w), join(' -> ', @trace), $result;
}
