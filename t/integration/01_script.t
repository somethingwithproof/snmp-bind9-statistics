#!/usr/bin/env perl
# SPDX-FileCopyrightText: 2025-2026 Thomas Vincent <thomasvincent@gmail.com>
# SPDX-License-Identifier: MIT

# Run the script the way snmpd does, with a stand-in for rndc.

use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use File::Temp qw(tempdir);
use File::Slurp qw(read_file write_file);
use IPC::Open3 qw(open3);

my $BASE = '.1.3.6.1.4.1.99999.1';
my $dir  = tempdir( CLEANUP => 1 );

# The log text is compared in English.
$ENV{LC_ALL} = 'C';

sub config {
    my ($rndc) = @_;
    write_file( "$dir/config.ini", <<"INI" );
[general]
stats_file = $Bin/../named.stats
rndc_command = $rndc
log_level = DEBUG
log_file = $dir/log
INI
    return "--config=$dir/config.ini";
}

sub script {
    my ( $input, @args ) = @_;

    # Without a third handle, standard error joins standard output, as it does
    # when snmpd starts the script.
    my $pid = open3( my $in, my $out, undef,
        $^X, "$Bin/../../bin/snmp_bind9_stats.pl", @args );
    print {$in} $input;
    close $in;
    my $answer = do { local $/ = undef; <$out> };
    waitpid $pid, 0;
    return ( $answer, $? >> 8 );
}

my ( $answer, $status ) = script(
    "PING\nget\n$BASE.1.1\ngetnext\n$BASE.1.1\n",
    config('cat; echo text on standard output')
);
is( $answer, "PONG\n$BASE.1.1\ncounter\n3\n$BASE.1.2\ncounter\n1\n",
    'only protocol answers reach snmpd, not logs or output of rndc' );
is( $status, 0, 'stops cleanly when snmpd closes the connection' );
like( scalar read_file("$dir/log"), qr/text on standard output/, 'rndc output is logged' );

( $answer, $status ) = script( "get\n$BASE.1.1\nPING\n", config('false') );
is( $answer, "NONE\nPONG\n", 'keeps answering when rndc fails' );

like( scalar read_file("$dir/log"), qr/Failed to execute rndc/, 'and logs it' );

my $config = config('echo noise >&2; true');
( my $silent = read_file("$dir/config.ini") ) =~ s/^log_file.*\n//m;
write_file( "$dir/config.ini", $silent );
( $answer, $status ) = script( "get\n$BASE.1.1\n", $config );
is( $answer, "$BASE.1.1\ncounter\n3\n", 'stays silent without a log file' );

( $answer, $status ) = script( '', "--config=$dir/missing.ini" );
isnt( $status, 0, 'a missing configuration file is an error' );
like( $answer, qr/missing\.ini/, 'and is named' );

for my $line ( 'log_level = VERBOSE', 'poll_interval = 5m', 'poll_interval = 0' ) {
    write_file( "$dir/bad.ini", "[general]\n$line\n" );
    ( $answer, $status ) = script( '', "--config=$dir/bad.ini" );
    isnt( $status, 0, "'$line' is an error" );
    my ( $name, $value ) = split / = /, $line;
    like( $answer, qr/bad\.ini: '$value' is not a valid $name/, 'and is explained' );
}

write_file( "$dir/bad.ini", '' );
( $answer, $status ) = script( '', "--config=$dir/bad.ini" );
like( $answer, qr/bad\.ini/, 'an empty configuration file is named' );

( $answer, $status ) = script( '', '--version' );
like( $answer, qr/1\.0\.0/, '--version' );

done_testing();
