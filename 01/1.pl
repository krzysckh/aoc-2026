use feature 'say';

my (%h, @l, $f);
open $f, "<", "input";
$h{0+$_}++ for <$f>;

@l = sort {$h{$a} <=> $h{$b}} keys %h;
$a = $l[0]*$l[1]*$l[2];
@l = reverse @l;

say $l[0]*$l[1]*$l[2];
say $a;
