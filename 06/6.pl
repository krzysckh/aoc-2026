use Modern::Perl "2022";
use strict;
use warnings;
use File::Slurp;
use Data::Printer;
use Storable qw(dclone);

no warnings;

my %M;

for (read_file 'input') {
  /(\d+)-((?:\d+,?)+)/;
  for (split ',', $2) {
    $M{$1}->{$_} = 1;
    $M{$_}->{$1} = 1;
  }
}

my (%L, @c);
sub recalculate {
  $a = shift;
  for (keys %M) {
    $L{$_} = scalar keys %{$M{$_}};
    push @c, $_ if $L{$_} == 2 and $a;
  }
}
recalculate 1;

my ($last, $begin, @A, $y, $x);
my @R = keys %M;
my $pt = $c[0];
# my $pt = 4;
$begin = $pt;
$x = $y = 0;

while (defined $pt) {
  undef $last;
  my @r;
  while (defined $pt) {
    @r = (@r, keys %{$M{$pt}});
    $A[$y][$x++] = $pt;
    my @l = keys %{$M{$pt}};
    if (defined $last and $y < 40) {
      my $fl = 0;
    jmp:
      delete $M{$_}->{$last} for keys %{$M{$last}};
      delete $M{$last}->{$pt};

      last if $fl;
      if (@l < 3) {
        $fl++;
        $last = $pt;
        goto jmp;
      }
    }

    $a = $pt;
    $pt =
      ($L{$l[0]} <= 3 and $l[0] != $last and $l[0] ~~ @R) ? $l[0] :
      ($L{$l[1]} <= 3 and $l[1] != $last and $l[1] ~~ @R) ? $l[1] :
      ($L{$l[2]} <= 3 and $l[2] != $last and $l[2] ~~ @R) ? $l[2]
      : undef;
    delete $M{$a}->{$pt};
    $last = $a;
  }
  @R = @r;
  recalculate;
  $x = 0; $y++;
  $begin = $pt = [sort {$L{$b} <=> $L{$a}} keys %{$M{$begin}}]->[0];
}

for (@c) {
  push @{$A[$y-1]}, $_ if $_ ~~ @R and not $_ ~~ $A[$y-1]
}

my $p = ~~(scalar @A / 2);
say $A[$p][$p];

sub rotL {
  my (@A) = @_;
  my @B;
  for my $i (0..@A-1) {
    for my $j (0..@A-1) {
      $B[@A-1-$j][$i] = $A[$i][$j]
    }
  }
  @B
}

sub swapV {
  my (@A) = @_;
  my @B;
  for my $i (0..@A-1) {
    for my $j (0..@A-1) {
      $B[$i][@A-1-$j] = $A[$i][$j]
    }
  }
  @B
}

sub swapH {
  my (@A) = @_;
  my @B;
  for my $i (0..@A-1) {
    for my $j (0..@A-1) {
      $B[$i][$j] = $A[$i][@A-1-$j]
    }
  }
  @B
}

sub find {
  my ($it, @A) = @_;
  for my $i (0..@A-1) {
    for my $j (0..@A-1) {
      return ($j, $i) if $A[$i][$j] == $it;
    }
  }
}

my %V = (1 => [47, 30],
         2 => [29, 59],
         3 => [56, 35]);

sub checkone {
  my ($it, @A) = @_;
  my ($x, $y) = find $it, @A;
  my ($rx, $ry) = @{$V{$it}};
  my ($dx, $dy) = ($rx-$x, $ry-$y);

  return [$dx, $dy]
}

sub check {
  my (@A) = @_;
  my @a = (checkone(1, @A),
           checkone(2, @A),
           checkone(3, @A));
  if (($a[0][0] == $a[1][0]) and ($a[1][0] == $a[2][0]) and
      ($a[0][1] == $a[1][1]) and ($a[1][1] == $a[2][1])) {
    return @{$a[0]}
  }
  return 0
}

my @f = ([\&swapH, \&swapV],
         [\&swapV, \&swapH],
         [\&rotL, \&swapH, \&swapV],
         [\&rotL, \&swapV, \&swapH],
         [\&rotL, \&rotL, \&swapH, \&swapV],
         [\&rotL, \&rotL, \&swapV, \&swapH],
         [\&rotL, \&rotL, \&rotL, \&swapH, \&swapV],
         [\&rotL, \&rotL, \&rotL, \&swapV, \&swapH]);

for (@f) {
  my @B = @{dclone \@A};
  for (@$_) {
    @B = $_->(@B);
    my ($dx, $dy) = check @B;
    if ($dx) {
      my ($x, $y) = find 2026, @B;
      printf "%d,%d\n", $dx+$x, $dy+$y;
      exit 0;
    }
  }
}
