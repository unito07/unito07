#!/usr/bin/perl
# Post-process the generated 3D contribution graph:
#  - drop the radar chart, the language pie chart and the stats line
#  - place the block field on a pixel sky inside a retro window frame
# Reads  profile-3d-contrib/profile-customize.svg
# Writes profile-3d-contrib/contributions.svg
use strict; use warnings;

my $src = 'profile-3d-contrib/profile-customize.svg';
my $dst = 'profile-3d-contrib/contributions.svg';
local $/; open(my $in, '<', $src) or die "$src: $!"; my $s = <$in>; close $in;

my ($count) = $s =~ /class="fill-strong">\s*(\d+)/;
my ($range) = $s =~ m{(\d{4}-\d\d-\d\d / \d{4}-\d\d-\d\d)};
$count //= ''; $range //= '';

# background, radar + pie, stats line
$s =~ s{<rect x="0" y="0" width="1280" height="850" class="fill-bg"></rect>}{};
$s =~ s{<g transform="translate\(980, 284\.5\)">.*?(?=<g>\s*<text style="font-size: 32px)}{}s;
$s =~ s{<g transform="translate\(40, 520\)">.*?(?=<g>\s*<text style="font-size: 32px)}{}s;
$s =~ s{<g>\s*<text style="font-size: 32px.*</g>\s*</svg>\s*$}{</svg>}s;

# nest the graph inside the window
my ($W, $TOP, $CH, $SB) = (1280, 46, 800, 40);
my $H = $TOP + $CH + $SB + 6;
$s =~ s{<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="850" viewBox="0 0 1280 850">}
       {<svg x="6" y="$TOP" width="1268" height="$CH" viewBox="0 50 1280 800" preserveAspectRatio="xMidYMid meet">};

# stepped pixel sky
my @sky = ('#2a70e0','#3680ea','#4690f0','#58a0f4','#6cb0f8','#84c2fb','#9fd2fd','#b6defe');
my $band = $CH / @sky; my $skyRects = '';
for my $i (0 .. $#sky) {
  $skyRects .= sprintf('<rect x="6" y="%.1f" width="1268" height="%.1f" fill="%s"/>', $TOP + $i * $band, $band + 1, $sky[$i]);
}

# pixel clouds
my @cloud = ('....####......','..########....','.###########..','##############','.############.');
sub cloud { my ($x, $y, $c) = @_; my $o = '';
  for my $r (0 .. $#cloud) { my $row = $cloud[$r];
    while ($row =~ /(#+)/g) { my $st = pos($row) - length($1);
      $o .= sprintf('<rect x="%d" y="%d" width="%d" height="%d" fill="%s"/>', $x + $st * $c, $y + $r * $c, length($1) * $c, $c, $r == $#cloud ? '#dbe9fb' : '#ffffff'); } }
  return $o; }
my $clouds = cloud(820, 110, 10) . cloud(1040, 210, 8) . cloud(640, 70, 6) . cloud(90, 560, 10) . cloud(330, 690, 8) . cloud(40, 730, 6);

my $ui = "font-family:Tahoma,'Segoe UI',Verdana,sans-serif";
my $sbY = $TOP + $CH;
my $out = <<"SVG";
<svg xmlns="http://www.w3.org/2000/svg" width="$W" height="$H" viewBox="0 0 $W $H">
<defs>
<linearGradient id="wbar" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3a8ef5"/><stop offset=".12" stop-color="#1f6ee6"/><stop offset=".85" stop-color="#0f55d0"/><stop offset="1" stop-color="#0a45b8"/></linearGradient>
<linearGradient id="wred" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f08a6c"/><stop offset="1" stop-color="#c9391a"/></linearGradient>
<linearGradient id="wbtn" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5a9cf8"/><stop offset="1" stop-color="#2262d8"/></linearGradient>
<clipPath id="wclip"><path d="M0 12 Q0 0 12 0 H@{[$W-12]} Q$W 0 $W 12 V$H H0 Z"/></clipPath>
</defs>
<g clip-path="url(#wclip)">
<rect width="$W" height="$H" fill="#0a45b8"/>
<rect width="$W" height="$TOP" fill="url(#wbar)"/>
<g shape-rendering="crispEdges">
<rect x="16" y="14" width="6" height="18" fill="#a6e06a"/><rect x="24" y="8" width="6" height="24" fill="#6cb83a"/><rect x="32" y="18" width="6" height="14" fill="#a6e06a"/>
$skyRects
$clouds
</g>
<text x="48" y="30" style="$ui;font-size:20px;font-weight:700" fill="#ffffff">contributions.exe</text>
<rect x="@{[$W-114]}" y="8" width="31" height="31" rx="4" fill="url(#wbtn)" stroke="#fff" stroke-width="1.5"/><rect x="@{[$W-106]}" y="28" width="12" height="4" fill="#fff"/>
<rect x="@{[$W-78]}" y="8" width="31" height="31" rx="4" fill="url(#wbtn)" stroke="#fff" stroke-width="1.5"/><rect x="@{[$W-70]}" y="16" width="15" height="14" fill="none" stroke="#fff" stroke-width="3"/>
<rect x="@{[$W-42]}" y="8" width="31" height="31" rx="4" fill="url(#wred)" stroke="#fff" stroke-width="1.5"/>
<path d="M@{[$W-34]} 16 l15 15 M@{[$W-19]} 16 l-15 15" stroke="#fff" stroke-width="3.4"/>
$s
<rect x="6" y="$sbY" width="1268" height="$SB" fill="#ece9d8"/>
<rect x="6" y="$sbY" width="1268" height="2" fill="#aca899"/>
<text x="24" y="@{[$sbY+27]}" style="$ui;font-size:19px" fill="#1c1c1c"><tspan style="font-weight:700" fill="#103a8f">$count</tspan> contributions in the last year</text>
<text x="@{[$W-24]}" y="@{[$sbY+27]}" text-anchor="end" style="$ui;font-size:17px" fill="#555555">$range</text>
</g>
</svg>
SVG
open(my $o, '>', $dst) or die "$dst: $!"; print $o $out; close $o;
print "wrote $dst ($count contributions)\n";
