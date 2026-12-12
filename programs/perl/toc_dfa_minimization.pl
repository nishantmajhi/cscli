#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Minimization of Finite State Machines - Table Filling Algorithm
# Removes unreachable states, then marks distinguishable pairs: first
# (final, non-final) pairs, then any pair whose successors on some symbol
# are already marked. Unmarked pairs are merged into one state.
# Run: perl -w toc_dfa_minimization.pl
use strict;
use warnings;

# Classic textbook DFA (Hopcroft Fig 4.8), states A..H, final = {C}.
my @sigma = (0, 1);
my %delta = (
    A => { 0 => 'B', 1 => 'F' }, B => { 0 => 'G', 1 => 'C' },
    C => { 0 => 'A', 1 => 'C' }, D => { 0 => 'C', 1 => 'G' },
    E => { 0 => 'H', 1 => 'F' }, F => { 0 => 'C', 1 => 'G' },
    G => { 0 => 'G', 1 => 'E' }, H => { 0 => 'G', 1 => 'C' },
);
my $start = 'A';
my %final = (C => 1);

# Step 1: keep only reachable states.
my %reach = ($start => 1);
my @st = ($start);
while (defined(my $q = pop @st)) {
    for my $a (@sigma) { my $p = $delta{$q}{$a}; push @st, $p unless $reach{$p}++ }
}
my @Q = sort keys %reach;
my @unreach = grep { !$reach{$_} } sort keys %delta;
print "Unreachable states removed: ", (@unreach ? "@unreach" : 'none'), "\n\n";

# Step 2: table filling.
my %mark;
my $key = sub { my ($p, $q) = sort @_; return "$p$q" };
for my $i (0 .. $#Q) { for my $j ($i + 1 .. $#Q) {
    my ($p, $q) = @Q[$i, $j];
    $mark{ $key->($p, $q) } = 0 if ($final{$p} // 0) != ($final{$q} // 0);
} }
my $changed = 1;
my $round = 0;
while ($changed) {
    $changed = 0; $round++;
    for my $i (0 .. $#Q) { for my $j ($i + 1 .. $#Q) {
        my ($p, $q) = @Q[$i, $j];
        next if exists $mark{ $key->($p, $q) };
        for my $a (@sigma) {
            my ($r, $s) = ($delta{$p}{$a}, $delta{$q}{$a});
            if ($r ne $s && exists $mark{ $key->($r, $s) }) {
                $mark{ $key->($p, $q) } = $round; $changed = 1; last;
            }
        }
    } }
}

print "Distinguishability table (number = round in which pair was marked, . = equivalent)\n";
for my $i (1 .. $#Q) {
    printf "  %s |", $Q[$i];
    for my $j (0 .. $i - 1) {
        my $k = $key->($Q[$i], $Q[$j]);
        printf " %s", exists $mark{$k} ? $mark{$k} : '.';
    }
    print "\n";
}
print "     ", join(' ', @Q[0 .. $#Q - 1]), "\n\n";

# Step 3: merge equivalent states (union of unmarked pairs).
my %class;
for my $q (@Q) {
    my ($rep) = grep { $_ eq $q || !exists $mark{ $key->($_, $q) } } @Q;
    $class{$q} = $rep;
}
my %groups;
push @{ $groups{ $class{$_} } }, $_ for @Q;
my %gname = map { $_ => join('', @{ $groups{$_} }) } keys %groups;

print "Minimized DFA (", scalar(keys %groups), " states)\n";
printf "  %-6s %-6s %-6s\n", 'state', @sigma;
for my $rep (sort keys %groups) {
    my $mk = ($class{$start} eq $rep ? '->' : '  ') . ($final{$rep} ? '*' : ' ');
    printf "%s%-6s %-6s %-6s\n", $mk, $gname{$rep}, map { $gname{ $class{ $delta{$rep}{$_} } } } @sigma;
}
