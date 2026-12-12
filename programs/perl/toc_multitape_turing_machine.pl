#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 6: Multitape Turing Machines (and their equivalence with one-tape TMs)
# A two-tape TM that decides { w w^R } in O(n) steps: copy the input to
# tape 2, rewind tape 1, then compare tape 1 left-to-right with tape 2
# right-to-left. Prints both tapes for every configuration and the step
# count (linear, whereas a one-tape TM zig-zags and needs O(n^2) steps).
# Run: perl -w toc_multitape_turing_machine.pl [string ...]
use strict;
use warnings;

# rule: "state s1 s2" => [new state, write1, write2, move1, move2]
my %rules;
for my $x (qw(a b)) {
    $rules{"copy $x B"}  = ['copy', $x, $x, 'R', 'R'];
    for my $y (qw(a b)) {
        $rules{"rew $x $y"} = ['rew', $x, $y, 'L', 'S'];
        $rules{"cmp $x $y"} = ['cmp', $x, $y, 'R', 'L'] if $x eq $y;
    }
}
$rules{'copy B B'} = ['rew', 'B', 'B', 'L', 'L'];
$rules{"rew B $_"} = ['cmp', 'B', $_, 'R', 'S'] for qw(a b B);
$rules{'cmp B B'}  = ['acc', 'B', 'B', 'S', 'S'];

sub run {
    my ($w, $show) = @_;
    my @t1 = split //, $w;
    my ($q, $h1, $h2, $n) = ('copy', 0, 0, 0);
    # tapes are hashes indexed by position, so heads may move left of cell 0
    my %T1 = map { $_ => $t1[$_] } 0 .. $#t1; my %T2;
    my $pic = sub {
        my $line = sub { my ($T, $h) = @_; join '', map { my $c = $T->{$_} // 'B'; $_ == $h ? "[$c]" : " $c " } -1 .. length($w) };
        printf "  %3d %-5s T1:%s\n            T2:%s\n", $n, $q, $line->(\%T1, $h1), $line->(\%T2, $h2);
    };
    $pic->() if $show;
    while ($q ne 'acc') {
        my $r = $rules{ join ' ', $q, $T1{$h1} // 'B', $T2{$h2} // 'B' } or last;
        ($q, $T1{$h1}, $T2{$h2}) = @$r[0 .. 2];
        $h1 += { L => -1, R => 1, S => 0 }->{ $r->[3] };
        $h2 += { L => -1, R => 1, S => 0 }->{ $r->[4] };
        $n++;
        $pic->() if $show;
    }
    return ($q eq 'acc', $n);
}

my @inputs = @ARGV ? @ARGV : qw(abba ab aabbaa abab);
my ($ok, $n) = run($inputs[0], 1);
print "  => $inputs[0] ", $ok ? 'accepted' : 'rejected', " in $n steps\n\n";
for my $w (@inputs[1 .. $#inputs]) {
    ($ok, $n) = run($w, 0);
    printf "%-8s %-9s %3d steps (n = %d; an accepted input takes 3n+3 = %d)\n", $w, $ok ? 'accepted' : 'rejected', $n, length $w, 3 * length($w) + 3;
}
print "\nA k-tape TM can be simulated by a one-tape TM with 2k tracks, at most squaring the time.\n";
