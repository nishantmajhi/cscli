#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 5: Push Down Automata - deterministic PDA for { a^n b^n | n >= 1 }
# Push A for each a, pop A for each b, accept by final state when the
# bottom marker Z0 is exposed. Prints the instantaneous descriptions (ID)
# (state, remaining input, stack) for every move.
# Run: perl -w toc_pda_anbn.pl [string ...]
use strict;
use warnings;

# delta{state}{input}{top} = [next state, string pushed in place of top]
# The pushed string is written top-first; '' means pop.
my %delta = (
    q0 => { a => { Z => ['q0', 'AZ'], A => ['q0', 'AA'] },
            b => { A => ['q1', ''] } },
    q1 => { b => { A => ['q1', ''] },
            e => { Z => ['q2', 'Z'] } },          # e-move to accept
);
my %final = (q2 => 1);

sub run {
    my $w = shift;
    my ($q, $stack, $rest) = ('q0', 'Z', $w);      # stack top is leftmost char
    my @ids = ("($q, " . ($rest eq '' ? 'e' : $rest) . ", $stack)");
    while (1) {
        my $top = substr($stack, 0, 1);
        my $a = substr($rest, 0, 1);
        my $move;
        if ($rest ne '' && $top ne '' && ($move = $delta{$q}{$a}{$top})) { $rest = substr($rest, 1) }
        elsif ($top ne '' && ($move = $delta{$q}{e}{$top})) { }
        else { last }
        $q = $move->[0];
        $stack = $move->[1] . substr($stack, 1);
        push @ids, "($q, " . ($rest eq '' ? 'e' : $rest) . ", " . ($stack eq '' ? 'e' : $stack) . ")";
    }
    return ($rest eq '' && $final{$q}, @ids);
}

for my $w (@ARGV ? @ARGV : qw(ab aabb aaabbb aab abb ba)) {
    my ($acc, @ids) = run($w);
    print "$w: ", $acc ? 'ACCEPTED' : 'REJECTED', "\n  ", join(" |-\n  ", @ids), "\n\n";
}
