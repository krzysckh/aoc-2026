use Modern::Perl "2022";
use strict;
use POSIX qw(floor);
use File::Slurp;
use Algorithm::Combinatorics qw(tuples_with_repetition);
use Class::Struct;

no warnings;

use constant {
  LIT => 0,
  MUL => 1,
  DIV => 2,
  SUB => 3,
  OCT => 4,
  BAK => 5,
};

struct Instr => {
  t   => '$',
  arg => '@',
};

sub parse {
  my (@inst) = @_;
  my @res;
  for (@inst) {
    given ($_) {
      when (/\[(\d+)\]/)        { push @res, Instr->new(t => LIT, arg => [$1]) }
      when (/\[\*(\d+)\]/)      { push @res, Instr->new(t => MUL, arg => [$1]) }
      when (/\[\/(\d+)\]/)      { push @res, Instr->new(t => DIV, arg => [$1]) }
      when (/\[(\d+)->(\d+)\]/) { push @res, Instr->new(t => SUB, arg => [$1, $2]) }
      when (/\[oct\]/)          { push @res, Instr->new(t => OCT) }
      when (/\[bksp\]/)         { push @res, Instr->new(t => BAK) }
      default                   { die }
    }
  }
  @res
}

sub vm {
  my ($st, $code) = @_;

  for my $instr (@$code) {
    given ($instr->t) {
      when (LIT) { $st .= $instr->arg->[0] }
      when (MUL) { $st *= $instr->arg->[0] }
      when (DIV) { $st = floor $st/$instr->arg->[0] }
      when (SUB) { ($a, $b) = @{$instr->arg}; $st =~ s/$a/$b/eeg }
      when (OCT) { $st = sprintf "%o", $st }
      when (BAK) { $st = substr $st, 0, -1 }
      default    { die }
    }
  }

  0 + $st
}

my @c = parse split ' ', read_file 'input';

sub p1 {
  my (%m, $it, $sum);

  $it = tuples_with_repetition \@c, 3;
  $m{vm 0, $_} = 1 while $_ = $it->next;

  $sum += $_ for keys %m;
  say $sum;
}

sub p2 {
  sub recur;
  sub recur {
    my ($v, $m) = @_;
    my @a;
    for (@c) {
      my $x = vm $v, [$_];
      push @a, $x unless $x > 9999;
    }
    for (@a) {
      if (not defined $m->{$_}) {
        $m->{$_} = 1;
        recur $_, $m;
      }
    }
  }

  my (%m, $sum);
  recur 0, \%m;

  $sum += $_ for keys %m;

  say $sum;
}

p1 and p2
