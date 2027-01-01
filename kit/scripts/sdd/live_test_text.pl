#!/usr/bin/env perl
# Used by traceability.sh. Reads test file paths on stdin and prints, tab-separated:
#   LIVE <rule ID>            the ID is in live test code
#   DEAD <rule ID> <file:line> the ID is only in a comment or a skipped test there
# Comments are removed in every known language. Skips are recognised when unconditional:
#   Dart   skip: true | 'reason' on test/group, file-level @Skip
#   JS/TS  .skip .todo .fixme, xit/xtest/xdescribe, { skip: true }
#   Python @pytest.mark.skip, @unittest.skip, pytestmark = pytest.mark.skip
# AUTH_R001 counts as AUTH-R001, for languages where a test is named by its function.
use strict; use warnings;

my %C = map { $_ => 1 } qw(dart js jsx mjs cjs ts tsx mts cts java kt kts swift go rs cs c cc cpp h m scala groovy php);
my %HASH = map { $_ => 1 } qw(py rb sh bash ex exs pl yaml yml feature);
my %HTML = map { $_ => 1 } qw(html htm vue svelte xml);
my $ID = qr/(?<![A-Za-z0-9-])[A-Z]+[-_]R\d+(?!\d)/;
sub ids { map { tr/_/-/r } $_[0] =~ /($ID)/g }

