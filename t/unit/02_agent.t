#!/usr/bin/env perl
# SPDX-FileCopyrightText: 2025-2026 Thomas Vincent <thomasvincent@gmail.com>
# SPDX-License-Identifier: MIT

use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use lib "$Bin/../../lib";
use Log::Log4perl qw(:easy);
Log::Log4perl->easy_init($OFF);

use SNMP::BIND9::Agent;
use SNMP::BIND9::Statistics;

my $BASE  = $SNMP::BIND9::Agent::BASE_OID;
my $stats = SNMP::BIND9::Statistics->new(
    stats_file   => "$Bin/../named.stats",
    rndc_command => 'true',
);
my $agent = SNMP::BIND9::Agent->new( stats => $stats );

# Send lines to the agent the way snmpd does and return what it wrote.
sub talk {
    my ( $agent, $input ) = @_;
    open my $in,  '<', \$input            or die $!;
    open my $out, '>', \( my $answer = '' ) or die $!;
    $agent->run( $in, $out );
    return $answer;
}

subtest 'documented OIDs' => sub {
    my %expected = (
        '1.1' => 'incoming_queries_A',
        '1.8' => 'incoming_queries_CNAME',
        '2.1' => 'ns_stats_queries_resulted_in_successful_answer',
        '2.8' => 'ns_stats_duplicate_queries_received',
        '3.1' => 'resolver_IPv4_queries_sent',
        '3.5' => 'resolver_EDNS0_query_failures',
    );
    is( $agent->{oid_map}{"$BASE.$_"}, $expected{$_}, $_ ) for sort keys %expected;
    is( scalar @{ $agent->{oids} }, 21, 'number of OIDs' );
};

subtest 'protocol' => sub {
    is( talk( $agent, "PING\n" ), "PONG\n", 'ping' );
    is( talk( $agent, "get\n.$BASE.1.1\n" ), ".$BASE.1.1\ncounter\n3\n", 'get' );
    is( talk( $agent, "get\n.$BASE.9.9\n" ), "NONE\n", 'unknown OID' );
    is( talk( $agent, "get\n.$BASE\n" ),     "NONE\n", 'a branch has no value' );
    is( talk( $agent, "set\n.$BASE.1.1\ninteger 5\nPING\n" ),
        "not-writable\nPONG\n", 'set reads its arguments and is refused' );
    is( talk( $agent, "bogus\nPING\n" ), "NONE\nPONG\n", 'unknown command' );
    is( talk( $agent, "PING\n\nPING\n" ), "PONG\n", 'an empty line ends it' );
    is( talk( $agent, "get\n" ), '', 'input ends half way' );
};

subtest 'walk' => sub {
    my @seen;
    my $oid = ".$BASE";
    while ( $agent->getnext($oid) =~ /\A(\S+)\ncounter\n\d+\n\z/ ) {
        push @seen, $oid = $1;
    }
    is_deeply( \@seen, [ map { ".$_" } @{ $agent->{oids} } ], 'every OID once' );
    is( $agent->getnext(".$BASE.3.5"), "NONE\n", 'end' );
    like( $agent->getnext('.1.3'),       qr/^\Q.$BASE.1.1\E$/m, 'from above' );
    like( $agent->getnext(".$BASE.1.8"), qr/^\Q.$BASE.2.1\E$/m, 'next group' );
    like( $agent->getnext(".$BASE.1.10"),
        qr/^\Q.$BASE.2.1\E$/m, 'numbers, not text: 10 is after 8' );
};

{
    package FixedStats;
    sub new      { my ( $class, $value ) = @_; return bless { v => $value }, $class }
    sub get_stat { return $_[0]{v} }
}

subtest 'values' => sub {
    my $big = SNMP::BIND9::Agent->new( stats => FixedStats->new( 2**32 + 5 ) );
    is( $big->get("$BASE.1.1"), ".$BASE.1.1\ncounter\n5\n", 'Counter32 wraps' );
    my $none = SNMP::BIND9::Agent->new( stats => FixedStats->new(undef) );
    is( $none->get("$BASE.1.1"), "NONE\n", 'no statistics, no value' );
    is( $none->getnext(".$BASE"), "NONE\n", 'and nothing to walk' );
};

subtest 'a statistics object is required' => sub {
    is( SNMP::BIND9::Agent->new(), undef, 'missing' );
    is( SNMP::BIND9::Agent->new( stats => 'text' ), undef, 'not an object' );
};

done_testing();
