#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 4: Greibach Normal Form (GNF)
# Converts a CNF grammar to GNF (every rule A -> a B1 B2 ... Bk). Variables
# are ordered A1 < A2 < ...; (1) substitute so that Ai -> Aj... only when
# j > i, removing immediate left recursion with new variables Zi, then
# (2) back-substitute from the highest variable down so every body starts
# with a terminal. Finally checks a few strings are still derivable.
# Run: perl -w toc_cfg_to_gnf.pl
use strict;
use warnings;

# CNF grammar (textbook): A1 -> A2 A3, A2 -> A3 A1 | b, A3 -> A1 A2 | a
my @vars = qw(A1 A2 A3);
my %G = (
    A1 => [[qw(A2 A3)]],
    A2 => [[qw(A3 A1)], ['b']],
    A3 => [[qw(A1 A2)], ['a']],
);
my $start = 'A1';
my %CNF = map { $_ => [ map { [@$_] } @{ $G{$_} } ] } keys %G;   # keep a copy
my %idx = map { $vars[$_] => $_ } 0 .. $#vars;
my @newvars;

sub bstr { return join ' ', @{ $_[0] } }
sub show {
    print shift, "\n";
    for my $v (@vars, @newvars) { my %s; print "  $v -> ", join(' | ', grep { !$s{$_}++ } map { bstr($_) } @{ $G{$v} }), "\n" }
    print "\n";
}
show('CNF grammar (ordered A1 < A2 < A3):');

# Step 1: make every Ai -> Aj ... have j > i.
for my $i (0 .. $#vars) {
    my $Ai = $vars[$i];
    for my $j (0 .. $i - 1) {
        my $Aj = $vars[$j];
        $G{$Ai} = [ map { my $b = $_;
            $b->[0] eq $Aj ? (map { [@$_, @$b[1 .. $#$b]] } @{ $G{$Aj} }) : ($b) } @{ $G{$Ai} } ];
    }
    # remove immediate left recursion Ai -> Ai alpha | beta
    my @alpha = map { [@$_[1 .. $#$_]] } grep { $_->[0] eq $Ai } @{ $G{$Ai} };
    if (@alpha) {
        my @beta = grep { $_->[0] ne $Ai } @{ $G{$Ai} };
        my $Z = 'Z' . ($i + 1);
        push @newvars, $Z;
        $G{$Ai} = [ @beta, map { [@$_, $Z] } @beta ];        # Ai -> beta | beta Z
        $G{$Z}  = [ @alpha, map { [@$_, $Z] } @alpha ];      # Z -> alpha | alpha Z
    }
}
show('Step 1: substitutions and left-recursion removal (Ai -> Aj... only with j > i):');

# Step 2: back-substitution, highest variable first, then the Z variables.
for my $v ((reverse @vars), @newvars) {
    my $changed = 1;
    while ($changed) {
        $changed = 0;
        $G{$v} = [ map { my $b = $_;
            if ($b->[0] =~ /^[A-Z]/) { $changed = 1; map { [@$_, @$b[1 .. $#$b]] } @{ $G{ $b->[0] } } } else { $b } } @{ $G{$v} } ];
    }
}
show('Step 2: back-substitution - grammar is now in GNF:');

# Check: every body starts with a terminal followed only by variables.
my $ok = 1;
for my $v (keys %G) { for my $b (@{ $G{$v} }) { $ok = 0 if $b->[0] !~ /^[a-z]$/ || grep { !/^[A-Z]/ } @$b[1 .. $#$b] } }
print "GNF check: ", ($ok ? 'every rule is A -> a B1..Bk' : 'FAILED'), "\n";

# In GNF each step consumes exactly one terminal, so derivation of a string
# of length n takes exactly n steps: a simple top-down search terminates.
sub derives {
    my ($form, $w) = @_;
    return $w eq '' if !@$form;
    return 0 if @$form > length($w) || $w eq '';
    my ($first, @rest) = @$form;
    for my $b (@{ $G{$first} }) {
        next if $b->[0] ne substr($w, 0, 1);
        return 1 if derives([@$b[1 .. $#$b], @rest], substr($w, 1));
    }
    return 0;
}
# CYK on the original CNF grammar, to cross-check the GNF grammar.
sub cyk {
    my @w = split //, shift; my $n = @w; my %V;
    for my $i (0 .. $n - 1) { for my $v (keys %CNF) { $V{"$i,1"}{$v} = 1 if grep { @$_ == 1 && $_->[0] eq $w[$i] } @{ $CNF{$v} } } }
    for my $l (2 .. $n) { for my $i (0 .. $n - $l) { for my $k (1 .. $l - 1) { for my $v (keys %CNF) {
        $V{"$i,$l"}{$v} = 1 if grep { @$_ == 2 && $V{"$i,$k"}{ $_->[0] } && $V{ ($i + $k) . ',' . ($l - $k) }{ $_->[1] } } @{ $CNF{$v} };
    } } } }
    return $V{"0,$n"}{$start};
}
my @found; my $bad = 0; my @lvl = ('');
for my $len (1 .. 7) {
    @lvl = map { ($_ . 'a', $_ . 'b') } @lvl;
    for my $w (@lvl) {
        my $g = derives([$start], $w) ? 1 : 0;
        push @found, $w if $g;
        $bad++ if $g != (cyk($w) ? 1 : 0);
    }
}
print "Strings of length <= 7 derivable in GNF: @found\n";
print $bad ? "$bad disagreements with the CNF grammar!\n" : "Same strings as the original CNF grammar (checked with CYK).\n";
