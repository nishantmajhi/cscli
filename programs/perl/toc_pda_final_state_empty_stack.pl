#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 5: Conversion between PDA accepting by final state and by empty stack
# Starts with a PDA P_F for { a^n b^n } accepting by final state and builds
# P_N accepting by empty stack (new bottom X0, e-moves from final states to a
# draining state p), then converts P_N back to a final-state PDA. All three
# PDAs are run on the same strings by a general non-deterministic simulator.
# Run: perl -w toc_pda_final_state_empty_stack.pl
use strict;
use warnings;

# A PDA: start state, start stack symbol, final states, list of moves
# [state, input('' = e), top, next, push-list (top first)]
my $PF = { start => 'q0', z0 => 'Z', final => { q2 => 1 }, moves => [
    ['q0', 'a', 'Z', 'q0', ['A', 'Z']], ['q0', 'a', 'A', 'q0', ['A', 'A']],
    ['q0', 'b', 'A', 'q1', []],         ['q1', 'b', 'A', 'q1', []],
    ['q1', '',  'Z', 'q2', ['Z']],
] };

# Final state -> empty stack
sub to_empty_stack {
    my $P = shift;
    my @m = @{ $P->{moves} };
    push @m, ['p0', '', 'X0', $P->{start}, [$P->{z0}, 'X0']];        # new start
    for my $f (keys %{ $P->{final} }) {
        push @m, [$f, '', $_, 'p', []] for (stack_symbols($P), 'X0');  # go drain
    }
    push @m, ['p', '', $_, 'p', []] for (stack_symbols($P), 'X0');
    return { start => 'p0', z0 => 'X0', final => {}, moves => \@m };
}
# Empty stack -> final state
sub to_final_state {
    my $P = shift;
    my @m = @{ $P->{moves} };
    push @m, ['s0', '', 'Y0', $P->{start}, [$P->{z0}, 'Y0']];
    my %states = map { ($_->[0] => 1, $_->[3] => 1) } @{ $P->{moves} };
    push @m, [$_, '', 'Y0', 'sf', []] for sort keys %states;              # Y0 exposed
    return { start => 's0', z0 => 'Y0', final => { sf => 1 }, moves => \@m };
}
sub stack_symbols { my %s; for (@{ $_[0]{moves} }) { $s{ $_->[2] } = 1; $s{$_} = 1 for @{ $_->[4] } } return sort keys %s }

sub accepts {
    my ($P, $w, $by_empty) = @_;
    my @todo = [$P->{start}, $w, [$P->{z0}]];
    my %seen;
    while (my $id = pop @todo) {
        my ($q, $in, $st) = @$id;
        next if $seen{"$q|$in|@$st"}++ || @$st > length($in) + 4;
        return 1 if $in eq '' && ($by_empty ? !@$st : $P->{final}{$q});
        next unless @$st;
        for my $m (@{ $P->{moves} }) {
            next unless $m->[0] eq $q && $m->[2] eq $st->[0];
            if ($m->[1] eq '') { push @todo, [$m->[3], $in, [@{ $m->[4] }, @$st[1 .. $#$st]]] }
            elsif (substr($in, 0, 1) eq $m->[1]) { push @todo, [$m->[3], substr($in, 1), [@{ $m->[4] }, @$st[1 .. $#$st]]] }
        }
    }
    return 0;
}

my $PN  = to_empty_stack($PF);
my $PF2 = to_final_state($PN);
for my $pair (['P_N (empty stack)', $PN], ["P_F' (final state)", $PF2]) {
    print "$pair->[0] moves added by the construction:\n";
    for my $m (@{ $pair->[1]{moves} }[scalar @{ ($pair->[1] == $PN ? $PF : $PN)->{moves} } .. $#{ $pair->[1]{moves} }]) {
        printf "  delta(%s, %s, %s) contains (%s, %s)\n", $m->[0], $m->[1] eq '' ? 'e' : $m->[1], $m->[2], $m->[3], @{ $m->[4] } ? join('', @{ $m->[4] }) : 'e';
    }
    print "\n";
}
printf "%-8s %-12s %-12s %-12s\n", 'input', 'P_F', 'P_N', "P_F'";
for my $w ('ab', 'aabb', 'aaabbb', 'aab', 'abab', '') {
    printf "%-8s %-12s %-12s %-12s\n", $w eq '' ? 'e' : $w,
        map { $_ ? 'accept' : 'reject' } accepts($PF, $w, 0), accepts($PN, $w, 1), accepts($PF2, $w, 0);
}
