use strict;
use warnings;
use Modern::Perl;
use File::Slurp;

sub mt {
  my ($R, $X) = @_;
  my @x = split '', $X;
  my @r = split '', substr($R x (@x/length($R) + 1), 0, @x);
  for my $j (0..@r-1) {
    if ($r[$j] eq '?' and $x[$j] ne '?') {
      my $i = $j;
      while ($i < @r) {
        $r[$i] = $x[$j];
        $i += length $R;
      }
    }
    return 0 unless ($r[$j] eq $x[$j]) or ($x[$j] eq '?');
  }
  return 1
}

sub match {
  my ($x) = @_;
  my (@R, @a);
  @a = split '', $x;

  for (@a) {
    push @R, $_;
    last if mt join('', @R), $x
  }

  return scalar @R;
}

my @l = split '\n', read_file('input');
my $sum;

$sum += match $_ for @l;
say $sum;

say match join '', @l;
