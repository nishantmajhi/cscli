#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 5: Deterministic PDA for { w c w^R | w in {a,b}* }
# The centre marker c tells the PDA when to switch from pushing to
# matching, so the PDA is deterministic. Moves are listed as a
# transition table and IDs are printed for each input.
# Run: perl -w toc_pda_wcwr.pl [string ...]
use strict;
use warnings;

# key "state,input,top" => [next state, push-string (top first)]
my %delta;
for my $x (qw(a b)) {
    for my $top (qw(a b Z)) {
        $delta{"q0,$x,$top"} = ['q0', "$x$top"];    # push phase
        $delta{"q0,c,$top"}  = ['q1', $top];        # centre: change state
    }
    $delta{"q1,$x,$x"} = ['q1', ''];                # match phase: pop
}
$delta{'q1,e,Z'} = ['q2', 'Z'];                    # accept
my %final = (q2 => 1);

print "Transitions delta(state, input, top) = (state, push):\n";
print "  delta($_) = ($delta{$_}[0], ", ($delta{$_}[1] eq '' ? 'e' : $delta{$_}[1]), ")\n" for sort keys %delta;
print "\n";

for my $w (@ARGV ? @ARGV : qw(abcba aabcbaa c abcab abba)) {
    my ($q, $st, $in) = ('q0', 'Z', $w);
    my @id = ("($q,$in,$st)");
    while (1) {
        my $top = substr($st, 0, 1);
        my $m;
        if ($in ne '' && ($m = $delta{ "$q," . substr($in, 0, 1) . ",$top" })) { $in = substr($in, 1) }
        elsif ($m = $delta{"$q,e,$top"}) { }
        else { last }
        ($q, $st) = ($m->[0], $m->[1] . substr($st, 1));
        push @id, "($q," . ($in eq '' ? 'e' : $in) . ",$st)";
    }
    printf "%-8s %s\n   %s\n", $w, ($in eq '' && $final{$q}) ? 'ACCEPTED' : 'REJECTED', join(' |- ', @id);
}
