#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Deterministic Finite Automata (DFA)
# DFA accepting binary strings that end with "01". q0 = nothing useful seen,
# q1 = last symbol was 0, q2 = last two symbols were 01 (final).
# Run: perl -w toc_dfa_ends_with_01.pl [string ...]
use strict;
use warnings;

my %delta = (
    q0 => { 0 => 'q1', 1 => 'q0' },
    q1 => { 0 => 'q1', 1 => 'q2' },
    q2 => { 0 => 'q1', 1 => 'q0' },
);
my %final = (q2 => 1);

# Extended transition function: delta_hat(q, wa) = delta(delta_hat(q, w), a)
sub delta_hat {
    my ($q, $w) = @_;
    return $q if $w eq '';
    my $a = substr($w, -1);
    my $prev = delta_hat($q, substr($w, 0, -1));
    return undef unless defined $prev && exists $delta{$prev}{$a};
    return $delta{$prev}{$a};
}

my @inputs = @ARGV ? @ARGV : qw(01 1101 0110 001 1 10 0101 111);
for my $w (@inputs) {
    my $q = delta_hat('q0', $w);
    my $res = (defined $q && $final{$q}) ? 'ACCEPTED' : 'REJECTED';
    printf "delta_hat(q0, %-6s) = %-4s => %s\n", $w, defined $q ? $q : 'dead', $res;
    # Cross-check with the equivalent regular expression (0+1)*01
    my $re = ($w =~ /^[01]*01$/) ? 'ACCEPTED' : 'REJECTED';
    warn "mismatch for $w\n" if $re ne $res;
}
print "\nAll results agree with the regular expression (0+1)*01.\n";
