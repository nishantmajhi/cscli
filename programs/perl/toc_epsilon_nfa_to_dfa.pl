#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Removing epsilon transitions; equivalence of e-NFA, NFA and DFA
# Part 1 removes e-moves: delta'(q,a) = ECLOSE(delta(ECLOSE(q), a)), and a
# state is final if its closure contains a final state. Part 2 converts the
# e-NFA directly to a DFA (modified subset construction starting at ECLOSE(q0)).
# Run: perl -w toc_epsilon_nfa_to_dfa.pl
use strict;
use warnings;

# e-NFA for a*b*c* : q0 --e--> q1 --e--> q2, loops a on q0, b on q1, c on q2.
my @sigma = qw(a b c);
my %delta = (
    q0 => { a => ['q0'], e => ['q1'] },
    q1 => { b => ['q1'], e => ['q2'] },
    q2 => { c => ['q2'] },
);
my %final = (q2 => 1);
my @Q = sort keys %delta;

sub eclose {
    my @st = @_; my %s = map { $_ => 1 } @st;
    while (defined(my $q = pop @st)) { for (@{ $delta{$q}{e} // [] }) { push @st, $_ unless $s{$_}++ } }
    return sort keys %s;
}
sub moveset {
    my ($a, @S) = @_; my %r;
    for my $q (@S) { $r{$_} = 1 for @{ $delta{$q}{$a} // [] } }
    return sort keys %r;
}
sub fmt { return '{' . join(',', @_) . '}' }

print "Part 1: e-NFA -> NFA without e-transitions\n";
printf "  %-6s %-14s %-14s %-14s\n", 'state', @sigma;
for my $q (@Q) {
    my @row = map { fmt(eclose(moveset($_, eclose($q)))) } @sigma;
    my $isfinal = grep { $final{$_} } eclose($q);
    printf "  %-6s %-14s %-14s %-14s\n", ($isfinal ? '*' : ' ') . $q, @row;
}

print "\nPart 2: e-NFA -> DFA (subset construction with closures)\n";
my $start = fmt(eclose('q0'));
my %set = ($start => [eclose('q0')]);
my @queue = ($start);
my (%dfa, @order);
while (defined(my $S = shift @queue)) {
    next if $dfa{$S};
    push @order, $S;
    for my $a (@sigma) {
        my @T = eclose(moveset($a, @{ $set{$S} }));
        my $t = fmt(@T);
        $dfa{$S}{$a} = $t;
        unless ($set{$t}) { $set{$t} = \@T; push @queue, $t; }
    }
}
printf "  %-12s %-12s %-12s %-12s\n", 'DFA state', @sigma;
for my $S (@order) {
    my $f = grep { $final{$_} } @{ $set{$S} };
    printf "%s%-12s %-12s %-12s %-12s\n", ($S eq $start ? '->' : '  ') . ($f ? '*' : ' '), $S, map { $dfa{$S}{$_} } @sigma;
}
print "\n({} is the dead state: once entered, no string is accepted.)\n";
