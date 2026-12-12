#!/usr/bin/perl
# Course: CSC262 Theory of Computation
# Unit 5: PDA accepting by empty stack - balanced brackets
# A one-state PDA: push on an opening bracket, pop on the matching closing
# bracket; accept when the input is consumed and the stack is empty
# (after popping the bottom marker Z0 with an e-move). Handles (), [], {}.
# Run: perl -w toc_pda_balanced_parentheses.pl [string ...]
use strict;
use warnings;

my %match = (')' => '(', ']' => '[', '}' => '{');

sub pda {
    my $w = shift;
    my @stack = ('Z0');
    my @trace;
    for my $c (split //, $w) {
        if ($c =~ /[(\[{]/) {
            push @stack, $c;
            push @trace, "read $c : push        stack = @stack";
        } elsif (exists $match{$c}) {
            if ($stack[-1] ne $match{$c}) { push @trace, "read $c : top is $stack[-1], no move -> halt"; return (0, @trace) }
            pop @stack;
            push @trace, "read $c : pop         stack = @stack";
        } else {
            push @trace, "read $c : not in alphabet -> halt"; return (0, @trace);
        }
    }
    if ($stack[-1] eq 'Z0') {
        pop @stack;
        push @trace, "e-move  : pop Z0      stack = (empty)";
        return (1, @trace);
    }
    push @trace, "end of input with stack = @stack";
    return (0, @trace);
}

for my $w (@ARGV ? @ARGV : ('(())', '{[()]}()', '([)]', '(()', '')) {
    my ($ok, @t) = pda($w);
    printf "\"%s\" : %s\n", $w, $ok ? 'ACCEPTED (empty stack)' : 'REJECTED';
    print "   $_\n" for @t;
    print "\n";
}
