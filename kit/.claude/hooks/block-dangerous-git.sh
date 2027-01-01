#!/bin/bash
# PreToolUse(Bash) guard — enforces .claude/skills/commit/SKILL.md mechanically.
# Blocks destructive / never-without-approval git and gh commands. Exit 2 = blocked.
# Branch lists come from scripts/sdd/sdd.conf (PROTECTED_BRANCHES, COMMIT_BLOCKED_BRANCHES).
#
# The command is split into shell words, so quoted text and heredoc bodies (commit messages)
# are not mistaken for commands, and a bare `git push` is judged by the current branch.
# Limits: it can't see inside script files, other programs, or variables. It is a guard
# against slips; the real boundary is branch protection on the git host.
# Based on mattpocock/skills git-guardrails-claude-code (MIT, © 2026 Matt Pocock).

INPUT=$(cat)
case "$INPUT" in *git*|*gh*) ;; *) exit 0 ;; esac

refuse() { echo "BLOCKED by .claude/hooks/block-dangerous-git.sh: $1" >&2; exit 2; }
command -v perl >/dev/null 2>&1 || refuse "perl is missing, so git commands can't be checked. Install perl."
command -v jq >/dev/null 2>&1 || refuse "jq is missing, so git commands can't be checked. Install jq."
HOOK_COMMAND=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null) || refuse "unreadable hook input."
[ -z "$HOOK_COMMAND" ] && exit 0
HOOK_CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"
[ -d "$HOOK_CWD" ] || HOOK_CWD="$PROJECT_DIR"
PROTECTED_BRANCHES="main dev"
COMMIT_BLOCKED_BRANCHES="main"
# shellcheck source=/dev/null
[ -f "$PROJECT_DIR/scripts/sdd/sdd.conf" ] && source "$PROJECT_DIR/scripts/sdd/sdd.conf" >/dev/null 2>&1
export HOOK_COMMAND HOOK_CWD PROTECTED_BRANCHES COMMIT_BLOCKED_BRANCHES

perl - <<'PL'
use strict; use warnings;
open(my $err, '>&', \*STDERR); open(STDERR, '>', '/dev/null');

sub block {
  print $err "BLOCKED by .claude/hooks/block-dangerous-git.sh: $_[0]. Per .claude/skills/commit/SKILL.md this needs the user's explicit approval — ask the user to run it in their own terminal.\n";
  exit 2;
}
sub matcher { my @re = map { my $q = quotemeta; $q =~ s/\\\*/.*/g; $q } split ' ', shift; my $r = join '|', @re; @re ? qr/^(?:$r)$/ : qr/(?!)/ }
my $PROT = matcher($ENV{PROTECTED_BRANCHES}); my $NOCOMMIT = matcher($ENV{COMMIT_BLOCKED_BRANCHES});
my @PROT = split ' ', $ENV{PROTECTED_BRANCHES};

my $dir = $ENV{HOOK_CWD};
my %cur;    # dir => possible current branches (a checkout earlier in the command changes it)
sub gitq { open(my $f, '-|', 'git', '-C', $dir, @_) or return ''; local $/; my $o = <$f>; close $f; $o = '' unless defined $o; $o =~ s/\n+\z//; $o }
sub branches { $cur{$dir} ||= [ gitq('symbolic-ref', '--short', '-q', 'HEAD') ]; @{ $cur{$dir} } }

# Commands inside $( ) and backticks.
sub substitutions {
  my ($t) = @_; my @s;
  while ($t =~ /\$(\((?:[^()]++|(?1))*\))/g) { push @s, substr($1, 1, -1) }
  while ($t =~ /`([^`]*)`/g) { push @s, $1 }
  @s;
}

# Heredoc bodies are data, unless a shell reads them.
sub strip_heredocs {
  my ($t) = @_; my @subs; my $from = 0;
  while (substr($t, $from) =~ /(?<!<)<<-?[ \t]*(['"\\]?)([\w.-]+)['"]?([^\n]*)\n/) {
    my ($quoted, $tag, $at, $body) = ($1, $2, $from + $-[0], $from + $+[0]);
    my $line = substr($t, 0, $body); $line =~ s/\n\z//; $line =~ s/.*\n//s;
    if ($line !~ m{(?:^|[\s;&|(/])(?:ba|z|da|k)?sh(?=\s|$)} && substr($t, $body) =~ /^(.*?)^\t*\Q$tag\E[ \t]*(?=\n|\)|\z)/ms) {
      push @subs, substitutions($1) unless $quoted;
      substr($t, $body, $+[0]) = '';
    }
    $from = $body;
  }
  ($t, @subs);
}

# Text → list of [separator after, words…]. Redirections are dropped.
sub split_commands {
  my ($t, $subs) = @_; my (@out, @w, $word, $drop);
  my $end_word = sub { if (defined $word) { $drop ? ($drop = 0) : push @w, $word } undef $word };
  my $end_cmd = sub { $end_word->(); $drop = 0; push @out, [ $_[0], @w ] if @w; @w = () };
  for ($t) {
    while (1) {
      if (/\G\\\n/gc) { }
      elsif (/\G\\(.)/gcs) { $word .= $1 }
      elsif (/\G\$?'((?:[^'])*)'/gc) { $word .= $1 }
      elsif (/\G"((?:\$(\((?:[^()]++|(?2))*\))|[^"\\\$]++|\$|\\.)*)"/gcs) { my $q = $1; push @$subs, substitutions($q); $q =~ s/\\\n//g; $q =~ s/\\(["\\\$`])/$1/g; $word .= $q }
      elsif (/\G\$(\((?:[^()]++|(?1))*\))/gc) { push @$subs, substr($1, 1, -1); $word .= '$()' }
      elsif (/\G`([^`]*)`/gc) { push @$subs, $1; $word .= '$()' }
      elsif (/\G[ \t\r]+/gc) { $end_word->(); /\G#[^\n]*/gc }
      elsif (/\G&?(?:>>?|<<?<?)[&|-]?/gc) { undef $word if defined $word && $word =~ /^\d+$/; $end_word->(); $drop = 1 }
      elsif (/\G(&&|\|\||[;&|\n()])/gc) { $end_cmd->($1); /\G#[^\n]*/gc }
      elsif (/\G([^\s\\'"\$`<>;&|()]+|.)/gcs) { $word .= $1 }
      else { last }
    }
  }
  $end_cmd->('');
  @out;
}

