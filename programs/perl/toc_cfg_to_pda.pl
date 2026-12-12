#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 5: Conversion of CFG to PDA (acceptance by empty stack)
# For each variable A and rule A -> X1..Xk add delta(q, e, A) contains
# (q, X1..Xk); for each terminal a add delta(q, a, a) = (q, e). The PDA
# simulates a leftmost derivation: its stack holds the unmatched part of the
# sentential form. The simulator searches the moves and prints the IDs.
# Run: perl -w toc_cfg_to_pda.pl [string ...]
use strict;
use warnings;

# Grammar for { a^n b^m c^n } : S -> aSc | B, B -> bB | e
my %G = (S => ['aSc', 'B'], B => ['bB', '']);
my $start = 'S';

print "PDA transitions (single state q, accept by empty stack):\n";
for my $A (sort keys %G) { print "  delta(q, e, $A) = {", join(', ', map { "(q, " . ($_ eq '' ? 'e' : $_) . ")" } @{ $G{$A} }), "}\n" }
my %terms = map { $_ => 1 } grep { /[a-z]/ } map { split // } map { @$_ } values %G;
print "  delta(q, $_, $_) = {(q, e)}\n" for sort keys %terms;
print "\n";

# Depth-first search over IDs (input left, stack). The stack can never hold
# more terminals than remain in the input, which bounds the search.
sub search {
    my ($in, $st, $path, $depth) = @_;
    my $id = '(q, ' . ($in eq '' ? 'e' : $in) . ', ' . ($st eq '' ? 'e' : $st) . ')';
    return [@$path, $id] if $in eq '' && $st eq '';
    return undef if $st eq '' || $depth > 60 || (() = $st =~ /[a-z]/g) > length $in;
    my $top = substr($st, 0, 1);
    my $rest = substr($st, 1);
    if ($top =~ /[a-z]/) {                      # match a terminal
        return undef unless substr($in, 0, 1) eq $top;
        return search(substr($in, 1), $rest, [@$path, $id], $depth + 1);
    }
    for my $body (@{ $G{$top} }) {              # expand a variable
        my $r = search($in, $body . $rest, [@$path, $id], $depth + 1);
        return $r if $r;
    }
    return undef;
}

for my $w (@ARGV ? @ARGV : qw(abc aabcc bb ac abcc)) {
    my $p = search($w, $start, [], 0);
    printf "%-6s %s\n", $w, $p ? 'ACCEPTED' : 'REJECTED';
    print "   ", join(" |- ", @$p), "\n" if $p;
}
