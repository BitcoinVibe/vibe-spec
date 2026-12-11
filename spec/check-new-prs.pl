#!/usr/bin/perl
# kate: space-indent off;

# Watch upstream PR *branches* for brand-new and force-pushed heads.
#
# WHY. The other monitors only see PRs that are already *referenced*:
# check-pr-updates.pl follows the candidates a spec mentions, and
# check-vibe-activity.pl watches BitcoinVibe's own repo. A PR that was just
# opened upstream is in neither set, so it stays invisible until someone happens
# to look (bitcoinknots/bitcoin#531, opened 2026-12-05, was missed exactly this
# way). This monitor closes that gap.
#
# HOW. The `origin-pull-k` remote carries a wildcard refspec
# (+refs/pull/*/head:refs/remotes/origin-pull-k/*/head), so a single fetch
# refreshes *every* PR head, and git's own fetch output names the new/updated
# branches ("* [new ref]" and "  (forced update)"). This reads those refs after
# the fetch and compares them to a saved seen-set, which is more robust than
# scraping the human-readable fetch output: it reports a PR exactly once no
# matter *who* fetched, and it also catches a force-push to an already-seen PR
# (the k481/k342 class). It never touches the GitHub API and needs no token.
#
# Usage:
#   check-new-prs.pl [--remote REMOTE]... [--state FILE] [--no-fetch]
#                    [--ttl MINUTES] [--all]
#
# Exit: 0 no new/updated heads; 1 some; 2 setup error.
#
# Environment:
#   VIBE_KNOTS_DIR      git checkout (default: <spec dir>/../knots)
#   VIBE_NEWPR_REMOTES  remotes to watch when no --remote is given, comma- or
#                       space-separated (default: origin-pull-k)

use strict;
use warnings;
use utf8;
use Getopt::Long qw(:config gnu_getopt);
use File::Basename qw(dirname);
use File::Path qw(make_path);

BEGIN { binmode STDOUT, ":utf8" }

my $script_dir = dirname(__FILE__);
my $knots = $ENV{VIBE_KNOTS_DIR} || "$script_dir/../knots";
my $state = "$script_dir/.vibe-new-prs-state";
my $stamp = "$script_dir/.vibe-new-prs-fetch-stamp";
my $ttl_minutes = 60;
my $no_fetch = 0;
my $all = 0;
my @remotes;
GetOptions(
	'remote=s@'  => \@remotes,
	'state=s'    => \$state,
	'no-fetch'   => \$no_fetch,
	'ttl=i'      => \$ttl_minutes,
	'all'        => \$all,
) or die "bad options\n";

if (!@remotes) {
	my $env = $ENV{VIBE_NEWPR_REMOTES};
	@remotes = $env ? split(/[\s,]+/, $env) : ("origin-pull-k");
}
@remotes = grep { /\S/ } @remotes;

die "not a git checkout: $knots\n" unless -d "$knots/.git";

sub git_capture {
	my @args = @_;
	open my $fh, '-|', 'git', '-C', $knots, @args or die "git: $!\n";
	my @l = <$fh>;
	close $fh;
	@l;
}

sub git_quiet {
	my @args = @_;
	open my $fh, '-|', 'git', '-C', $knots, @args or die "git: $!\n";
	while (<$fh>) { }
	my $rc = close $fh ? 0 : ($? >> 8);
	$rc;
}

# ---- refresh the PR-head refs (the fetch that names new/updated branches) ---
#
# Skip the fetch while the last one is younger than the TTL: the comparison
# below still runs, so a head that another fetcher (e.g. the operator's hourly
# job) brought in is still noticed. Bounds fetch frequency without blinding it.

my @warn;
my $age_ok = 0;
if (!$no_fetch && -e $stamp) {
	my $age_min = (time - (stat($stamp))[9]) / 60;
	$age_ok = 1 if $age_min < $ttl_minutes;
}
if (!$no_fetch && !$age_ok) {
	for my $remote (@remotes) {
		my $rc = git_quiet('fetch', '--prune', '--no-tags', '-j1', $remote);
		push @warn, "git fetch $remote failed (rc=$rc); comparing existing refs\n" if $rc;
	}
	make_path(dirname($stamp)) unless -d dirname($stamp);
	{ open my $sfh, '>', $stamp or die "cannot write $stamp: $!\n"; close $sfh; }
}

# ---- current PR heads ------------------------------------------------------

my %cur;    # "remote\tnum" => sha
for my $remote (@remotes) {
	my @lines = git_capture('for-each-ref', '--format=%(objectname) %(refname)',
		"refs/remotes/$remote/");
	for my $l (@lines) {
		chomp $l;
		my ($sha, $ref) = split ' ', $l, 2;
		$ref =~ m{^refs/remotes/\Q$remote\E/(\d+)/head$} or next;
		$cur{"$remote\t$1"} = $sha;
	}
}

# ---- seen set --------------------------------------------------------------

my %seen;
if (!$all && -e $state) {
	open my $f, '<', $state or die "cannot read $state: $!\n";
	while (<$f>) {
		chomp;
		my ($r, $n, $s) = split /\t/;
		next unless defined $s && $s =~ /^[0-9a-f]{40}$/;
		$seen{"$r\t$n"} = $s;
	}
	close $f;
}
# Empty/missing state means first run: record the current heads as the baseline
# and report nothing (there is no way to date a ref), so the next run is quiet
# unless something actually changed.
my $first_run = !$all && !%seen;

sub describe {
	my ($label, $remote, $num, $sha) = @_;
	my ($subj) = git_capture('log', '-1', '--format=%s', $sha);
	$subj = defined $subj ? $subj : '';
	chomp $subj;
	$subj =~ s/\s+/ /g;
	$subj = substr($subj, 0, 72);
	sprintf "  %-8s %s#%s %s  %s\n", $label, $remote, $num, substr($sha, 0, 12), $subj;
}

my (@new, @upd);
for my $key (sort {
		my @a = split /\t/, $a; my @b = split /\t/, $b;
		$a[0] cmp $b[0] || $a[1] <=> $b[1];
	} keys %cur) {
	my ($r, $n) = split /\t/, $key;
	if (!exists $seen{$key}) { push @new, [$r, $n, $cur{$key}]; }
	elsif ($seen{$key} ne $cur{$key}) { push @upd, [$r, $n, $cur{$key}]; }
}

# ---- report ----------------------------------------------------------------

print @warn;
if ($first_run) {
	printf "upstream PR-head monitor: baseline recorded (%d head(s))\n", scalar keys %cur;
} else {
	printf "NEW upstream PR heads: %d\n", scalar @new;
	print describe('NEW', @$_) for @new;
	print "   (none)\n" unless @new;
	printf "UPDATED upstream PR heads: %d\n", scalar @upd;
	print describe('UPDATED', @$_) for @upd;
}

# ---- save seen set ---------------------------------------------------------

if (!$all) {
	my %keep = (%seen, %cur);   # union: a head that closes and reappears is not re-flagged
	make_path(dirname($state)) unless -d dirname($state);
	open my $f, '>', $state or die "cannot write $state: $!\n";
	print $f "$_\t$keep{$_}\n" for sort {
		my @a = split /\t/, $a; my @b = split /\t/, $b;
		$a[0] cmp $b[0] || $a[1] <=> $b[1];
	} keys %keep;
	close $f;
}

exit(($first_run || (!@new && !@upd)) ? 0 : 1);