my $TEXT = qr/^(?:echo|printf|grep|egrep|fgrep|rg|cat|man|which|type|sed|awk|perl|python3?|ls|head|tail|less|jq)$/;
sub analyze {
  my ($text, $depth) = @_; return if $depth > 8;
  my ($t, @subs) = strip_heredocs($text);
  for my $c (split_commands($t, \@subs)) {
    my ($sep, @w) = @$c;
    shift @w while @w && $w[0] =~ /^(?:\w+=.*|[!{}]|then|do|else|elif|if|while|until|time)$/s;
    next unless @w;
    (my $first = $w[0]) =~ s{.*/}{}s;
    next if $first =~ $TEXT;
    if ($first eq 'cd' && defined $w[1]) { my $d = $w[1] =~ m{^/} ? $w[1] : "$dir/$w[1]"; $dir = $d if -d $d; next }
    for my $i (0 .. $#w) {
      (my $b = $w[$i]) =~ s{.*/}{}s; my @rest = @w[$i + 1 .. $#w];
      if ($b eq 'git') { git($depth, $sep, @rest); last }
      if ($b eq 'gh') { gh(@rest); last }
      if ($b eq 'eval') { analyze("@rest", $depth + 1); last }
      if ($b =~ /^(?:ba|z|da|k)?sh$/) {
        for my $j (0 .. $#rest - 1) { if ($rest[$j] =~ /^-\w*c$/) { analyze($rest[$j + 1], $depth + 1); last } last if $rest[$j] !~ /^-/ }
        last;
      }
    }
  }
  analyze($_, $depth + 1) for @subs;
}

sub gh {
  my @a = @_; my @pos;
  while (@a) { my $x = shift @a; if ($x =~ /^(?:-R|--repo)$/) { shift @a } elsif ($x !~ /^-/) { push @pos, $x } last if @pos == 2 }
  block('gh pr merge; merging is the user\'s step') if "@pos" eq 'pr merge';
  block('merging through the GitHub API') if @pos && $pos[0] eq 'api' && "@_" =~ /(?:-X ?|--method[ =])(?:PUT|POST)\b/i && grep { m{/pulls/\d+/merge$|/merges$} } @_;
}

# True when a short-option cluster (-uf) contains one of the letters.
sub short { my ($x, $l) = @_; $x =~ /^-[A-Za-z0-9]+$/ && $x =~ /[$l]/ }

my %PLAIN = map { $_ => 1 } qw(status diff log show add fetch stash tag remote config rev-parse ls-files init clone pull mv rm blame worktree);
sub git {
  my ($depth, $sep, @a) = @_; my $home = $dir;
  while (@a && $a[0] =~ /^-/) {
    my $o = shift @a;
    if ($o eq '-C') { my $d = shift @a; last unless defined $d; $d = "$dir/$d" unless $d =~ m{^/}; $dir = $d if -d $d }
    elsif ($o eq '-c') { my $v = shift(@a) || ''; block("git -c $v changes what the command does") if $v =~ /^(?:alias|push|remote|branch)\./i }
    elsif ($o =~ /^--(?:git-dir|work-tree|namespace)$/) { shift @a }
  }
  my $sub = shift @a;
  if (defined $sub) { run($depth, $sep, $sub, @a) }
  $dir = $home;
}

sub run {
  my ($depth, $sep, $sub, @a) = @_;
  my ($dash) = grep { $a[$_] eq '--' } 0 .. $#a;
  my @opt = grep { /^-./ } defined $dash ? @a[0 .. $dash - 1] : @a;
  my @pos = grep { !/^-/ } @a;
  my $long = sub { my $p = shift; grep { /^--/ && /$p/ } @opt };
  my $all = grep { m{^(?:\.|\./|:/|\*)$} } @pos;

  if ($sub eq 'push') { push_cmd(@a) }
  elsif ($sub eq 'reset') { block('git reset --hard') if $long->(qr/^--ha/) }
  elsif ($sub eq 'clean') { block('git clean -f') if $long->(qr/^--f/) || grep { short($_, 'f') } @opt }
  elsif ($sub eq 'branch') {
    my $f = $long->(qr/^--forc/) || grep { short($_, 'f') } @opt;
    my $d = $long->(qr/^--de/) || grep { short($_, 'd') } @opt;
    block('deleting a branch with force') if ($d && $f) || grep { short($_, 'D') } @opt;
  }
  elsif ($sub eq 'restore') {
    my $staged = $long->(qr/^--st/) || grep { short($_, 'S') } @opt;
    my $tree = $long->(qr/^--w/) || grep { short($_, 'W') } @opt;
    block('discarding all working-tree changes') if $all && (!$staged || $tree);
  }
  elsif ($sub eq 'checkout' || $sub eq 'switch') {
    block('discarding all working-tree changes') if $all || $long->(qr/^--(?:f|disc)/) || grep { short($_, 'f') } @opt;
    return if defined $dash && $sub eq 'checkout';
    my $new = $long->(qr/^--(?:create|force-create|orphan)/) || grep { short($_, 'bBcC') } @opt;
    my $to = $pos[0]; return unless defined $to;
    my @before = branches();
    return unless $new || gitq('for-each-ref', '--format=x', "refs/heads/$to", "refs/remotes/*/$to");
    # Only after `&&` is the switch certain; otherwise both branches stay possible.
    $cur{$dir} = [ $sep eq '&&' ? $to : ($to, @before) ];
  }
  elsif ($sub eq 'merge' || $sub eq 'rebase') {
    return if grep { /^--(?:abort|quit)$/ } @opt;
    my ($b) = grep { /$PROT/ } branches(); block("git $sub while on $b (PR only)") if defined $b;
  }
  elsif ($sub =~ /^(?:commit|cherry-pick|revert|am)$/) {
    return if $sub ne 'commit' && grep { /^--(?:abort|quit)$/ } @opt;
    my ($b) = grep { /$NOCOMMIT/ } branches(); block("committing directly on $b") if defined $b;
  }
  elsif (!$PLAIN{$sub} && $depth < 8 && $sub =~ /^[\w-]+$/) {
    my $alias = gitq('config', "alias.$sub");
    if ($alias =~ s/^!//) { analyze("$alias @a", $depth + 1) }
    elsif ($alias ne '') { my @e = map { $_->[0] = undef; @$_[1 .. $#$_] } split_commands($alias, []); git($depth + 1, $sep, @e, @a) }
  }
}

sub push_cmd {
  my @a = @_; my @pos;
  while (@a) {
    my $x = shift @a;
    if ($x eq '--') { push @pos, @a; last }
    if ($x =~ /^--/) {
      next if $x =~ /^--force-if/;
      block('force/mirror/delete push') if $x =~ /^--(?:fo[a-z-]*(?:=|$)|mi|de|pru)/;
      block('pushing every branch at once') if $x =~ /^--(?:al|br)/;
      shift @a if $x =~ /^--(?:push-option|receive-pack|exec|repo)$/;
    } elsif ($x =~ /^-(.+)/) {
      my $o = $1; my $takes = $o =~ s/o(.*)//s ? ($1 eq '') : 0;
      block('force/mirror/delete push') if $o =~ /[fd]/;
      shift @a if $takes;
    } else { push @pos, $x }
  }
  my $to = sub { my $b = shift; block("pushing to a protected branch ($b) — PR only") if $b =~ $PROT };
  my ($remote, @refs) = @pos;
  if (!@refs) {
    block('pushing every matching branch at once') if gitq('config', 'push.default') eq 'matching';
    $to->($_) for branches();
    my $up = gitq('rev-parse', '--symbolic-full-name', '@{push}');
    $to->($1) if $up =~ m{^refs/remotes/[^/]+/(.+)};
    return;
  }
  for my $r (@refs) {
    block('force push via +refspec') if $r =~ /^\+/;
    block('pushing every matching branch at once') if $r eq ':';
    block('deleting a remote branch') if $r =~ /^:/;
    block("the push target $r can't be checked; write the branch name out") if $r =~ /\$/;
    my ($src, $dst) = split /:/, $r, 2; $dst = $src unless defined $dst;
    if ($dst eq 'HEAD' || $dst eq '@') { $to->($_) for branches(); next }
    $dst =~ s{^(?:refs/)?heads/}{};
    if ($dst =~ /\*/) { (my $g = quotemeta $dst) =~ s/\\\*/.*/g; for (@PROT) { $to->($_) if /^$g$/ } }
    $to->($dst);
  }
}

analyze($ENV{HOOK_COMMAND}, 0);
exit 0;
PL
rc=$?
[ "$rc" -eq 0 ] || [ "$rc" -eq 2 ] || refuse "the guard itself failed (perl exit $rc), so the command was not checked."
exit "$rc"
