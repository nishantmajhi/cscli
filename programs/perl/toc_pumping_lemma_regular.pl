#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Pumping Lemma for Regular Languages and its application
# For a candidate pumping length p, takes s = a^p b^p and tries EVERY split
# s = xyz with |xy| <= p, |y| >= 1, showing that some xy^iz leaves the
# language L = { a^n b^n }. Contrast: for the regular language (ab)*, a
# valid split exists that pumps forever.
# Run: perl -w toc_pumping_lemma_regular.pl [p]
use strict;
use warnings;

my $p = shift @ARGV // 4;

sub in_anbn { my $w = shift; return $w =~ /^(a*)(b*)$/ && length($1) == length($2) }
sub in_abstar { return $_[0] =~ /^(ab)*$/ }

sub try_pump {
    my ($name, $member, $s) = @_;
    print "Language $name, p = $p, s = $s (|s| = ", length $s, ")\n";
    my $all_fail = 1;
    for my $xy (1 .. $p) {
        for my $ylen (1 .. $xy) {
            my $x = substr($s, 0, $xy - $ylen);
            my $y = substr($s, $xy - $ylen, $ylen);
            my $z = substr($s, $xy);
            my @bad = grep { !$member->($x . ($y x $_) . $z) } 0 .. 3;
            if (@bad) {
                printf "  x=%-4s y=%-4s z=%-10s pumping i=%d gives %s  NOT in L\n",
                    $x || 'e', $y, $z, $bad[0], ($x . ($y x $bad[0]) . $z) || 'e';
            } else {
                printf "  x=%-4s y=%-4s z=%-10s xy^iz in L for i=0..3  (split works)\n", $x || 'e', $y, $z;
                $all_fail = 0;
            }
        }
    }
    print $all_fail
        ? "  => Every split fails: the pumping condition is violated, so L is NOT regular.\n\n"
        : "  => Some split pumps correctly (consistent with L being regular).\n\n";
}

try_pump('{a^n b^n}', \&in_anbn, ('a' x $p) . ('b' x $p));
try_pump('(ab)*', \&in_abstar, 'ab' x $p);
