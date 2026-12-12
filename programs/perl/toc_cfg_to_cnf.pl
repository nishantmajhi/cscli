#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: Chomsky Normal Form (CNF)
# Converts a CFG to CNF (every rule A -> BC or A -> a, plus S0 -> e if e is
# in the language) in the standard steps: START, DEL (e-rules), UNIT, TERM
# (replace terminals in long bodies) and BIN (break bodies longer than 2).
# Run: perl -w toc_cfg_to_cnf.pl
use strict;
use warnings;

# Bodies are arrays of symbols. Variables are words starting with uppercase.
my %G = (
    S => [[qw(A S A)], [qw(a B)]],
    A => [['B'], ['S']],
    B => [['b'], []],                    # [] is the empty body (epsilon)
);
my $start = 'S';
my @order = ('S', 'A', 'B');            # print order (new variables appended)

sub isvar { return $_[0] =~ /^[A-Z]/ }
sub body_str { my $b = shift; return @$b ? join(' ', @$b) : 'e' }
sub dedup {
    for my $v (keys %G) { my %s; $G{$v} = [ grep { !$s{ body_str($_) }++ } @{ $G{$v} } ] }
}
sub show {
    print shift, "\n";
    for my $v (grep { $G{$_} && @{ $G{$_} } } @order) { print "  $v -> ", join(' | ', map { body_str($_) } @{ $G{$v} }), "\n" }
    print "\n";
}
show('Original grammar:');

# START: new start symbol so that S0 never appears on a right side.
$G{S0} = [[$start]]; unshift @order, 'S0'; $start = 'S0';
show('START: add S0 -> S');

# DEL: remove e-rules (keep S0 -> e if S0 is nullable).
my %null; my $ch = 1;
while ($ch) { $ch = 0;
    for my $v (keys %G) { next if $null{$v};
        if (grep { !grep { !$null{$_} } @$_ } @{ $G{$v} }) { $null{$v} = $ch = 1 } } }
for my $v (keys %G) {
    my @new;
    for my $b (@{ $G{$v} }) {
        my @forms = ([]);
        for my $s (@$b) { @forms = map { $null{$s} ? ([@$_], [@$_, $s]) : ([@$_, $s]) } @forms }
        push @new, grep { @$_ } @forms;
    }
    push @new, [] if $v eq $start && $null{$start};
    $G{$v} = \@new;
}
dedup(); show('DEL: remove e-productions (nullable: ' . join(',', sort keys %null) . ')');

# UNIT: replace A -> B by A -> (bodies of B), using unit closure.
for my $v (keys %G) {
    my %r = ($v => 1); my @st = ($v);
    while (defined(my $x = pop @st)) {
        for my $b (@{ $G{$x} }) { push @st, $b->[0] if @$b == 1 && isvar($b->[0]) && !$r{ $b->[0] }++ }
    }
    $G{$v} = [ map { my $u = $_; grep { !(@$_ == 1 && isvar($_->[0])) } @{ $G{$u} } } sort keys %r ];
}
dedup(); show('UNIT: remove unit productions');

# TERM: in bodies of length >= 2 replace terminal a by new variable U_a -> a.
my %tv;
for my $v (keys %G) {
    for my $b (@{ $G{$v} }) {
        next if @$b < 2;
        for my $s (@$b) {
            next if isvar($s);
            my $n = 'U' . $s;
            unless ($tv{$n}++) { $G{$n} = [[$s]]; push @order, $n }
            $s = $n;
        }
    }
}
show('TERM: terminals in long bodies replaced');

# BIN: A -> X1 X2 ... Xk (k > 2) becomes A -> X1 A1, A1 -> X2 A2, ...
# The same tail always gets the same new variable.
my ($cnt, %tailvar) = (0);
for my $v (grep { $G{$_} } @order) {
    for my $body (@{ $G{$v} }) {
        my $cur = $body;
        while (@$cur > 2) {
            my @tail = splice @$cur, 1;
            my $key = "@tail";
            my $n = $tailvar{$key};
            unless ($n) {
                $n = $tailvar{$key} = 'X' . ++$cnt;
                $G{$n} = [[@tail]]; push @order, $n;
            }
            push @$cur, $n;
            $cur = $G{$n}[0];
        }
    }
}
show('BIN: bodies of length > 2 split - grammar is now in CNF');
