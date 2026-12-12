#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Deterministic Finite Automata (DFA)
# Builds a DFA that accepts strings CONTAINING a given pattern (default 101)
# using the KMP-style construction: state i = length of longest prefix of the
# pattern that is a suffix of the input read so far. Also shows the
# complement DFA (strings NOT containing the pattern).
# Run: perl -w toc_dfa_substring_check.pl [pattern [string ...]]
use strict;
use warnings;

my $pat = shift @ARGV // '101';
my @alpha = ('0', '1');
my $m = length $pat;

# delta(i, a) = longest k such that pat[0..k-1] is a suffix of pat[0..i-1].a
my %delta;
for my $i (0 .. $m) {
    for my $a (@alpha) {
        if ($i == $m) { $delta{$i}{$a} = $m; next; }   # trap accepting state
        my $s = substr($pat, 0, $i) . $a;
        my $k = $i + 1 < $m ? $i + 1 : $m;
        $k-- while $k > 0 && substr($s, -$k) ne substr($pat, 0, $k);
        $delta{$i}{$a} = $k;
    }
}

print "DFA for strings containing '$pat' (state i = matched prefix length)\n";
printf "  %-6s %-4s %-4s\n", 'state', @alpha;
for my $i (0 .. $m) {
    printf "  %-6s %-4s %-4s\n", ($i == $m ? "*q$i" : " q$i"), map { "q$delta{$i}{$_}" } @alpha;
}
print "\n";

my @inputs = @ARGV ? @ARGV : qw(101 0101 1001 11011 111000 010010 1010);
for my $w (@inputs) {
    my $q = 0;
    $q = $delta{$q}{$_} for split //, $w;
    my $contains = $q == $m;
    printf "%-8s contains '%s'? %-3s | complement DFA: %s\n", $w, $pat,
        $contains ? 'yes' : 'no', $contains ? 'REJECT' : 'ACCEPT';
    warn "mismatch\n" if $contains != (index($w, $pat) >= 0);
}
