#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 5: Non-deterministic PDA - even palindromes { w w^R }
# Without a centre marker the PDA must GUESS where the middle is, so it is
# non-deterministic. The simulator explores all instantaneous descriptions
# (breadth-first) and accepts if any branch reaches the final state with the
# input consumed. Shows the accepting sequence of IDs.
# Run: perl -w toc_npda_palindrome.pl [string ...]
use strict;
use warnings;

# moves{"state,input,top"} = list of [next, push]; input 'e' = epsilon move
my %moves;
for my $x (qw(a b)) {
    for my $t (qw(a b Z)) { push @{ $moves{"q0,$x,$t"} }, ['q0', "$x$t"] }
    push @{ $moves{"q1,$x,$x"} }, ['q1', ''];
}
push @{ $moves{"q0,e,$_"} }, ['q1', $_] for qw(a b Z);    # guess the middle
push @{ $moves{'q1,e,Z'} }, ['q2', 'Z'];
my %final = (q2 => 1);

sub accepts {
    my $w = shift;
    my @queue = (['q0', $w, 'Z', []]);
    my %seen;
    my $explored = 0;
    while (my $id = shift @queue) {
        my ($q, $in, $st, $path) = @$id;
        next if $seen{"$q|$in|$st"}++;
        $explored++;
        my @p = (@$path, "($q," . ($in eq '' ? 'e' : $in) . ',' . ($st eq '' ? 'e' : $st) . ')');
        return (1, $explored, @p) if $in eq '' && $final{$q};
        next if $st eq '' || length($st) > length($in) + 2;   # cannot succeed
        my $top = substr($st, 0, 1);
        for my $m (@{ $moves{"$q,e,$top"} // [] }) {
            push @queue, [$m->[0], $in, $m->[1] . substr($st, 1), \@p];
        }
        if ($in ne '') {
            for my $m (@{ $moves{ "$q," . substr($in, 0, 1) . ",$top" } // [] }) {
                push @queue, [$m->[0], substr($in, 1), $m->[1] . substr($st, 1), \@p];
            }
        }
    }
    return (0, $explored);
}

for my $w (@ARGV ? @ARGV : qw(abba aabbaa abab baab aba)) {
    my ($ok, $n, @path) = accepts($w);
    printf "%-7s %s (explored %d IDs)\n", $w, $ok ? 'ACCEPTED' : 'REJECTED', $n;
    print "   ", join(' |- ', @path), "\n" if $ok;
}
