# -*- Perl -*-
use Modern::Perl "2024";
use List::MoreUtils qw(firstidx);
use File::Slurp qw(read_file);
no warnings;

my ($s, @r, %M, $i, %c, @in) = ('roygbv');
@r = split '', $s;

for $a (@r) {
  my @R = (@r, @r);
  @R = splice @R, ++$i;
  for $b (@r) {
    $M{$a}->{$b} = 1 + firstidx { $_ eq $b } @R;
  }
}

sub run {
  my (@x) = (@_);
  my ($st, $N) = ('r', 0);

  for (@x) {
    $N += $M{$st}->{$_};
    $st = $_;
  }

  say $N;
}

@in = split '', read_file('input');

run @in;

$c{$_}++ for @in;
@in = (('r') x $c{r},
       ('v') x $c{v},
       ('b') x $c{b},
       ('g') x $c{g},
       ('y') x $c{y},
       ('o') x $c{o});

run @in
