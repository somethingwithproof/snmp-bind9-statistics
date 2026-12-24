# SPDX-FileCopyrightText: 2025-2026 Thomas Vincent <thomasvincent@gmail.com>
# SPDX-License-Identifier: MIT

package SNMP::BIND9::Agent;

use strict;
use warnings;
use 5.010;
use IO::Handle;
use Log::Log4perl     qw(:easy);
use Scalar::Util      qw(blessed);
use SNMP::BIND9::I18n qw(t);

our $VERSION = '1.0.0';

our $BASE_OID = '1.3.6.1.4.1.99999.1';

# Published OIDs: BASE.group.position. Only ever add to the end of a group.
my @GROUPS = (
    [ map { "incoming_queries_$_" } qw(A AAAA NS MX PTR TXT SOA CNAME) ],
    [
        map { "ns_stats_$_" }
          qw(
          queries_resulted_in_successful_answer
          queries_resulted_in_authoritative_answer
          queries_resulted_in_non_authoritative_answer
          queries_resulted_in_nxrrset
          queries_resulted_in_SERVFAIL
          queries_resulted_in_NXDOMAIN
          queries_caused_recursion
          duplicate_queries_received
          )
    ],
    [
        map { "resolver_$_" }
          qw(
          IPv4_queries_sent
          IPv6_queries_sent
          query_timeouts
          other_errors_received
          EDNS0_query_failures
          )
    ],
);

sub new {
    my ( $class, %args ) = @_;

    my $stats = $args{stats};
    unless ( blessed($stats) && $stats->can('get_stat') ) {
        ERROR( t('log.invalid_stats_object') );
        return;
    }

    my $self = bless { stats => $stats, oids => [], oid_map => {} }, $class;
    for my $group ( 0 .. $#GROUPS ) {
        for my $position ( 0 .. $#{ $GROUPS[$group] } ) {
            my $oid = join '.', $BASE_OID, $group + 1, $position + 1;
            push @{ $self->{oids} }, $oid;
            $self->{oid_map}{$oid} = $GROUPS[$group][$position];
        }
    }
    DEBUG(
        t(
            'log.oid_mappings_initialized',
            { count => scalar @{ $self->{oids} } }
        )
    );
    return $self;
}

# Answer snmpd's pass_persist requests until it closes the connection.
# The protocol is described under "pass_persist" in snmpd.conf(5).
sub run {
    my ( $self, $in, $out ) = @_;

    $out->autoflush(1);
    INFO( t('log.snmp_started') );

    while ( defined( my $command = _read_line($in) ) ) {
        last if $command eq '';
        if ( $command eq 'PING' ) {
            print {$out} "PONG\n";
        }
        elsif ( $command eq 'get' || $command eq 'getnext' ) {
            my $oid = _read_line($in) // last;
            print {$out} $command eq 'get'
              ? $self->get($oid)
              : $self->getnext($oid);
        }
        elsif ( $command eq 'set' ) {
            _read_line($in) for 1 .. 2;
            print {$out} "not-writable\n";
        }
        else {
            print {$out} "NONE\n";
        }
    }

    INFO( t('log.snmp_stopped') );
    return 1;
}

sub _read_line {
    my ($in) = @_;
    my $line = readline $in;
    return unless defined $line;
    $line =~ s/\r?\n\z//;
    return $line;
}

sub get {
    my ( $self, $oid ) = @_;
    $oid =~ s/^\.//;
    return "NONE\n" unless exists $self->{oid_map}{$oid};
    return $self->_answer($oid);
}

sub getnext {
    my ( $self, $oid ) = @_;
    $oid =~ s/^\.//;
    for my $candidate ( @{ $self->{oids} } ) {
        return $self->_answer($candidate) if _compare( $candidate, $oid ) > 0;
    }
    return "NONE\n";
}

sub _answer {
    my ( $self, $oid ) = @_;
    my $value = $self->{stats}->get_stat( $self->{oid_map}{$oid} );
    return "NONE\n" unless defined $value;

    # Counter32 wraps; SNMP managers expect that.
    return ".$oid\ncounter\n" . $value % 2**32 . "\n";
}

# Compare OIDs number by number, so .10 follows .9.
sub _compare {
    my @left  = split /\./, shift;
    my @right = split /\./, shift;
    while ( @left && @right ) {
        my $order = shift(@left) <=> shift(@right);
        return $order if $order;
    }
    return @left <=> @right;
}

1;

__END__

=head1 NAME

SNMP::BIND9::Agent - Serve BIND9 statistics to net-snmp

=head1 SYNOPSIS

    use SNMP::BIND9::Agent;
    use SNMP::BIND9::Statistics;

    my $agent = SNMP::BIND9::Agent->new(
        stats => SNMP::BIND9::Statistics->new(),
    );
    $agent->run( \*STDIN, \*STDOUT );

=head1 DESCRIPTION

Speaks the C<pass_persist> protocol of net-snmp's C<snmpd>, which handles the
network, access control and SNMP versions.

=head1 METHODS

=head2 new(stats => $statistics)

Create an agent for an L<SNMP::BIND9::Statistics> object.

=head2 run($in, $out)

Answer requests from C<$in> on C<$out> until C<$in> ends or sends an empty line.

=head2 get($oid)

The protocol answer for one OID.

=head2 getnext($oid)

The protocol answer for the first OID after C<$oid>.

=head1 AUTHOR

Thomas Vincent

=head1 LICENSE

MIT License

=cut
