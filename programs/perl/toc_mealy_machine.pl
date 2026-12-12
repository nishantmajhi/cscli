#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Finite State Machines with output - Mealy Machine
# In a Mealy machine the output is attached to each TRANSITION, so n inputs
# give n outputs. Examples: 1's complement, binary increment (read LSB first)
# and a sequence detector that outputs 1 after "11".
# Run: perl -w toc_mealy_machine.pl
use strict;
use warnings;

# Each transition: [next_state, output]
my %machines = (
    complement => { start => 'q0', d => { q0 => { 0 => ['q0', 1], 1 => ['q0', 0] } } },
    # Add 1 to a binary number given least-significant bit first.
    increment  => { start => 'carry', d => {
        carry   => { 0 => ['nocarry', 1], 1 => ['carry', 0] },
        nocarry => { 0 => ['nocarry', 0], 1 => ['nocarry', 1] } } },
    detect_11  => { start => 'A', d => {
        A => { 0 => ['A', 0], 1 => ['B', 0] },
        B => { 0 => ['A', 0], 1 => ['B', 1] } } },
);

sub run_mealy {
    my ($m, $w) = @_;
    my $q = $m->{start};
    my ($out, @trace) = ('');
    for my $a (split //, $w) {
        my ($next, $o) = @{ $m->{d}{$q}{$a} };
        push @trace, "$q --$a/$o--> $next";
        $out .= $o;
        $q = $next;
    }
    return ($out, $q, @trace);
}

my ($o) = run_mealy($machines{complement}, '100110');
print "1's complement of 100110 = $o\n\n";

for my $n (11, 7, 4) {
    my $bin = sprintf '%b', $n;
    my ($out, $final) = run_mealy($machines{increment}, scalar reverse $bin);
    $out = reverse $out;
    $out = "1$out" if $final eq 'carry';           # final carry out
    printf "increment %4s (%2d) = %5s (%2d)\n", $bin, $n, $out, oct("0b$out");
}
print "\n";

my ($d, undef, @tr) = run_mealy($machines{detect_11}, '0110111');
print "Detect '11' in 0110111 -> output $d\n";
print "  $_\n" for @tr;
