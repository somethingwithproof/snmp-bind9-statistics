#!/usr/bin/env perl
# SPDX-FileCopyrightText: 2025-2026 Thomas Vincent <thomasvincent@gmail.com>
# SPDX-License-Identifier: MIT

# Query the statistics with snmpget and snmpwalk through a real snmpd.

use strict;
use warnings;
use Test::More;
use Cwd qw(abs_path);
use FindBin qw($Bin);
use File::Temp qw(tempdir);
use File::Slurp qw(read_file write_file);

local $ENV{PATH} = "$ENV{PATH}:/usr/sbin:/usr/local/sbin";
for my $tool (qw(snmpd snmpget snmpwalk)) {
    next unless system("command -v $tool >/dev/null 2>&1");
    BAIL_OUT("$tool is required") if $ENV{REQUIRE_SNMPD};
    plan skip_all => "$tool is not installed";
}

my $root    = abs_path("$Bin/../..");
my $dir     = tempdir( CLEANUP => 1 );
my $BASE    = '.1.3.6.1.4.1.99999.1';
my $address = '127.0.0.1:' . ( 20000 + $$ % 20000 );

write_file( "$dir/config.ini", <<"INI" );
[general]
stats_file = $root/t/named.stats
rndc_command = echo noise; echo noise >&2
log_level = DEBUG
INI
write_file( "$dir/snmpd.conf", <<"CONF" );
rocommunity test 127.0.0.1
pass_persist $BASE /usr/bin/env LC_ALL=C $^X $root/bin/snmp_bind9_stats.pl --config=$dir/config.ini
CONF

local $ENV{SNMP_PERSISTENT_DIR} = $dir;
local $ENV{MIBS} = '';
my $pid = fork // die "fork: $!";
if ( !$pid ) {
    open STDOUT, '>', "$dir/log" or die $!;
    open STDERR, '>&', \*STDOUT or die $!;
    exec 'snmpd', '-f', '-Lo', '-C', '-c', "$dir/snmpd.conf", "udp:$address";
    die "exec: $!";
}
END { local $?; if ($pid) { kill TERM => $pid; waitpid $pid, 0 } }

sub ask {
    my ( $command, $oid ) = @_;
    return scalar `$command -v2c -c test -t 2 -r 5 -On $address $oid 2>$dir/errors`;
}

is( ask( 'snmpget', "$BASE.1.1" ), "$BASE.1.1 = Counter32: 3\n", 'snmpget' )
  or diag( scalar read_file("$dir/log") );

my @lines = split /\n/, ask( 'snmpwalk', $BASE );
is( scalar @lines, 21, 'snmpwalk lists every OID' ) or diag( join "\n", @lines );
is( $lines[13], "$BASE.2.6 = Counter32: 5",  'NXDOMAIN answers' );
is( $lines[16], "$BASE.3.1 = Counter32: 10", 'queries sent over IPv4' );

done_testing();
