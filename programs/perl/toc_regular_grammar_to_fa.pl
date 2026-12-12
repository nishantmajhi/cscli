#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: Regular Grammars (right linear) and their equivalence with finite automata
# Each production A -> aB becomes an edge A --a--> B, A -> a becomes
# A --a--> FINAL, and A -> e makes A final. The NFA is then used to test
# strings, and a left-linear grammar is shown for the same language.
# Run: perl -w toc_regular_grammar_to_fa.pl
use strict;
use warnings;

# Right-linear grammar for strings over {a,b} ending in "ab".
my @grammar = (
    'S -> aS', 'S -> bS', 'S -> aA',
    'A -> b',
);
my $startsym = 'S';

my (%nfa, %final);
print "Right-linear grammar:\n";
for my $p (@grammar) {
    print "  $p\n";
    my ($lhs, $rhs) = $p =~ /^(\w)\s*->\s*(\S+)$/ or die "bad production $p";
    if    ($rhs eq 'e')              { $final{$lhs} = 1 }
    elsif ($rhs =~ /^([a-z])([A-Z])$/) { push @{ $nfa{$lhs}{$1} }, $2 }
    elsif ($rhs =~ /^([a-z])$/)        { push @{ $nfa{$lhs}{$1} }, 'F'; $final{F} = 1 }
    else { die "not right-linear: $p\n" }
}

print "\nEquivalent NFA transitions (F is the new final state):\n";
for my $q (sort keys %nfa) {
    for my $a (sort keys %{ $nfa{$q} }) { print "  $q --$a--> {", join(',', @{ $nfa{$q}{$a} }), "}\n" }
}
print "  final states: {", join(',', sort keys %final), "}\n\n";

for my $w (qw(ab aab bab abb ba abab)) {
    my %S = ($startsym => 1);
    for my $c (split //, $w) {
        my %n; for my $q (keys %S) { $n{$_} = 1 for @{ $nfa{$q}{$c} // [] } } %S = %n;
    }
    my $acc = grep { $final{$_} } keys %S;
    printf "  %-5s %s\n", $w, $acc ? 'generated / accepted' : 'not in language';
}

print "\nA left-linear grammar for the same language: S -> Ab, A -> Aa | Ab | a\n";
print "(left-linear grammars generate the string from right to left).\n";
