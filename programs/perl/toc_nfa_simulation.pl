#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Non-Deterministic Finite Automaton (NFA), extended transition function
# Simulates an NFA by tracking the SET of states it can be in after each
# symbol. Example NFA accepts binary strings whose second-last symbol is 1.
# Run: perl -w toc_nfa_simulation.pl [string ...]
use strict;
use warnings;

# delta maps (state, symbol) to a list of states; missing entry = empty set.
my %delta = (
    q0 => { 0 => ['q0'], 1 => ['q0', 'q1'] },   # guess: this 1 is second-last
    q1 => { 0 => ['q2'], 1 => ['q2'] },
    q2 => {},
);
my $start = 'q0';
my %final = (q2 => 1);

sub set_str { my @s = sort @_; return '{' . join(',', @s) . '}'; }

# delta_hat(S, a) = union of delta(q, a) for q in S
sub step {
    my ($set, $a) = @_;
    my %next;
    for my $q (@$set) { $next{$_} = 1 for @{ $delta{$q}{$a} // [] } }
    return [sort keys %next];
}

my @inputs = @ARGV ? @ARGV : qw(10 11 0110 0101 1 000 1110);
for my $w (@inputs) {
    my $cur = [$start];
    my @trace = (set_str(@$cur));
    for my $a (split //, $w) {
        $cur = step($cur, $a);
        push @trace, set_str(@$cur);
    }
    my $acc = grep { $final{$_} } @$cur;
    printf "%-6s : %-45s %s\n", $w, join(' -', @trace), $acc ? 'ACCEPTED' : 'REJECTED';
}
print "\nAn NFA accepts if at least one final state is in the final set of states.\n";
