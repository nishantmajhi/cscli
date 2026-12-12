#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 7: Intractability - Satisfiability (SAT), Cook's theorem, complexity classes
# SAT is in NP: a proposed assignment (certificate) is VERIFIED in polynomial
# time, but the obvious deterministic algorithm tries all 2^n assignments.
# Shows both the verifier and the exponential search on CNF formulas.
# Run: perl -w toc_sat_brute_force.pl
use strict;
use warnings;

# A CNF formula: list of clauses; literal k means x_k, -k means NOT x_k.
my @formulas = (
    { name => '(x1 v ~x2) ^ (~x1 v x3) ^ (x2 v x3) ^ (~x3 v ~x2)', vars => 3,
      cnf => [[1, -2], [-1, 3], [2, 3], [-3, -2]] },
    { name => '(x1) ^ (~x1 v x2) ^ (~x2)', vars => 2, cnf => [[1], [-1, 2], [-2]] },
);

# Polynomial-time verifier: O(size of formula)
sub verify {
    my ($cnf, $assign) = @_;
    for my $clause (@$cnf) {
        return 0 unless grep { $_ > 0 ? $assign->[$_] : !$assign->[-$_] } @$clause;
    }
    return 1;
}

for my $f (@formulas) {
    print "Formula: $f->{name}\n";
    my ($tried, $sol) = (0);
    for my $mask (0 .. 2**$f->{vars} - 1) {          # 2^n candidate certificates
        my @a = (undef, map { ($mask >> ($_ - 1)) & 1 } 1 .. $f->{vars});
        $tried++;
        if (verify($f->{cnf}, \@a)) { $sol = \@a; last }
    }
    if ($sol) {
        print "  SATISFIABLE: ", join(', ', map { "x$_=" . ($sol->[$_] ? 'T' : 'F') } 1 .. $f->{vars}),
              "  (after $tried of ", 2**$f->{vars}, " assignments)\n\n";
    } else {
        print "  UNSATISFIABLE: all $tried assignments fail\n\n";
    }
}

print "Growth of the brute-force search:\n";
printf "  n = %2d variables -> %20.0f assignments\n", $_, 2**$_ for 10, 20, 40, 60;
print "\nCook's theorem: SAT is NP-complete, so a polynomial algorithm for SAT\n",
      "would give one for every problem in NP (P = NP would follow).\n";
