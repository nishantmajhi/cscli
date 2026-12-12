#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: Membership test for CFLs - CYK algorithm (grammar in CNF)
# Fills the triangular table V[i][len] = set of variables deriving the
# substring of length len starting at i, in O(n^3) time. The string is in
# L(G) if the start symbol is in V[0][n]. Uses the Hopcroft-Ullman example.
# Run: perl -w toc_cyk_parser.pl [string ...]
use strict;
use warnings;

# CNF grammar: S -> AB | BC, A -> BA | a, B -> CC | b, C -> AB | a
my %G = (
    S => [[qw(A B)], [qw(B C)]],
    A => [[qw(B A)], ['a']],
    B => [[qw(C C)], ['b']],
    C => [[qw(A B)], ['a']],
);
my $start = 'S';

sub cyk {
    my @w = split //, shift;
    my $n = @w;
    my @V;
    for my $i (0 .. $n - 1) {                   # length-1 substrings: A -> a
        $V[$i][1] = { map { $_ => 1 } grep { my $v = $_; grep { @$_ == 1 && $_->[0] eq $w[$i] } @{ $G{$v} } } keys %G };
    }
    for my $len (2 .. $n) {
        for my $i (0 .. $n - $len) {
            my %set;
            for my $k (1 .. $len - 1) {         # split: first part has length k
                for my $v (keys %G) {
                    for my $b (grep { @$_ == 2 } @{ $G{$v} }) {
                        $set{$v} = 1 if $V[$i][$k]{ $b->[0] } && $V[$i + $k][$len - $k]{ $b->[1] };
                    }
                }
            }
            $V[$i][$len] = \%set;
        }
    }
    return \@V, $n, @w;
}

for my $s (@ARGV ? @ARGV : qw(baaba aab abab)) {
    my ($V, $n, @w) = cyk($s);
    print "CYK table for \"$s\" (row = substring length, column = start position)\n";
    for my $len (reverse 1 .. $n) {
        printf "  len %d |", $len;
        printf " %-9s", '{' . join(',', sort keys %{ $V->[$_][$len] }) . '}' for 0 .. $n - $len;
        print "\n";
    }
    print "         ", join('', map { sprintf ' %-9s', $_ } @w), "\n";
    print "  => \"$s\" is ", ($V->[0][$n]{$start} ? '' : 'NOT '), "in L(G)\n\n";
}
