#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Reduction of Regular Expression to e-NFA (Thompson's construction)
# Parses a regex with operators | (union), concatenation, *, + and ?,
# converts it to postfix (inserting an explicit '.' for concatenation),
# builds an e-NFA fragment for each operator, prints the transitions and
# simulates the e-NFA on test strings.
# Run: perl -w toc_thompson_regex_to_nfa.pl ["regex" [string ...]]
use strict;
use warnings;

my $regex = shift @ARGV // '(a|b)*abb';

# Step 1: insert explicit concatenation operator '.'
sub add_concat {
    my @c = split //, shift;
    my $out = '';
    for my $i (0 .. $#c) {
        $out .= $c[$i];
        next if $i == $#c;
        my ($x, $y) = @c[$i, $i + 1];
        $out .= '.' if $x !~ /[(|]/ && $y !~ /[)|*+?]/;
    }
    return $out;
}

# Step 2: shunting-yard to postfix. Precedence: * + ? > . > |
sub to_postfix {
    my %prec = ('|' => 1, '.' => 2, '*' => 3, '+' => 3, '?' => 3);
    my ($out, @op) = ('');
    for my $c (split //, shift) {
        if ($c eq '(') { push @op, $c }
        elsif ($c eq ')') { $out .= pop @op while $op[-1] ne '('; pop @op }
        elsif (exists $prec{$c}) {
            $out .= pop @op while @op && $op[-1] ne '(' && $prec{ $op[-1] } >= $prec{$c};
            push @op, $c;
        }
        else { $out .= $c }
    }
    $out .= pop @op while @op;
    return $out;
}

# Step 3: Thompson construction. A fragment is [start, accept].
my @trans;            # [from, symbol, to]; symbol 'e' = epsilon
my $n = 0;
sub new_state { return $n++ }
sub edge { push @trans, [@_] }

my $infix = add_concat($regex);
my $postfix = to_postfix($infix);
my @stack;
for my $c (split //, $postfix) {
    if ($c eq '.') {
        my $b = pop @stack; my $a = pop @stack;
        edge($a->[1], 'e', $b->[0]);
        push @stack, [$a->[0], $b->[1]];
    } elsif ($c eq '|') {
        my $b = pop @stack; my $a = pop @stack;
        my ($s, $f) = (new_state(), new_state());
        edge($s, 'e', $a->[0]); edge($s, 'e', $b->[0]);
        edge($a->[1], 'e', $f); edge($b->[1], 'e', $f);
        push @stack, [$s, $f];
    } elsif ($c eq '*' || $c eq '+' || $c eq '?') {
        my $a = pop @stack;
        my ($s, $f) = (new_state(), new_state());
        edge($s, 'e', $a->[0]); edge($a->[1], 'e', $f);
        edge($a->[1], 'e', $a->[0]) if $c ne '?';      # loop back (repeat)
        edge($s, 'e', $f)           if $c ne '+';      # skip (zero times)
        push @stack, [$s, $f];
    } else {
        my ($s, $f) = (new_state(), new_state());
        edge($s, $c, $f);
        push @stack, [$s, $f];
    }
}
my ($start, $accept) = @{ $stack[0] };

print "Regex   : $regex\nExplicit: $infix\nPostfix : $postfix\n";
print "e-NFA has $n states, start = $start, accept = $accept\nTransitions:\n";
print "  $_->[0] --$_->[1]--> $_->[2]\n" for sort { $a->[0] <=> $b->[0] } @trans;

my %d;
push @{ $d{ $_->[0] }{ $_->[1] } }, $_->[2] for @trans;
sub eclose {
    my @st = @_; my %s = map { $_ => 1 } @st;
    while (defined(my $q = pop @st)) { for (@{ $d{$q}{e} // [] }) { push @st, $_ unless $s{$_}++ } }
    return keys %s;
}
sub accepts {
    my @S = eclose($start);
    for my $c (split //, shift) {
        my %nx; for my $q (@S) { $nx{$_} = 1 for @{ $d{$q}{$c} // [] } }
        @S = eclose(keys %nx);
    }
    return grep { $_ == $accept } @S;
}
print "\nSimulation (checked against Perl's regex engine):\n";
for my $w (@ARGV ? @ARGV : qw(abb aabb babb ab abba bbbabb)) {
    my $mine = accepts($w) ? 'ACCEPT' : 'REJECT';
    my $perl = $w =~ /^(?:$regex)$/ ? 'ACCEPT' : 'REJECT';
    printf "  %-8s %s (Perl: %s)\n", $w, $mine, $perl;
}
