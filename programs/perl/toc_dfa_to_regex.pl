#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Conversion of DFA to Regular Expression (state elimination)
# Adds a new start S and final F with e-edges, then eliminates each original
# state q: for every path p -> q -> r the edge p->r becomes
# R(p,r) + R(p,q) R(q,q)* R(q,r). The resulting regex is tested against
# the DFA on all strings up to length 7 using Perl's regex engine.
# Run: perl -w toc_dfa_to_regex.pl
use strict;
use warnings;

# DFA over {0,1}: binary numbers divisible by 3 (states 0,1,2; start=final=0)
my %delta = (0 => { 0 => 0, 1 => 1 }, 1 => { 0 => 2, 1 => 0 }, 2 => { 0 => 1, 1 => 2 });
my $start = 0;
my %final = (0 => 1);

# R{p}{q} holds the regex labelling edge p -> q ('' means epsilon).
my %R;
sub add_edge {
    my ($p, $q, $r) = @_;
    $R{$p}{$q} = exists $R{$p}{$q} ? union($R{$p}{$q}, $r) : $r;
}
sub union { my ($x, $y) = @_; return $x eq $y ? $x : "$x|$y" }
sub group { my $x = shift; return length($x) <= 1 ? $x : "($x)" }
sub star  { my $x = shift; return $x eq '' ? '' : group($x) . '*' }
sub cat   { return join '', map { /\|/ ? "($_)" : $_ } @_ }   # wrap unions

for my $p (keys %delta) { for my $a (keys %{ $delta{$p} }) { add_edge($p, $delta{$p}{$a}, $a) } }
add_edge('S', $start, '');
add_edge($_, 'F', '') for keys %final;

for my $q (sort keys %delta) {
    my $loop = exists $R{$q}{$q} ? star(delete $R{$q}{$q}) : '';
    my @in  = grep { $_ ne $q && exists $R{$_}{$q} } keys %R;
    my @out = grep { $_ ne $q } keys %{ $R{$q} // {} };
    for my $p (@in) {
        for my $r (@out) {
            add_edge($p, $r, cat($R{$p}{$q}, $loop, $R{$q}{$r}));
        }
        delete $R{$p}{$q};
    }
    delete $R{$q};
    print "After eliminating state $q:\n";
    for my $p (sort keys %R) { print "   $p -> $_ : ", ($R{$p}{$_} eq '' ? 'e' : $R{$p}{$_}), "\n" for sort keys %{ $R{$p} } }
}
my $regex = $R{S}{F};
print "\nRegular expression: $regex\n";

my ($n, $bad) = (0, 0);
for my $len (0 .. 7) {
    for my $v (0 .. 2**$len - 1) {
        my $w = $len ? sprintf("%0${len}b", $v) : '';
        my $q = $start; $q = $delta{$q}{$_} for split //, $w;
        $n++;
        $bad++ if ($final{$q} ? 1 : 0) != ($w =~ /^(?:$regex)$/ ? 1 : 0);
    }
}
print "Tested $n strings: ", ($bad ? "$bad disagreements" : 'regex and DFA agree'), "\n";
