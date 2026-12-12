#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 7: Undecidable Problems - Post's Correspondence Problem (PCP)
# PCP is undecidable: no algorithm decides every instance. A program can
# still SEARCH for a solution (breadth-first over index sequences, keeping
# only partial sequences where one string is a prefix of the other); it
# finds solutions when they exist but in general cannot know when to stop,
# so a depth bound is used here.
# Run: perl -w toc_post_correspondence_problem.pl
use strict;
use warnings;

my @instances = (
    { name => 'Instance 1 (Hopcroft)', A => ['1', '10111', '10'], B => ['111', '10', '0'] },
    { name => 'Instance 2 (no solution)', A => ['10', '011', '101'], B => ['101', '11', '011'] },
    { name => 'Instance 3', A => ['a', 'ab', 'bba'], B => ['baa', 'aa', 'bb'] },
);
my $MAX = 10;

for my $I (@instances) {
    my ($A, $B) = @$I{qw(A B)};
    print "$I->{name}\n";
    printf "   i=%d  A=%-6s B=%s\n", $_ + 1, $A->[$_], $B->[$_] for 0 .. $#$A;
    my @queue = ([[], '', '']);
    my ($found, %seen);
    SEARCH: while (my $s = shift @queue) {
        my ($seq, $x, $y) = @$s;
        last if @$seq >= $MAX;
        for my $i (0 .. $#$A) {
            my ($nx, $ny) = ($x . $A->[$i], $y . $B->[$i]);
            next unless index($nx, $ny) == 0 || index($ny, $nx) == 0;   # must stay consistent
            my @ns = (@$seq, $i + 1);
            if ($nx eq $ny) { $found = [\@ns, $nx]; last SEARCH }
            # only the unmatched overhang matters for the future
            my $over = length $nx > length $ny ? 'A' . substr($nx, length $ny) : 'B' . substr($ny, length $nx);
            next if $seen{$over}++;
            push @queue, [\@ns, $nx, $ny];
        }
    }
    if ($found) { print "   Solution: indices @{ $found->[0] }, both strings = $found->[1]\n\n" }
    else { print "   No solution found within $MAX tiles (search space exhausted or bound reached).\n\n" }
}
