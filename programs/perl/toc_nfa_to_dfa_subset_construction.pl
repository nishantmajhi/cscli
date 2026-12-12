#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Equivalence of DFA and NFA - Subset Construction
# Converts an NFA to an equivalent DFA using the lazy subset construction
# (only reachable subsets are built) and verifies both accept the same
# strings up to length 6.
# Run: perl -w toc_nfa_to_dfa_subset_construction.pl
use strict;
use warnings;

# NFA accepting strings over {0,1} that end in 01 (Hopcroft example).
my @sigma = (0, 1);
my %nfa = (
    q0 => { 0 => ['q0', 'q1'], 1 => ['q0'] },
    q1 => { 1 => ['q2'] },
    q2 => {},
);
my $nstart = 'q0';
my %nfinal = (q2 => 1);

sub name { my @s = sort @_; return @s ? '{' . join(',', @s) . '}' : '{}'; }

sub move {
    my ($set, $a) = @_;
    my %r;
    for my $q (@$set) { $r{$_} = 1 for @{ $nfa{$q}{$a} // [] } }
    return [sort keys %r];
}

# Subset construction: each DFA state is a set of NFA states.
my %dfa;                # name => { symbol => name }
my %members;            # name => [nfa states]
my @queue = ([$nstart]);
$members{ name($nstart) } = [$nstart];
my @order;
while (my $S = shift @queue) {
    my $n = name(@$S);
    next if exists $dfa{$n};
    push @order, $n;
    for my $a (@sigma) {
        my $T = move($S, $a);
        my $tn = name(@$T);
        $dfa{$n}{$a} = $tn;
        unless (exists $members{$tn}) { $members{$tn} = $T; push @queue, $T; }
    }
}
my %dfinal = map { $_ => 1 } grep { my $n = $_; grep { $nfinal{$_} } @{ $members{$n} } } @order;

print "DFA transition table (-> start, * final)\n";
printf "  %-12s %-12s %-12s\n", 'state', @sigma;
for my $n (@order) {
    my $mark = ($n eq name($nstart) ? '->' : '  ') . ($dfinal{$n} ? '*' : ' ');
    printf "%s%-12s %-12s %-12s\n", $mark, $n, map { $dfa{$n}{$_} } @sigma;
}

# Verify equivalence on all strings up to length 6.
sub nfa_acc { my $S = [$nstart]; $S = move($S, $_) for split //, shift; return scalar grep { $nfinal{$_} } @$S; }
sub dfa_acc { my $q = name($nstart); $q = $dfa{$q}{$_} for split //, shift; return $dfinal{$q} ? 1 : 0; }
my ($tested, $bad) = (0, 0);
my @level = ('');
for my $len (0 .. 6) {
    for my $w (@level) { $tested++; $bad++ if (nfa_acc($w) ? 1 : 0) != dfa_acc($w); }
    @level = map { my $w = $_; map { $w . $_ } @sigma } @level;
}
print "\nChecked $tested strings: ", ($bad ? "$bad mismatches!" : "NFA and DFA accept the same language."), "\n";