sub blank { my $s = shift; $s =~ s/[^\n]/ /g; $s }
sub mask { my $s = shift; $s =~ s/[^\n]/"/g; $s }    # a string stays visible as "something here"

# Returns (text without comments, same text also without string contents); lengths are kept.
sub c_like {
  my ($s, $ext) = @_; my ($live, $code) = ('', ''); my $js = $ext =~ /^[mc]?[jt]sx?$/;
  my $both = sub { $live .= $_[0]; $code .= $_[0] };
  my $str = sub { $live .= $_[0]; $code .= mask($_[0]) };
  my @stack;    # open string delimiters whose ${ } we are inside: [delimiter, brace depth]
  my $in;       # delimiter of the string being read
  for ($s) {
    pos($_) = 0;
    while (pos($_) < length) {
      if (defined $in) {
        my $q = quotemeta $in;
        if ($in !~ /^r/ && /\G\\./gcs) { $str->($&) }
        elsif ($in !~ /^r/ && ($in eq '`' || $ext =~ /^(?:dart|kt|kts|groovy)$/) && /\G\$\{/gc) { $str->($&); push @stack, [ $in, 0 ]; undef $in }
        elsif (do { (my $d = $in) =~ s/^r//; /\G\Q$d\E/gc }) { $str->($&); undef $in }
        elsif ($in =~ /^r?['"]$/ && /\G\n/gc) { $both->("\n"); undef $in }
        else { /\G./gcs; $str->($&) }
        next;
      }
      if (m{\G//[^\n]*}gc) { $both->(blank($&)) }
      elsif (m{\G/\*}gc) {
        my $from = $-[0]; my $depth = 1;
        while ($depth && m{\G.*?(/\*|\*/)}gcs) { $1 eq '*/' ? $depth-- : ($ext =~ /^(?:dart|kt|kts|swift|rs|scala)$/ && $depth++) }
        pos($_) = length if $depth;
        $both->(blank(substr($_, $from, pos($_) - $from)));
      }
      elsif ($ext eq 'php' && /\G#[^\n]*/gc) { $both->(blank($&)) }
      elsif ($ext eq 'dart' && /\G(?<!\w)r('''|"""|'|")/gc) { $str->($&); $in = "r$1" }
      elsif ($ext =~ /^(?:dart|kt|kts|swift|java|scala|groovy|cs)$/ && /\G('''|""")/gc) { $str->($&); $in = $1 }
      elsif ($ext =~ /^(?:kt|kts|scala)$/ && /\G`[^`\n]*`/gc) { $str->($&) }
      elsif ($ext eq 'rs' && /\G'(?=\w+\b(?!'))/gc) { $both->($&) }
      elsif (/\G(['"`])/gc) { $str->($&); $in = $1 }
      elsif ($js && m{\G/} && substr($code, -200) =~ /(?:^|[(,=:\[!&|?{};\n]|\breturn)\s*$/ && m{\G/(?![/*])(?:\\.|\[(?:\\.|[^\]\\\n])*\]|[^/\\\[\n])+/\w*}gc) { $str->($&) }
      elsif (@stack && /\G\{/gc) { $stack[-1][1]++; $both->('{') }
      elsif (@stack && /\G\}/gc) { if ($stack[-1][1]-- == 0) { $in = (pop @stack)->[0]; $str->('}') } else { $both->('}') } }
      elsif (/\G[\w\s]+/gc) { $both->($&) }
      else { /\G./gcs; $both->($&) }
    }
  }
  ($live, $code);
}

sub hash_like {
  my ($s, $ext) = @_; my ($live, $code) = ('', '');
  for ($s) {
    pos($_) = 0;
    while (pos($_) < length) {
      if ($ext eq 'py' && /\G('''|""").*?(?:\1|\z)/gcs) { $live .= $&; $code .= blank($&) }
      elsif ($ext ne 'feature' && /\G(['"])(?:\\.|(?!\1)[^\\\n])*\1/gcs) { $live .= $&; $code .= blank($&) }
      elsif (/\G(?<![^\s;(\[{,])#(?!\{)[^\n]*/gc || ($ext eq 'py' && /\G#[^\n]*/gc)) { $live .= blank($&); $code .= blank($&) }
      else { /\G./gcs; $live .= $&; $code .= $& }
    }
  }
  ($live, $code);
}

# End of the call whose "(" is at $at, including chained calls: skip.each(...)('name', ...).
sub call_end {
  my ($code, $at) = @_;
  for ($code) { pos($_) = $at; 1 while /\G\s*(\((?:[^()]++|(?1))*\))/gc; return pos($_) // length }
}

sub drop_skipped {
  my ($live, $code, $ext) = @_; my @cut;
  if ($ext eq 'dart') {
    return blank($live) if $code =~ /^\s*\@Skip\b/m;
  }
  if ($ext =~ /^[mc]?[jt]sx?$/) {
    while ($code =~ /(?:\.(?:skip|todo|fixme)\b(?:\s*\.\s*\w+)*|(?<![\w.\$])x(?:it|test|describe|context|specify)\b(?:\s*\.\s*\w+)*)\s*(?=\()/g) { push @cut, [ $-[0], call_end($code, $+[0]) ] }
  }
  if ($ext eq 'dart' || $ext =~ /^[mc]?[jt]sx?$/) {
    my @open;
    while ($code =~ /([(\[{])|([)\]}])|\bskip\s*:\s*/g) {
      if (defined $1) { push @open, [ $1, $-[0] ]; next }
      if (defined $2) { pop @open; next }
      next unless substr($live, $+[0]) =~ /^(?:true\b|r?['"])/ && @open;
      my $o = $open[-1];
      if ($ext ne 'dart') { next unless $o->[0] eq '{' && @open > 1; $o = $open[-2] }
      push @cut, [ $o->[1], call_end($code, $o->[1]) ] if $o->[0] eq '(';
    }
  }
  if ($ext eq 'py') {
    return blank($live) if $code =~ /^pytestmark\s*=\s*\[?\s*pytest\.mark\.skip\b/m;
    # Decorators (possibly spanning lines) + the def/class and its indented body.
    while ($code =~ /^([ \t]*)((?:\@[^\n]*\n(?:(?!\1(?:\@|def\b|class\b|async\b))[^\n]*\n)*)+)\1(?:async[ \t]+)?(?:def|class)\b[^\n]*(?:\n(?:\1[ \t]+[^\n]*|[ \t]*(?=\n|\z)|\1\)[^\n]*))*/mg) {
      my ($from, $to, $deco) = ($-[0], $+[0], $2);
      if ($deco =~ /\@(?:pytest\.mark\.|unittest\.)?skip\b/) { push @cut, [ $from, $to ] } else { pos($code) = $+[2] }
    }
  }
  substr($live, $_->[0], $_->[1] - $_->[0]) = blank(substr($live, $_->[0], $_->[1] - $_->[0])) for @cut;
  $live;
}

while (my $file = <STDIN>) {
  chomp $file;
  open(my $f, '<', $file) or die "live_test_text.pl: cannot read $file: $!\n";
  my $src = do { local $/; <$f> }; next unless defined $src && $src =~ $ID;
  my ($ext) = $file =~ /\.(\w+)$/; $ext = lc($ext // '');
  my $live = $src;
  if ($C{$ext}) { $live = drop_skipped(c_like($src, $ext), $ext) }
  elsif ($HASH{$ext}) { $live = drop_skipped(hash_like($src, $ext), $ext) }
  elsif ($HTML{$ext}) {
    $live =~ s/(<!--.*?(?:-->|\z))/blank($1)/gse;
    $live =~ s{(<script\b[^>]*>)(.*?)(</script>)}{my ($a, $b, $c) = ($1, $2, $3); $a . (c_like($b, 'js'))[0] . $c}gsie;
  }
  my %live = map { $_ => 1 } ids($live);
  print "LIVE\t$_\n" for sort keys %live;
  my $line = 0; my %dead;
  for my $l (split /\n/, $src) { $line++; for my $id (ids($l)) { $dead{$id} //= $line unless $live{$id} } }
  print "DEAD\t$_\t$file:$dead{$_}\n" for sort keys %dead;
}
