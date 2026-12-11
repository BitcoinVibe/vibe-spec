#!/usr/bin/perl
# kate: space-indent off;

# Watch the *Vibe staging repo* (BitcoinVibe/bitcoin) for pull requests and
# issues. This is the companion to check-pr-updates.pl, which watches the
# *upstream* (Core/Knots) PRs that a spec references.
#
# Policy (see README.md "Monitoring the Vibe repo" and BANNED-CONCEPTS.md):
#   * An issue or PR here is an *unreviewed* change staged in Vibe.
#   * A PR that has been assembled into 29.x-vibe is labelled `vibe-merged`
#     and stays OPEN until the change is moved upstream to Knots after human
#     review (`vibe-merged` only says "in the Vibe branch", not "reviewed").
#   * A PR is CLOSED only on *rejection*: a banned concept (BANNED-CONCEPTS.md)
#     or malicious/obfuscated code. Those carry the `rejected` label.
#
# Usage:
#   ./check-vibe-activity.pl [--repo OWNER/REPO] [--since EPOCH] [--state FILE]
#                            [--all] [--no-merge] [--comments N]
#
# The GitHub token is read from $VIBE_TOKEN_FILE, default
# $HOME/.config/knotsai/github-token-vibe. The token is never printed.

use strict;
use warnings;
use utf8;
use Getopt::Long qw(:config gnu_getopt);
use File::Basename qw(dirname);
use JSON::PP;
use LWP::UserAgent;
use HTTP::Request;
use Time::Piece;

BEGIN { binmode STDOUT, ":utf8" }

my $repo  = "BitcoinVibe/bitcoin";
my $state = dirname(__FILE__) . "/.vibe-activity-state";
my ($since, $all, $no_merge, $comments);
$comments = 3;
GetOptions(
	'repo=s'   => \$repo,
	'since=i'  => \$since,
	'state=s'  => \$state,
	'all'      => \$all,
	'no-merge' => \$no_merge,
	'comments=i' => \$comments,
) or die "bad options\n";

my $token_file = $ENV{VIBE_TOKEN_FILE} || "$ENV{HOME}/.config/knotsai/github-token-vibe";
my $token;
{ open my $f, "<", $token_file or die "cannot read token file $token_file: $!\n";
  local $/; $token = <$f>; }
$token =~ s/\s+\z//;

my $ua = LWP::UserAgent->new(timeout => 30);
$ua->agent("vibe-check-vibe-activity");

sub gh_get {
	my ($path) = @_;
	my $req = HTTP::Request->new(GET => "https://api.github.com$path");
	$req->header('Authorization' => "token $token");
	$req->header('Accept' => 'application/vnd.github+json');
	$req->header('X-GitHub-Api-Version' => '2022-11-28');
	my $res = $ua->request($req);
	die "GET $path -> " . $res->status_line . "\n" unless $res->is_success;
	decode_json($res->content);
}

sub fmt_time { scalar gmtime($_[0]) }

sub fmt_labels {
	my ($it) = @_;
	join(",", map { $_->{name} } @{ $it->{labels} || [] })
}

sub print_comments {
	my ($it) = @_;
	return unless $comments > 0;
	my $c = eval { gh_get("/repos/$repo/issues/$it->{number}/comments?per_page=100") };
	return unless ref $c eq 'ARRAY' and @$c;
	print "        comments: $it->{comments}\n";
	my $n = scalar @$c;
	my $start = $n > $comments ? $n - $comments : 0;
	for my $i ($start .. $n - 1) {
		my $x = $c->[$i];
		my $body = $x->{body} // '';
		$body =~ s/\s+/ /g;
		my $long = length $body > 200;
		$body = substr($body, 0, 200) . ($long ? '...' : '');
		print "        \@$x->{user}{login} " . substr($x->{created_at}, 0, 10) . ": $body\n";
	}
}

# ---- fetch ----------------------------------------------------------------

my $items = gh_get("/repos/$repo/issues?state=all&sort=updated&direction=desc&per_page=100");
die "unexpected response for $repo\n" unless ref $items eq 'ARRAY';

