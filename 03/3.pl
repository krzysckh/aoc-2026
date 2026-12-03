use Modern::Perl '2024';
use File::Slurp;
use warnings;
use strict;
use Data::Printer;

my @m = map {chomp; [split '', $_]} read_file 'input';
my %M;

for my $i (0..@m-1) {
  for my $j (0..@m-1) {
    $M{$i}->{$j} = 1 if $m[$i]->[$j] eq '#';
  }
}

my $s = 0;
for my $i (0..@m-1) {
  for my $j (0..@m-1) {
    for (1..@m-1) {
      $s++ if ($M{$i}->{$j}
          and $M{$i+$_}->{$j}
          and $M{$i+$_}->{$j+$_}
          and $M{$i}->{$j+$_});
    }
  }
}

say $s;

for my $i (0..@m-1) {
  for my $j (0..@m-1) {
    if ($M{$i}->{$j}) {
      for my $x (1..@m-$j) {
        for my $y (1..@m-$i) {
          $s++ if ($M{$i+$y}->{$j+$x}
                   and $M{$i+$x}->{$j-$y}
                   and $M{$i+$x+$y}->{$j+$x-$y});
        }
      }
    }
  }
}

say $s;
