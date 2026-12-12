#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 2: Finite Automaton with Epsilon Transitions - Epsilon Closure
# Computes ECLOSE(q) for every state of an e-NFA (by depth-first search over
# e-edges) and simulates the e-NFA using the extended transition function
# delta_hat(q, wa) = ECLOSE( union of delta(p, a) for p in delta_hat(q, w) ).
# Run: perl -w toc_epsilon_closure.pl [string ...]
use strict;
use warnings;

# e-NFA for decimal numbers (Hopcroft Fig 2.18): optional sign, digits, a
# mandatory decimal point, digits; at least one digit before or after the point.
# 'e' is used as the epsilon label; 'd' stands for any digit.
my %delta = (
    q0 => { e => ['q1'], '+' => ['q1'], '-' => ['q1'] },
    q1 => { d => ['q1', 'q4'], '.' => ['q2'] },
    q2 => { d => ['q3'] },
    q3 => { d => ['q3'], e => ['q5'] },
    q4 => { '.' => ['q3'] },
    q5 => {},
);
my %final = (q5 => 1);

sub eclose {
    my @stack = @_;
    my %seen = map { $_ => 1 } @stack;
    while (defined(my $q = pop @stack)) {
        for my $p (@{ $delta{$q}{e} // [] }) {
            push @stack, $p unless $seen{$p}++;
        }
    }
    return sort keys %seen;
}

print "Epsilon closures:\n";
printf "  ECLOSE(%s) = {%s}\n", $_, join(',', eclose($_)) for sort keys %delta;
print "\n";

sub run {
    my $w = shift;
    my @S = eclose('q0');
    my @trace = ('{' . join(',', @S) . '}');
    for my $c (split //, $w) {
        my $sym = $c =~ /\d/ ? 'd' : $c;
        my %next;
        for my $q (@S) { $next{$_} = 1 for @{ $delta{$q}{$sym} // [] } }
        @S = eclose(keys %next);
        push @trace, '{' . join(',', @S) . '}';
    }
    return (scalar(grep { $final{$_} } @S), @trace);
}

for my $w (@ARGV ? @ARGV : ('3.14', '-.5', '+12.', '7', '1.2.3', '.')) {
    my ($acc, @trace) = run($w);
    printf "%-6s %-8s  %s\n", $w, $acc ? 'ACCEPT' : 'REJECT', join(' ', @trace);
}
