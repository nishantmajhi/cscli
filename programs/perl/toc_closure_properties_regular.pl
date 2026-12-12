#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Closure Properties of Regular Languages (union, intersection, complement)
# Builds the product automaton of two DFAs: states are pairs (p, q). Choosing
# the final states as "both final", "either final" or "first but not second"
# gives intersection, union and difference; complement swaps final states.
# Run: perl -w toc_closure_properties_regular.pl
use strict;
use warnings;

my @sigma = (0, 1);
# M1: even number of 0s.   M2: ends with 1.
my %M1 = (start => 'E', final => { E => 1 }, d => { E => { 0 => 'O', 1 => 'E' }, O => { 0 => 'E', 1 => 'O' } });
my %M2 = (start => 'N', final => { Y => 1 }, d => { N => { 0 => 'N', 1 => 'Y' }, Y => { 0 => 'N', 1 => 'Y' } });

# Product construction (reachable pairs only)
my $s = "$M1{start}$M2{start}";
my (%pd, %pair);
my @queue = ([$M1{start}, $M2{start}]);
while (my $p = shift @queue) {
    my $name = join '', @$p;
    next if $pd{$name};
    $pair{$name} = $p;
    for my $a (@sigma) {
        my @t = ($M1{d}{ $p->[0] }{$a}, $M2{d}{ $p->[1] }{$a});
        $pd{$name}{$a} = join '', @t;
        push @queue, \@t;
    }
}
print "Product automaton M1 x M2 (M1 = even 0s, M2 = ends with 1)\n";
printf "  %-5s %-4s %-4s\n", 'pair', @sigma;
printf "  %-5s %-4s %-4s\n", $_, $pd{$_}{0}, $pd{$_}{1} for sort keys %pd;

my %ops = (
    'intersection' => sub { $_[0] && $_[1] },
    'union'        => sub { $_[0] || $_[1] },
    'difference'   => sub { $_[0] && !$_[1] },
    'complement M1'=> sub { !$_[0] },
);
my @tests = ('', '1', '0', '01', '00', '001', '0101', '100');
for my $op (sort keys %ops) {
    my @F = grep { $ops{$op}->($M1{final}{ $pair{$_}[0] }, $M2{final}{ $pair{$_}[1] }) } sort keys %pd;
    print "\n$op: final states {@F}\n  accepted:";
    my %F = map { $_ => 1 } @F;
    for my $w (@tests) {
        my $q = $s; $q = $pd{$q}{$_} for split //, $w;
        print ' ', ($w eq '' ? 'e' : $w) if $F{$q};
    }
    print "\n";
}
