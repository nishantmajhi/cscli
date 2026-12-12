#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: Context Sensitive Grammar and the Chomsky Hierarchy
# Classifies grammars as Type 3 (regular, right/left linear), Type 2
# (context free), Type 1 (context sensitive / non-contracting) or Type 0
# (unrestricted) by examining the form of every production.
# Run: perl -w toc_chomsky_hierarchy.pl
use strict;
use warnings;

# Uppercase = variables, lowercase = terminals, 'e' = epsilon.
my %grammars = (
    '1 strings ending in ab'  => ['S -> aS', 'S -> bS', 'S -> aA', 'A -> b'],
    '2 left linear'           => ['S -> Ab', 'A -> Aa', 'A -> a'],
    '3 a^n b^n'               => ['S -> aSb', 'S -> ab'],
    '4 a^n b^n c^n (CSG)'     => ['S -> aSBC', 'S -> aBC', 'CB -> BC', 'aB -> ab', 'bB -> bb', 'bC -> bc', 'cC -> cc'],
    '5 unrestricted'          => ['S -> aSb', 'aSb -> e', 'S -> ab'],
);

sub classify {
    my @p = map { [split /\s*->\s*/] } @{ $_[0] };
    my $cf = !grep { $_->[0] !~ /^[A-Z]$/ } @p;
    my $right = $cf && !grep { $_->[1] ne 'e' && $_->[1] !~ /^[a-z]*[A-Z]?$/ } @p;
    my $left  = $cf && !grep { $_->[1] ne 'e' && $_->[1] !~ /^[A-Z]?[a-z]*$/ } @p;
    my $noncontracting = !grep { $_->[1] eq 'e' || length($_->[1]) < length($_->[0]) } @p;
    return 'Type 3 (regular, right linear)' if $right;
    return 'Type 3 (regular, left linear)'  if $left;
    return 'Type 2 (context free)'          if $cf;
    return 'Type 1 (context sensitive)'     if $noncontracting;
    return 'Type 0 (unrestricted)';
}

for my $name (sort keys %grammars) {
    print "Grammar $name:\n  ", join("\n  ", @{ $grammars{$name} }), "\n  => ", classify($grammars{$name}), "\n\n";
}
print "Hierarchy: Type 3 (FA) < Type 2 (PDA) < Type 1 (LBA) < Type 0 (Turing machine)\n";