my (@open_pr, @open_iss, @closed);
my $max_updated = 0;
for my $it (@$items) {
	my $epoch = eval { Time::Piece->strptime($it->{updated_at}, "%Y-%m-%dT%H:%M:%SZ")->epoch } || 0;
	$max_updated = $epoch if $epoch > $max_updated;
	$it->{__epoch} = $epoch;
	my $is_pr = exists $it->{pull_request};
	if ($it->{state} ne 'open') {
		push @closed, $it;
	} elsif ($is_pr) {
		push @open_pr, $it;
	} else {
		push @open_iss, $it;
	}
}

# mergeable state for open PRs (cheap: usually a handful)
if (!$no_merge) {
	for my $it (@open_pr) {
		my $pr = eval { gh_get("/repos/$repo/pulls/$it->{number}") };
		$it->{__merge} = (ref $pr eq 'HASH') ? ($pr->{mergeable_state} // '?') : '?';
	}
}

# ---- previous state -------------------------------------------------------

my $prev;
if (defined $since) {
	$prev = $since;
} elsif (!$all && -e $state) {
	open my $f, "<", $state or die $!;
	$prev = <$f>; chomp $prev; $prev =~ s/\D//g;
}
my $newest = @$items ? $items->[0]{__epoch} : $max_updated;

# ---- print ----------------------------------------------------------------

printf "Vibe repo: %s   (open PRs: %d, open issues: %d, closed: %d)\n",
	$repo, scalar @open_pr, scalar @open_iss, scalar @closed;

print "\n== OPEN pull requests (unreviewed changes staged in Vibe) ==\n";
if (!@open_pr) { print "   (none)\n"; }
for my $it (sort { $b->{__epoch} <=> $a->{__epoch} } @open_pr) {
	printf "   #%-4s %-14s %s  [%s]%s  %s\n",
		$it->{number}, '@' . $it->{user}{login}, fmt_time($it->{__epoch}),
		($it->{labels} && @{ $it->{labels} }) ? fmt_labels($it) : '-',
		($it->{__merge} ? " merge=$it->{__merge}" : ""),
		$it->{title};
	print_comments($it);
}

print "\n== OPEN issues ==\n";
if (!@open_iss) { print "   (none)\n"; }
for my $it (sort { $b->{__epoch} <=> $a->{__epoch} } @open_iss) {
	printf "   #%-4s %-14s %s  [%s]  %s\n",
		$it->{number}, '@' . $it->{user}{login}, fmt_time($it->{__epoch}),
		($it->{labels} && @{ $it->{labels} }) ? fmt_labels($it) : '-', $it->{title};
	print_comments($it);
}

print "\n== CLOSED items (a closed PR means *rejected*; check its comments) ==\n";
if (!@closed) { print "   (none)\n"; }
for my $it (sort { $b->{__epoch} <=> $a->{__epoch} } @closed) {
	my $kind = (exists $it->{pull_request}) ? 'PR ' : 'iss';
	printf "   #%-4s %s %-4s %s  [%s]  %s\n",
		$it->{number}, $it->{state}, $kind, fmt_time($it->{__epoch}),
		($it->{labels} && @{ $it->{labels} }) ? fmt_labels($it) : '-', $it->{title};
}

if (defined $prev) {
	print "\n== activity since " . fmt_time($prev) . " ==\n";
	my @recent = grep { $_->{__epoch} > $prev } @$items;
	if (!@recent) { print "   (none)\n"; }
	for my $it (@recent) {
		my $kind = (exists $it->{pull_request}) ? 'PR ' : 'iss';
		printf "   #%-4s %s %-4s %s  %s\n",
			$it->{number}, $it->{state}, $kind, fmt_time($it->{__epoch}), $it->{title};
	}
}

# ---- save state -----------------------------------------------------------

if (!$all && defined $newest && $newest) {
	open my $f, ">", $state or die "cannot write $state: $!";
	print $f $newest, "\n";
	close $f;
}
