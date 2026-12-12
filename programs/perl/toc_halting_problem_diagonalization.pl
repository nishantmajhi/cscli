#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 7: Undecidability - the Halting Problem and its proof by diagonalization
# Builds a finite table "program i accepts input w_j" for a few sample
# programs, then the diagonal program D (D accepts w_i iff program i does
# NOT accept w_i), which differs from every row. Then shows that a claimed
# halting decider H fails on the program built from it (self-reference).
# Run: perl -w toc_halting_problem_diagonalization.pl
use strict;
use warnings;

my @w = map { substr(sprintf('%b', $_), 1) } 1 .. 6;           # w1..w6
my @programs = (
    ['accepts all',         sub { 1 }],
    ['even length',         sub { length($_[0]) % 2 == 0 }],
    ['contains 1',          sub { $_[0] =~ /1/ }],
    ['ends with 0',         sub { $_[0] =~ /0$/ }],
    ['accepts nothing',     sub { 0 }],
    ['starts with 1',       sub { $_[0] =~ /^1/ }],
);

print "Table: entry (i, j) = 1 if program M_i accepts w_j\n       ";
printf "%-4s", $_ eq '' ? 'e' : $_ for @w;
print "\n";
for my $i (0 .. $#programs) {
    printf "M%-2d    ", $i + 1;
    printf "%-4s", ($programs[$i][1]->($w[$_]) ? 1 : 0) . ($_ == $i ? '*' : '') for 0 .. $#w;
    print "  $programs[$i][0]\n";
}
my @diag = map { $programs[$_][1]->($w[$_]) ? 0 : 1 } 0 .. $#programs;
print "\nD (complement of diagonal *) = @diag\n";
for my $i (0 .. $#programs) {
    printf "  D differs from M%d on w%d (%s)\n", $i + 1, $i + 1, $w[$i] eq '' ? 'e' : $w[$i];
}
print "So the language of D is not accepted by any machine in the list.\n\n";

# Halting problem: suppose H(P, x) returns 1 if P halts on x. Build
#   Paradox(P): if H(P, P) then loop forever else halt.
# Whatever H answers about Paradox(Paradox) is wrong.
my $paradox_halts_if = sub { my $h = shift; return !$h };  # Paradox halts iff H says it loops
for my $guess (1, 0) {
    my $H2 = sub { $guess };
    my $answer = $H2->('Paradox', 'Paradox');
    my $actual = $paradox_halts_if->($answer) ? 1 : 0;
    printf "If H(Paradox, Paradox) = %d (%s), Paradox actually %s -> H is wrong.\n",
        $answer, $answer ? 'halts' : 'loops', $actual ? 'halts' : 'loops forever';
}
print "Hence no Turing machine H can decide the halting problem.\n";
