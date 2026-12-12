#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Finite State Machines with output - Moore Machine
# In a Moore machine the output depends only on the current STATE, so an
# input of length n produces n+1 outputs. Example 1 prints the remainder
# mod 3 of the binary number read so far; example 2 counts "aba" occurrences.
# Run: perl -w toc_moore_machine.pl
use strict;
use warnings;

sub run_moore {
    my ($m, $w) = @_;
    my $q = $m->{start};
    my @out = ($m->{lambda}{$q});          # output of the start state
    my @states = ($q);
    for my $a (split //, $w) {
        $q = $m->{delta}{$q}{$a};
        push @states, $q;
        push @out, $m->{lambda}{$q};
    }
    return (\@states, \@out);
}

my $mod3 = {
    name   => 'Remainder mod 3 of binary input',
    start  => 'q0',
    delta  => { q0 => { 0 => 'q0', 1 => 'q1' }, q1 => { 0 => 'q2', 1 => 'q0' }, q2 => { 0 => 'q1', 1 => 'q2' } },
    lambda => { q0 => 0, q1 => 1, q2 => 2 },
};
my $aba = {
    name   => 'Output 1 whenever "aba" has just been read',
    start  => 'S0',
    delta  => { S0 => { a => 'S1', b => 'S0' }, S1 => { a => 'S1', b => 'S2' },
                S2 => { a => 'S3', b => 'S0' }, S3 => { a => 'S1', b => 'S2' } },
    lambda => { S0 => 0, S1 => 0, S2 => 0, S3 => 1 },
};

for my $case ([$mod3, '1010'], [$mod3, '11011'], [$aba, 'ababab'], [$aba, 'aabaaba']) {
    my ($m, $w) = @$case;
    my ($s, $o) = run_moore($m, $w);
    print "$m->{name}\n";
    print "  input  : $w\n";
    print "  states : @$s\n";
    print "  output : @$o   (", scalar(@$o), " outputs for ", length($w), " inputs)\n\n";
}
