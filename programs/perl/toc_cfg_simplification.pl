#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: Simplification of CFG - nullable symbols, unit productions, useless symbols
# Applies the three classic simplifications in the safe order:
# (1) eliminate e-productions, (2) eliminate unit productions,
# (3) remove non-generating and then unreachable symbols.
# Run: perl -w toc_cfg_simplification.pl
use strict;
use warnings;

# Grammar: uppercase = variables, lowercase = terminals, 'e' = epsilon.
my %G = (
    S => ['AB', 'a', 'C'],
    A => ['aAA', 'e'],
    B => ['bBB', 'e', 'A'],
    C => ['cC'],                 # C never generates a terminal string: useless
    D => ['d'],                  # D is unreachable from S: useless
);
my $start = 'S';

sub show {
    my ($title, $g) = @_;
    print "$title\n";
    for my $v (sort { ($a ne $start) <=> ($b ne $start) || $a cmp $b } keys %$g) {
        my %u; my @b = sort { length($a) <=> length($b) || $a cmp $b } grep { !$u{$_}++ } @{ $g->{$v} };
        print "  $v -> ", join(' | ', @b), "\n" if @b;
    }
    print "\n";
}
show('Original grammar:', \%G);

# (1) Nullable variables: A is nullable if A -> e or A -> B1..Bk all nullable.
my %null;
my $ch = 1;
while ($ch) {
    $ch = 0;
    for my $v (keys %G) {
        next if $null{$v};
        if (grep { $_ eq 'e' || !/[^A-Z]/ && !grep { !$null{$_} } split // } @{ $G{$v} }) { $null{$v} = 1; $ch = 1 }
    }
}
print "Nullable variables: {", join(',', sort keys %null), "}\n";
my %G1;
for my $v (keys %G) {
    for my $body (grep { $_ ne 'e' } @{ $G{$v} }) {
        # every combination of keeping / dropping each nullable occurrence
        my @forms = ('');
        for my $c (split //, $body) {
            @forms = map { ($null{$c} ? ($_, $_ . $c) : ($_ . $c)) } @forms;
        }
        push @{ $G1{$v} }, grep { $_ ne '' } @forms;
    }
}
print "(S is nullable, so e is in L(G); the new grammar generates L(G) - {e}.)\n" if $null{$start};
show('After removing e-productions:', \%G1);

# (2) Unit pairs (A, B) where A =>* B using only unit productions.
my %G2;
for my $v (keys %G1) {
    my %reach = ($v => 1); my @st = ($v);
    while (defined(my $x = pop @st)) {
        for (grep { /^[A-Z]$/ } @{ $G1{$x} // [] }) { push @st, $_ unless $reach{$_}++ }
    }
    for my $u (keys %reach) { push @{ $G2{$v} }, grep { !/^[A-Z]$/ } @{ $G1{$u} // [] } }
}
show('After removing unit productions:', \%G2);

# (3a) Generating symbols
my %gen;
$ch = 1;
while ($ch) {
    $ch = 0;
    for my $v (keys %G2) {
        next if $gen{$v};
        if (grep { !grep { /[A-Z]/ && !$gen{$_} } split // } @{ $G2{$v} }) { $gen{$v} = 1; $ch = 1 }
    }
}
my %G3;
for my $v (grep { $gen{$_} } keys %G2) {
    $G3{$v} = [ grep { !grep { /[A-Z]/ && !$gen{$_} } split // } @{ $G2{$v} } ];
}
print "Non-generating variables removed: {", join(',', sort grep { !$gen{$_} } keys %G2), "}\n";

# (3b) Reachable symbols
my %reach = ($start => 1); my @st = ($start);
while (defined(my $x = pop @st)) {
    for my $c (map { split // } @{ $G3{$x} // [] }) { push @st, $c if $c =~ /[A-Z]/ && !$reach{$c}++ }
}
print "Unreachable variables removed: {", join(',', sort grep { !$reach{$_} } keys %G3), "}\n\n";
my %G4 = map { $_ => $G3{$_} } grep { $reach{$_} } keys %G3;
show('Simplified grammar:', \%G4);
