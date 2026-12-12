#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 1: Basic Foundations - Alphabets, Strings and Languages
# Demonstrates powers of an alphabet (Sigma^k), Kleene closure (Sigma*) and
# positive closure (Sigma+) up to a length bound, plus string operations:
# length, reverse, concatenation, prefixes, suffixes and substrings.
# Run: perl -w toc_alphabet_strings_languages.pl
use strict;
use warnings;

my @sigma = ('0', '1');

# Sigma^k: all strings of length exactly k over the alphabet.
sub power_of_alphabet {
    my ($k, @alpha) = @_;
    my @result = ('');                 # Sigma^0 = { epsilon }
    for (1 .. $k) {
        @result = map { my $w = $_; map { $w . $_ } @alpha } @result;
    }
    return @result;
}

sub show { my @s = @_; return '{ ' . join(', ', map { $_ eq '' ? 'e' : $_ } @s) . ' }'; }

print "Alphabet Sigma = ", show(@sigma), "\n\n";
for my $k (0 .. 3) {
    my @p = power_of_alphabet($k, @sigma);
    printf "Sigma^%d (%d strings) = %s\n", $k, scalar @p, show(@p);
}

my $bound = 2;
my @kleene   = map { power_of_alphabet($_, @sigma) } 0 .. $bound;
my @positive = map { power_of_alphabet($_, @sigma) } 1 .. $bound;
print "\nSigma*  (length <= $bound) = ", show(@kleene), "\n";
print "Sigma+  (length <= $bound) = ", show(@positive), "\n";
print "(e denotes the empty string epsilon; Sigma+ = Sigma* - {e})\n\n";

# String operations
my ($x, $y) = ('abc', 'ba');
print "x = $x, y = $y\n";
print "|x|            = ", length($x), "\n";
print "reverse(x)     = ", scalar reverse($x), "\n";
print "xy             = ", $x . $y, "\n";
print "yx             = ", $y . $x, "  (concatenation is not commutative)\n";
print "x e = e x = x  : ", ($x . '' eq $x ? 'true' : 'false'), "\n";

my @prefixes = map { substr($x, 0, $_) } 0 .. length $x;
my @suffixes = map { substr($x, $_) } 0 .. length $x;
my %seen;
my @substrings = grep { !$seen{$_}++ }
    ('', map { my $i = $_; map { substr($x, $i, $_) } 1 .. length($x) - $i } 0 .. length($x) - 1);
print "prefixes(x)    = ", show(@prefixes), "\n";
print "suffixes(x)    = ", show(@suffixes), "\n";
print "substrings(x)  = ", show(@substrings), "\n\n";

# Languages are sets of strings; a language can be finite or infinite.
my @L1 = ('0', '01');
my @L2 = ('1', '10');
my @concat = map { my $u = $_; map { $u . $_ } @L2 } @L1;
my %u = map { $_ => 1 } @L1, @L2;
print "L1 = ", show(@L1), ", L2 = ", show(@L2), "\n";
print "L1 U L2 = ", show(sort keys %u), "\n";
print "L1 L2   = ", show(@concat), "\n";
print "Empty language {} has no strings; {e} has exactly one string (epsilon).\n";
