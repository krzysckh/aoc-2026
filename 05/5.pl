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

struct Instruction => {
  t   => '$',
  arg => '@',
};

sub comp {
  my (@inst) = @_;
  my @res;
  for (@inst) {
    given ($_) {
      when (/\[(\d+)\]/)        { push @res, Instruction->new(t => LIT, arg => [$1]) }
      when (/\[\*(\d+)\]/)      { push @res, Instruction->new(t => MUL, arg => [$1]) }
      when (/\[\/(\d+)\]/)      { push @res, Instruction->new(t => DIV, arg => [$1]) }
      when (/\[(\d+)->(\d+)\]/) { push @res, Instruction->new(t => SUB, arg => [$1, $2]) }
      when (/\[oct\]/)          { push @res, Instruction->new(t => OCT) }
      when (/\[bksp\]/)         { push @res, Instruction->new(t => BAK) }
      default                   { die }
    }
  }
  @res
}

sub vm {
  my ($st, @code) = @_;

  for my $instr (@code) {
    given ($instr->t) {
      when (LIT) { $st .= $instr->arg->[0] }
      when (MUL) { $st *= $instr->arg->[0] }
      when (DIV) { $st = floor($st/$instr->arg->[0]) }
      when (SUB) { ($a, $b) = ($instr->arg->[0], $instr->arg->[1]);
                   $st =~ s/$a/$b/eeg }
      when (OCT) { $st = sprintf("%o", $st) }
      when (BAK) { $st = substr($st, 0, -1) }
      default    { die }
    }
  }

  0 + $st
}

my @in = split ' ', read_file 'input';
my @c = comp @in;

sub p1 {
  my (%M, $it, $sum);
  $it = tuples_with_repetition \@c, 3;
  $M{0+(vm 0, @$_)} = 1 while $_ = $it->next;

  $sum += $_ for keys %M;
  say $sum;
}

sub p2 {
  my (%M, $sum);
  sub recur;
  sub recur {
    my $v = shift;
    my @a;
    for (@c) {
      my $x = vm $v, ($_);
      push @a, $x unless $x > 9999;
    }
    for (@a) {
      if (not defined %M{$_}) {
        $M{$_} = 1;
        recur $_
      }
    }
  }

  recur 0;
  $sum += $_ for keys %M;

  say $sum;
}

p1 and p2
