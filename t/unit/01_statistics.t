#!/usr/bin/env perl
# SPDX-FileCopyrightText: 2025-2026 Thomas Vincent <thomasvincent@gmail.com>
# SPDX-License-Identifier: MIT

# t/named.stats holds two dumps written by BIND 9.20.30.

use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use lib "$Bin/../../lib";
use File::Temp qw(tempdir);
use File::Slurp qw(read_file write_file);
use Log::Log4perl qw(:easy);
Log::Log4perl->easy_init($OFF);

use SNMP::BIND9::Statistics;

my $dump = read_file("$Bin/../named.stats");
my $dir  = tempdir( CLEANUP => 1 );

# A collector whose "rndc" appends one character to a file on every call.
sub collector {
    my (%args) = @_;
    unlink "$dir/calls";
    return SNMP::BIND9::Statistics->new(
        stats_file   => "$Bin/../named.stats",
        rndc_command => "printf x >> $dir/calls",
        %args,
    );
}
# The fixture with another number of A queries.
sub dump_with {
    my ($count) = @_;
    ( my $text = $dump ) =~ s/3 A$/$count A/mg;
    return $text;
}
sub calls { return -s "$dir/calls" || 0 }

subtest 'counters come from real BIND output' => sub {
    my $stats = collector();
    is( $stats->get_stat('incoming_queries_A'),    3, 'query type' );
    is( $stats->get_stat('incoming_queries_AAAA'), 1, 'another query type' );
    is( $stats->get_stat('ns_stats_queries_resulted_in_NXDOMAIN'),
        5, 'name server counter' );
    is( $stats->get_stat('resolver_IPv4_queries_sent'),
        10, 'resolver counter from a view' );
    is( $stats->get_stat('incoming_queries_PTR'),
        0, 'a counter BIND leaves out is zero' );
    is( $stats->get_stat('incoming_queries_NS'),
        0, 'counters of other sections do not leak in' );
};

subtest 'the newest complete dump wins' => sub {
    my $stats = collector();
    my $older = $dump;
    my $newer = dump_with(7);
    is( $stats->parse( $older . $newer )->{incoming_queries_A}, 7, 'newest' );

    my ($cut) = $newer =~ /\A(.*?\+\+ Outgoing)/s;
    is( $stats->parse( $older . $cut )->{incoming_queries_A},
        3, 'a dump still being written is ignored' );
};

subtest 'a dump that was cut off is not added to the next one' => sub {
    my ($cut) = $dump =~ /\A(.*?\+\+ Outgoing Rcodes \+\+\n)/s;
    is( collector()->parse( $cut . $dump )->{incoming_queries_A},
        3, 'cut after a line' );
    chop $cut;
    is( collector()->parse( $cut . $dump )->{incoming_queries_A},
        3, 'cut in a line' );
};

subtest 'only the end of a large file is read' => sub {
    my $path = "$dir/large";
    write_file( $path, dump_with(9), "x\n" x 5000, $dump );
    for my $tail ( 1, 100, 6000, 1_000_000 ) {
        local $SNMP::BIND9::Statistics::TAIL_SIZE = $tail;
        my $stats = collector( stats_file => $path );
        is( $stats->get_stat('incoming_queries_A'), 3, "starting with $tail" );
    }

    my $parsed = 0;
    no warnings 'redefine';
    my $parse = \&SNMP::BIND9::Statistics::parse;
    local *SNMP::BIND9::Statistics::parse =
      sub { $parsed += length $_[1]; $parse->(@_) };
    local $SNMP::BIND9::Statistics::TAIL_SIZE = 6000;
    collector( stats_file => $path )->get_all_stats();
    is( $parsed, 6000, 'no more than needed' );
};

subtest 'views are added up' => sub {
    my $parsed = collector()->parse(<<'DUMP');
+++ Statistics Dump +++ (1)
++ Resolver Statistics ++
[Common]
                   1 mismatch responses received
[View: internal]
                   2 IPv4 queries sent
                   3 EDNS(0) query failures
[View: external]
                  40 IPv4 queries sent
--- Statistics Dump --- (1)
DUMP
    is_deeply(
        $parsed,
        {
            resolver_mismatch_responses_received => 1,
            resolver_IPv4_queries_sent           => 42,
            resolver_EDNS0_query_failures        => 3,
        }
    );
};

subtest 'rndc runs once per poll interval' => sub {
    my $stats = collector( poll_interval => 60 );
    $stats->get_stat('incoming_queries_A') for 1 .. 3;
    is( calls(), 1, 'cached within the interval' );
    $stats->collect_stats(1);
    is( calls(), 2, 'forced' );
    $stats->{last_attempt} -= 61;
    $stats->get_all_stats();
    is( calls(), 3, 'again after the interval' );
};

subtest 'a failure is not reported as zeros' => sub {
    write_file( "$dir/other", "not statistics\n" );
    my %broken = (
        'rndc fails'             => { rndc_command => 'false' },
        'the first of two fails' => { rndc_command => 'false && true' },
        'no file'                => { stats_file   => "$dir/missing" },
        'no dump in the file'    => { stats_file   => "$dir/other" },
    );
    for my $name ( sort keys %broken ) {
        my $stats = collector( %{ $broken{$name} } );
        is( $stats->get_stat('incoming_queries_A'), undef, $name );
        is_deeply( $stats->get_all_stats(), {}, "$name: nothing to list" );
    }

    my $stats = collector( poll_interval => 60 );
    is( $stats->get_stat('incoming_queries_A'), 3, 'works at first' );
    $stats->{rndc_command} = "printf x >> $dir/calls; false";
    $stats->{last_attempt} -= 61;
    is( $stats->get_stat('incoming_queries_A'), undef, 'old values expire' );
    $stats->get_stat('incoming_queries_A');
    is( calls(), 2, 'a failing rndc is not retried for every OID' );
};

subtest 'get_all_stats returns a copy' => sub {
    my $stats = collector();
    $stats->get_all_stats()->{incoming_queries_A} = 99;
    is( $stats->get_stat('incoming_queries_A'), 3 );
};

done_testing();
