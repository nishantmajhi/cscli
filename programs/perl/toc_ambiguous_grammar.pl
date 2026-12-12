#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: Ambiguous grammar - using parse trees to show ambiguity
# Enumerates ALL parse trees of a string for E -> E+E | E*E | (E) | id.
# More than one tree (equivalently, more than one leftmost derivation)
# proves the grammar is ambiguous. Compare with the unambiguous grammar in
# toc_cfg_derivations.pl.
# Run: perl -w toc_ambiguous_grammar.pl ["id + id * id"]
use strict;
use warnings;

my %G = (E => [['E', '+', 'E'], ['E', '*', 'E'], ['(', 'E', ')'], ['id']]);
my @tok = (shift(@ARGV) // 'id + id * id') =~ /id|\S/g;

my %memo;
sub trees {                      # all trees for symbol over tok[i..j-1]
    my ($sym, $i, $j) = @_;
    return (($j == $i + 1 && $tok[$i] eq $sym) ? ($sym) : ()) unless $G{$sym};
    my $key = "$sym,$i,$j";
    $memo{$key} //= [ map { my $b = $_; map { [$sym, @$_] } seqs($b, 0, $i, $j) } @{ $G{$sym} } ];
    return @{ $memo{$key} };
}
sub seqs {                       # all ways body[k..] covers tok[i..j-1]
    my ($body, $k, $i, $j) = @_;
    return ($i == $j ? ([]) : ()) if $k == @$body;
    my @out;
    for my $m ($i + 1 .. $j - (@$body - $k - 1)) {
        for my $t (trees($body->[$k], $i, $m)) {
            push @out, [$t, @$_] for seqs($body, $k + 1, $m, $j);
        }
    }
    return @out;
}
sub bracket { my $t = shift; return ref $t ? (@$t == 2 ? bracket($t->[1]) : '[' . join(' ', map { bracket($_) } @$t[1 .. $#$t]) . ']') : $t }
sub draw {
    my ($t, $pre) = @_;
    print $pre, (ref $t ? $t->[0] : $t), "\n";
    draw($_, "$pre    ") for ref $t ? @$t[1 .. $#$t] : ();
}
sub leftmost {
    my @form = (shift); my @s;
    while (1) {
        push @s, join(' ', map { ref $_ ? $_->[0] : $_ } @form);
        my ($k) = grep { ref $form[$_] } 0 .. $#form;
        last unless defined $k;
        splice @form, $k, 1, @{ $form[$k] }[1 .. $#{ $form[$k] }];
    }
    return join ' => ', @s;
}

my @all = trees('E', 0, scalar @tok);
printf "String \"%s\" has %d parse tree(s).\n", "@tok", scalar @all;
my $n = 0;
for my $t (@all) {
    $n++;
    print "\nTree $n  grouping: ", bracket($t), "\n";
    draw($t, '   ');
    print "   Leftmost derivation: ", leftmost($t), "\n";
}
print "\n", @all > 1 ? "The grammar is AMBIGUOUS for this string.\n" : "Only one tree for this string.\n";
