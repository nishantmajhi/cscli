#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Regular Expressions, Regular Operators and Algebraic Rules
# Shows union (+, written | in Perl), concatenation and Kleene star as Perl
# regexes, lists the language of each expression up to length 4, and checks
# algebraic laws such as (r*)* = r*, r(s+t) = rs+rt and (r+s)* = (r*s*)*.
# Run: perl -w toc_regex_operators.pl
use strict;
use warnings;

my @sigma = qw(a b);
my @all = ('');
{   my @lvl = ('');
    for (1 .. 4) { @lvl = map { my $w = $_; map { $w . $_ } @sigma } @lvl; push @all, @lvl }
}

# Language of a regex restricted to strings of length <= 4.
sub lang { my $re = shift; return grep { /^(?:$re)$/ } @all }
sub show { return join(' ', map { $_ eq '' ? 'e' : $_ } @_) || '(empty)' }

my @examples = (
    ['a|b',        'union: a + b'],
    ['ab',         'concatenation'],
    ['a*',         'Kleene star'],
    ['a+',         'positive closure a a*'],
    ['(a|b)*abb',  'strings ending in abb'],
    ['b*(ab*ab*)*', 'even number of a'],
    ['(a|b)*aa(a|b)*', 'contains aa'],
);
for my $e (@examples) {
    my ($re, $desc) = @$e;
    printf "%-18s %-22s : %s\n", $re, "($desc)", show(lang($re));
}

print "\nAlgebraic laws (checked on all strings of length <= 4):\n";
my @laws = (
    ['a|b',       'b|a',        'commutativity of +'],
    ['(ab)c?',    'a(bc?)',     'associativity of concatenation'],
    ['(a*)*',     'a*',         'idempotence of *'],
    ['a(b|a)',    'ab|aa',      'left distributivity'],
    ['(a|b)*',    '(a*b*)*',    '(r+s)* = (r*s*)*'],
    ['(a|b)*',    '(a*|b*)*',   '(r+s)* = (r*+s*)*'],
    ['a*a',       'aa*',        'r*r = rr*'],
    ['(ab)*a',    'a(ba)*',     'shifting rule (rs)*r = r(sr)*'],
    ['a*|b*',     '(a|b)*',     'FALSE law: r*+s* != (r+s)*'],
);
for my $l (@laws) {
    my ($r1, $r2, $name) = @$l;
    my $eq = show(lang($r1)) eq show(lang($r2));
    printf "  %-10s = %-10s %-32s %s\n", $r1, $r2, $name, $eq ? 'holds' : 'does NOT hold';
}
