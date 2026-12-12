#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: CFG - leftmost and rightmost derivations, parse tree construction
# For the expression grammar E -> E+T | T, T -> T*F | F, F -> (E) | id the
# program finds the parse tree of an input (by trying every way each symbol
# can cover a span of tokens), prints the tree, and reads off the leftmost
# and rightmost derivations from it.
# Run: perl -w toc_cfg_derivations.pl ["id + id * id"]
use strict;
use warnings;

my %G = (
    E => [['E', '+', 'T'], ['T']],
    T => [['T', '*', 'F'], ['F']],
    F => [['(', 'E', ')'], ['id']],
);
my $input = shift @ARGV // 'id + id * id';
my @tok = $input =~ /id|\S/g;

# parse(sym, i, j) returns a parse tree for tok[i..j-1] or undef.
# A tree is [symbol, child, child, ...]; a terminal is a plain string.
my %memo;
sub parse {
    my ($sym, $i, $j) = @_;
    unless (exists $G{$sym}) { return ($j == $i + 1 && $tok[$i] eq $sym) ? $sym : undef }
    my $key = "$sym,$i,$j";
    return $memo{$key} if exists $memo{$key};
    $memo{$key} = undef;                         # guards against unit cycles
    for my $body (@{ $G{$sym} }) {
        my $kids = parse_seq($body, 0, $i, $j);
        return $memo{$key} = [$sym, @$kids] if $kids;
    }
    return undef;
}
sub parse_seq {
    my ($body, $k, $i, $j) = @_;
    return ($i == $j ? [] : undef) if $k == @$body;
    my $rest = @$body - $k - 1;                  # each symbol needs >= 1 token
    for my $m ($i + 1 .. $j - $rest) {
        my $t = parse($body->[$k], $i, $m) or next;
        my $more = parse_seq($body, $k + 1, $m, $j) or next;
        return [$t, @$more];
    }
    return undef;
}

my $tree = parse('E', 0, scalar @tok) or die "'$input' is not in the language of the grammar\n";

sub show_tree {
    my ($t, $indent) = @_;
    unless (ref $t) { print "$indent$t\n"; return }
    print "$indent$t->[0]\n";
    show_tree($_, "$indent  |  ") for @$t[1 .. $#$t];
}
print "Input: @tok\n\nParse tree:\n";
show_tree($tree, '  ');

# Derivations: repeatedly expand the leftmost (or rightmost) unexpanded node.
sub derivation {
    my ($rightmost) = @_;
    my @form = ($tree);
    my @steps;
    while (1) {
        push @steps, join(' ', map { ref $_ ? $_->[0] : $_ } @form);
        my @idx = grep { ref $form[$_] } 0 .. $#form;
        last unless @idx;
        my $k = $rightmost ? $idx[-1] : $idx[0];
        splice @form, $k, 1, @{ $form[$k] }[1 .. $#{ $form[$k] }];
    }
    return @steps;
}
for my $kind ('Leftmost', 'Rightmost') {
    my @s = derivation($kind eq 'Rightmost');
    print "\n$kind derivation:\n     $s[0]\n";
    print "  => $_\n" for @s[1 .. $#s];
}
