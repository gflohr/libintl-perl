#! /usr/local/bin/perl -w

# vim: syntax=perl
# vim: tabstop=4

# Strings with the utf-8 flag on used to be rejected with the exception
# "Wide character", see https://github.com/gflohr/libintl-perl/issues/12.

use strict;

use Test;

use Locale::Recode;

my @tests = (
	# from, to, input, expected
	['UTF-8', 'ISO-8859-15', "\x{20ac}uro", "\xa4uro"],
	['utf-8', 'UTF-16BE', "\x{20ac}", "\x20\xac"],
	# This one is converted via INTERNAL.
	['UTF-8', 'ATARI-ST', "\x{e4}\x{3c0}", "\x84\xe3"],
	# Characters that also fit into one byte.
	['UTF-8', 'ISO-8859-1', flagged ("\xe4"), "\xe4"],
	# Other source encodings must not be affected by the flag.
	['ISO-8859-1', 'UTF-8', flagged ("\xe4"), "\xc3\xa4"],
	# Octets still work.
	['UTF-8', 'ISO-8859-15', "\xe2\x82\xacuro", "\xa4uro"],
);

plan tests => 2 * @tests;

foreach my $test (@tests) {
	my ($from, $to, $string, $expect) = @$test;

	my $cd = Locale::Recode->new (from => $from, to => $to);
	ok eval { $cd->recode ($string) };
	ok $string, $expect;
}

sub flagged {
	my ($string) = @_;

	utf8::upgrade ($string);

	return $string;
}
