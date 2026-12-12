#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 3: Applications of Regular Expressions - searching, extraction, substitution
# Demonstrates grep-style line search, extracting all matches with /g,
# capture groups, search-and-replace with s///, splitting text, and
# tokenizing a log file - typical uses of regular languages in practice.
# Run: perl -w toc_regex_applications.pl
use strict;
use warnings;

my $text = <<'TXT';
2024-05-01 10:22:13 ERROR db: connection refused (host=10.0.0.5)
2024-05-01 10:23:01 INFO  web: GET /index.html 200 512
2024-05-01 10:23:07 WARN  web: GET /admin 403 0
2024-05-02 08:00:00 INFO  mail: sent to hari@example.com and sita@tu.edu.np
2024-05-02 08:15:42 ERROR web: POST /login 500 0
TXT
my @lines = split /\n/, $text;

print "1. Lines containing ERROR (like grep ERROR):\n";
print "   $_\n" for grep { /\bERROR\b/ } @lines;

print "\n2. All e-mail addresses (global match //g):\n";
my @emails = $text =~ /([\w.+-]+@[\w-]+(?:\.[\w-]+)+)/g;
print "   $_\n" for @emails;

print "\n3. Capture groups - HTTP requests (method, path, status):\n";
for (@lines) {
    if (/(GET|POST)\s+(\S+)\s+(\d{3})/) { printf "   %-5s %-12s status %s\n", $1, $2, $3 }
}

print "\n4. Count of log levels using a hash:\n";
my %count;
$count{$_}++ for map { /\d\d:\d\d:\d\d\s+(\w+)/ ? $1 : () } @lines;
printf "   %-6s %d\n", $_, $count{$_} for sort keys %count;

print "\n5. Substitution s/// - reformat dates YYYY-MM-DD as DD/MM/YYYY and mask IPs:\n";
for my $l (@lines[0, 1]) {
    (my $c = $l) =~ s/(\d{4})-(\d\d)-(\d\d)/$3\/$2\/$1/;
    $c =~ s/\b\d{1,3}(?:\.\d{1,3}){3}\b/x.x.x.x/g;
    print "   $c\n";
}

print "\n6. Splitting on a regular expression (one or more non-word chars):\n";
my @words = split /\W+/, 'Theory, of   computation; regular-languages!';
print "   [", join('] [', @words), "]\n";

print "\n7. Non-regular check: balanced parentheses need a counter, not a pure regex.\n";
for my $s ('(()())', '(()', '())(') {
    my $d = 0; my $ok = 1;
    for (split //, $s) { $d += $_ eq '(' ? 1 : -1; $ok = 0 if $d < 0 }
    printf "   %-8s %s\n", $s, ($ok && $d == 0) ? 'balanced' : 'not balanced';
}
