#!/usr/bin/perl
# Post-process the generated contribution graph: drop the language pie chart.
use strict; use warnings;
my $f = 'profile-3d-contrib/profile-customize.svg';
local $/; open(my $in, '<', $f) or die $!; my $s = <$in>; close $in;
$s =~ s{<g transform="translate\(40, 520\)">.*?(?=<g><text style="font-size: 32px)}{}s;
open(my $out, '>', $f) or die $!; print $out $s; close $out;
