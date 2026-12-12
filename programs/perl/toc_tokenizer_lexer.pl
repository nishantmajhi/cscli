#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Laboratory: Tokenizer / Lexer for a small language using Perl regex
# Each token class is a regular expression; the lexer repeatedly matches at
# the current position (\G with /gc), preferring keywords over identifiers
# and longest operators first, and reports line numbers and lexical errors.
# Run: perl -w toc_tokenizer_lexer.pl [file]   (built-in sample program if no file)
use strict;
use warnings;

my $src = @ARGV ? do { local $/; open my $fh, '<', $ARGV[0] or die "$ARGV[0]: $!\n"; <$fh> } : <<'SRC';
# compute factorial
int n = 5;
int fact = 1;
while (n > 1) {
    fact = fact * n;   // multiply
    n = n - 1;
}
if (fact >= 120 && n == 1) print "result: ", fact;
float pi = 3.14e0; x = @;
SRC

my %keywords = map { $_ => 1 } qw(int float if else while print return);
# Order matters: earlier rules win when two match at the same position.
my @rules = (
    [WHITESPACE => qr/[ \t]+/],
    [NEWLINE    => qr/\n/],
    [COMMENT    => qr{(?://|\#)[^\n]*}],
    [FLOAT      => qr/\d+\.\d+(?:[eE][+-]?\d+)?/],
    [INTEGER    => qr/\d+/],
    [STRING     => qr/"(?:[^"\\\n]|\\.)*"/],
    [IDENT      => qr/[A-Za-z_]\w*/],
    [RELOP      => qr/==|!=|<=|>=|<|>/],
    [LOGICAL    => qr/&&|\|\||!/],
    [ASSIGN     => qr/=/],
    [ARITH      => qr{[-+*/%]}],
    [PUNCT      => qr/[(){};,]/],
);

my ($line, @tokens, @errors, %count) = (1);
pos($src) = 0;
TOKEN: while (pos($src) < length $src) {
    for my $r (@rules) {
        my ($type, $re) = @$r;
        if ($src =~ /\G($re)/gc) {
            my $lex = $1;
            if ($type eq 'NEWLINE') { $line++; next TOKEN }
            next TOKEN if $type eq 'WHITESPACE' || $type eq 'COMMENT';
            $type = 'KEYWORD' if $type eq 'IDENT' && $keywords{$lex};
            push @tokens, [$line, $type, $lex];
            $count{$type}++;
            next TOKEN;
        }
    }
    $src =~ /\G(.)/gc;
    push @errors, "line $line: unexpected character '$1'";
}

printf "%-5s %-9s %s\n", 'LINE', 'TOKEN', 'LEXEME';
printf "%-5d %-9s %s\n", @$_ for @tokens;
print "\nToken counts: ", join(', ', map { "$_=$count{$_}" } sort keys %count), "\n";
print "Lexical errors:\n", map { "  $_\n" } @errors if @errors;
