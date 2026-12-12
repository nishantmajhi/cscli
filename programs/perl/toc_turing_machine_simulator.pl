#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 6: Turing Machines - recognizers and computing functions
# A general single-tape TM simulator printing instantaneous descriptions
# (tape with the state written before the scanned cell). Machines included:
# unary addition, binary increment, a^n b^n c^n recognizer and string copy.
# Run: perl -w toc_turing_machine_simulator.pl [machine input]   (default: demo all)
use strict;
use warnings;

my $BLANK = 'B';
# Rules: "state symbol" => [new_state, write, move(L/R/S)]
my %machines = (
    unary_addition => {
        desc => 'computes m+n: 1^m 0 1^n  ->  1^(m+n)',
        start => 'q0', accept => 'qf', samples => ['11011', '1110111', '01'],
        rules => {
            'q0 1' => ['q0', '1', 'R'], 'q0 0' => ['q1', '1', 'R'],   # replace separator by 1
            'q1 1' => ['q1', '1', 'R'], 'q1 B' => ['q2', 'B', 'L'],
            'q2 1' => ['q3', 'B', 'L'],                               # erase last 1
            'q3 1' => ['q3', '1', 'L'], 'q3 B' => ['qf', 'B', 'R'],
        } },
    binary_increment => {
        desc => 'adds 1 to a binary number',
        start => 'q0', accept => 'qf', samples => ['1011', '111', '0'],
        rules => {
            'q0 0' => ['q0', '0', 'R'], 'q0 1' => ['q0', '1', 'R'], 'q0 B' => ['q1', 'B', 'L'],
            'q1 1' => ['q1', '0', 'L'],                               # carry propagates
            'q1 0' => ['q2', '1', 'L'], 'q1 B' => ['qf', '1', 'S'],
            'q2 0' => ['q2', '0', 'L'], 'q2 1' => ['q2', '1', 'L'], 'q2 B' => ['qf', 'B', 'R'],
        } },
    anbncn => {
        desc => 'accepts { a^n b^n c^n | n >= 1 } by marking X, Y, Z',
        start => 'q0', accept => 'qf', samples => ['abc', 'aabbcc', 'aabbc', 'abcabc'],
        rules => {
            'q0 a' => ['q1', 'X', 'R'], 'q0 Y' => ['q4', 'Y', 'R'],
            'q1 a' => ['q1', 'a', 'R'], 'q1 Y' => ['q1', 'Y', 'R'], 'q1 b' => ['q2', 'Y', 'R'],
            'q2 b' => ['q2', 'b', 'R'], 'q2 Z' => ['q2', 'Z', 'R'], 'q2 c' => ['q3', 'Z', 'L'],
            'q3 a' => ['q3', 'a', 'L'], 'q3 b' => ['q3', 'b', 'L'], 'q3 Y' => ['q3', 'Y', 'L'],
            'q3 Z' => ['q3', 'Z', 'L'], 'q3 X' => ['q0', 'X', 'R'],
            'q4 Y' => ['q4', 'Y', 'R'], 'q4 Z' => ['q4', 'Z', 'R'], 'q4 B' => ['qf', 'B', 'S'],
        } },
    copy => {
        desc => 'copies w in {a,b}*: w -> w#w',
        start => 'q0', accept => 'qf', samples => ['ab', 'abb'],
        rules => {
            # first, append the separator #
            'q0 a' => ['q0', 'a', 'R'], 'q0 b' => ['q0', 'b', 'R'], 'q0 B' => ['q1', '#', 'L'],
            'q1 a' => ['q1', 'a', 'L'], 'q1 b' => ['q1', 'b', 'L'], 'q1 B' => ['q2', 'B', 'R'],
            # q2: pick the next unmarked symbol (mark a->X, b->Y)
            'q2 a' => ['ca', 'X', 'R'], 'q2 b' => ['cb', 'Y', 'R'], 'q2 #' => ['q5', '#', 'L'],
            (map { ("ca $_" => ['ca', $_, 'R'], "cb $_" => ['cb', $_, 'R']) } ('a', 'b', '#')),
            'ca B' => ['q3', 'a', 'L'], 'cb B' => ['q3', 'b', 'L'],
            (map { ("q3 $_" => ['q3', $_, 'L']) } ('a', 'b', '#')),
            'q3 X' => ['q2', 'X', 'R'], 'q3 Y' => ['q2', 'Y', 'R'],
            # q5: restore the marks X->a, Y->b
            'q5 X' => ['q5', 'a', 'L'], 'q5 Y' => ['q5', 'b', 'L'], 'q5 B' => ['qf', 'B', 'R'],
        } },
);

sub run_tm {
    my ($m, $input, $verbose) = @_;
    my %tape;
    my @c = split //, $input;
    $tape{$_} = $c[$_] for 0 .. $#c;
    my ($q, $head, $steps) = ($m->{start}, 0, 0);
    my $id = sub {
        my @k = (keys %tape, $head);
        my ($lo, $hi) = (sort { $a <=> $b } @k)[0, -1];
        my $s = '';
        for my $i ($lo .. $hi) { $s .= "[$q]" if $i == $head; $s .= $tape{$i} // $BLANK }
        $s =~ s/^B+(?=.)//; $s =~ s/(?<=.)B+$//;
        return $s;
    };
    print "    $steps: ", $id->(), "\n" if $verbose;
    while ($q ne $m->{accept} && $steps < 10000) {
        my $sym = $tape{$head} // $BLANK;
        my $r = $m->{rules}{"$q $sym"} or last;       # no rule: halt and reject
        ($q, $tape{$head}) = @$r[0, 1];
        $head += $r->[2] eq 'R' ? 1 : $r->[2] eq 'L' ? -1 : 0;
        $steps++;
        print "    $steps: ", $id->(), "\n" if $verbose;
    }
    my $out = join '', map { $tape{$_} } sort { $a <=> $b } keys %tape;
    $out =~ s/^B+|B+$//g;
    return ($q eq $m->{accept}, $out, $steps);
}

if (@ARGV == 2) {
    my $m = $machines{ $ARGV[0] } or die "unknown machine; choose: @{[sort keys %machines]}\n";
    my ($ok, $out, $n) = run_tm($m, $ARGV[1], 1);
    print $ok ? "ACCEPT/HALT" : "REJECT", " after $n steps, tape = $out\n";
    exit;
}
for my $name (sort keys %machines) {
    my $m = $machines{$name};
    print "=== $name: $m->{desc}\n";
    my $first = 1;
    for my $in (@{ $m->{samples} }) {
        print "  IDs for input $in:\n" if $first;
        my ($ok, $out, $n) = run_tm($m, $in, $first);
        printf "  input %-8s -> %-7s tape = %-12s (%d steps)\n", $in, $ok ? 'accept' : 'reject', $out, $n;
        $first = 0;
    }
    print "\n";
}
