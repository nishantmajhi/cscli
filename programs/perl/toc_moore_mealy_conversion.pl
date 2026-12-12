#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Moore and Mealy Machines - equivalence and conversion
# Converts Moore -> Mealy (each transition outputs the target state's output)
# and Mealy -> Moore (split each state by the output it is entered with),
# then checks the machines produce the same output on sample strings.
# Run: perl -w toc_moore_mealy_conversion.pl
use strict;
use warnings;

my @sigma = qw(a b);
# Moore machine: output 1 if last symbol was 'b' (states with output labels).
my %moore = (start => 'P', d => { P => { a => 'P', b => 'Q' }, Q => { a => 'P', b => 'Q' } },
             out => { P => 0, Q => 1 });

# Moore -> Mealy: delta stays the same; output(q, a) = lambda(delta(q, a)).
my %mealy = (start => $moore{start});
for my $q (keys %{ $moore{d} }) {
    for my $a (@sigma) {
        my $t = $moore{d}{$q}{$a};
        $mealy{d}{$q}{$a} = [$t, $moore{out}{$t}];
    }
}
print "Moore -> Mealy transitions:\n";
for my $q (sort keys %{ $mealy{d} }) {
    print "  $q --$_/$mealy{d}{$q}{$_}[1]--> $mealy{d}{$q}{$_}[0]\n" for @sigma;
}

# Mealy -> Moore on a second machine where states must be split:
# Mealy detector for "11" (B is entered with output 0 from A, 1 from B).
my %det = (start => 'A', d => { A => { a => ['A', 0], b => ['B', 0] },
                                B => { a => ['A', 0], b => ['B', 1] } });
# New Moore states are pairs (q, output on entering q).
my %m2;
my $s0 = "$det{start}0";               # start state, arbitrary output 0
$m2{start} = $s0;
my @queue = ([$det{start}, 0]);
my %seen = ($s0 => 1);
while (my $p = shift @queue) {
    my ($q, $o) = @$p;
    my $name = "$q$o";
    $m2{out}{$name} = $o;
    for my $a (@sigma) {
        my ($t, $to) = @{ $det{d}{$q}{$a} };
        my $tn = "$t$to";
        $m2{d}{$name}{$a} = $tn;
        push @queue, [$t, $to] unless $seen{$tn}++;
    }
}
print "\nMealy 'bb' detector -> Moore (state name = old state + entry output):\n";
for my $q (sort keys %{ $m2{d} }) {
    printf "  %-4s output=%d  a->%-4s b->%s\n", $q, $m2{out}{$q}, $m2{d}{$q}{a}, $m2{d}{$q}{b};
}

print "\nComparison (Moore output drops its initial symbol to match Mealy):\n";
for my $w (qw(abba babb aaab)) {
    my ($q, $o1) = ($moore{start}, '');
    for (split //, $w) { $q = $moore{d}{$q}{$_}; $o1 .= $moore{out}{$q} }
    my ($r, $o2) = ($mealy{start}, '');
    for (split //, $w) { my ($t, $o) = @{ $mealy{d}{$r}{$_} }; $o2 .= $o; $r = $t }
    my ($r2, $o4) = ($det{start}, '');
    for (split //, $w) { my ($t, $o) = @{ $det{d}{$r2}{$_} }; $o4 .= $o; $r2 = $t }
    my ($s, $o3) = ($m2{start}, '');
    for (split //, $w) { $s = $m2{d}{$s}{$_}; $o3 .= $m2{out}{$s} }
    printf "  %-5s Moore=%s Mealy=%s %s | bb-Mealy=%s bb-Moore=%s %s\n", $w, $o1, $o2,
        ($o1 eq $o2 ? 'equal' : 'DIFF'), $o4, $o3, ($o3 eq $o4 ? 'equal' : 'DIFF');
}
