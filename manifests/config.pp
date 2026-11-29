# Copyright (C) 2026 James Evans
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published
# by the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program. If not, see <https://www.gnu.org/licenses/>.
#
# @summary Manages AdGuard Home configuration
#
# @api private
#
class ha_adguard::config {
  if $ha_adguard::ensure == 'present' {
    # Create config directory
    file { $ha_adguard::config_dir:
      ensure => directory,
      owner  => $ha_adguard::user,
      group  => $ha_adguard::group,
      mode   => '0750',
    }

    # AdGuard Home reads the web address only from http.address at schema >= 23;
    # top-level bind_host/bind_port are silently ignored. IPv6 hosts need brackets.
    $http_host = $ha_adguard::bind_host ? {
      Stdlib::IP::Address::V6 => "[${ha_adguard::bind_host}]",
      default                 => $ha_adguard::bind_host,
    }

    $default_config = {
      'http'      => {
        'address' => "${http_host}:${ha_adguard::bind_port}",
      },
      'users'     => [],
      'auth_attempts' => 5,
      'block_auth_min' => 15,
      'http_proxy' => '',
      'language' => 'en',
      'theme' => 'auto',
      'dns' => {
        'bind_hosts' => ['0.0.0.0'],
        'port' => $ha_adguard::dns_port,
        'anonymize_client_ip' => false,
        'ratelimit' => 0,
        'ratelimit_subnet_len_ipv4' => 24,
        'ratelimit_subnet_len_ipv6' => 56,
        'ratelimit_whitelist' => [],
        'refuse_any' => true,
        'upstream_dns' => $ha_adguard::upstream_dns,
        'upstream_dns_file' => '',
        'bootstrap_dns' => [
          '9.9.9.10',
          '149.112.112.10',
          '2620:fe::10',
          '2620:fe::fe:10',
        ],
        'fallback_dns' => [],
        'upstream_mode' => 'load_balance',
        'fastest_timeout' => '1s',
        'allowed_clients' => [],
        'disallowed_clients' => [],
        'blocked_hosts' => [
          'version.bind',
          'id.server',
          'hostname.bind',
        ],
        'trusted_proxies' => [
          '127.0.0.0/8',
          '::1/128',
        ],
        'cache_size' => 4194304,
        'cache_ttl_min' => 0,
        'cache_ttl_max' => 0,
        'cache_optimistic' => false,
        'bogus_nxdomain' => [],
        'aaaa_disabled' => false,
        'enable_dnssec' => $ha_adguard::enable_dnssec,
        'edns_client_subnet' => {
          'custom_ip' => '',
          'enabled' => false,
          'use_custom' => false,
        },
        'max_goroutines' => 300,
        'handle_ddr' => true,
        'ipset' => [],
        'ipset_file' => '',
        'bootstrap_prefer_ipv6' => false,
        'upstream_timeout' => '10s',
        'private_networks' => [],
        'use_private_ptr_resolvers' => true,
        'local_ptr_upstreams' => [],
        'use_dns64' => false,
        'dns64_prefixes' => [],
        'serve_http3' => false,
        'use_http3_upstreams' => false,
      },
      'tls' => {
        'enabled' => false,
        'server_name' => '',
        'force_https' => false,
        'port_https' => 443,
        'port_dns_over_tls' => 853,
        'port_dns_over_quic' => 853,
        'port_dnscrypt' => 0,
        'dnscrypt_config_file' => '',
        'allow_unencrypted_doh' => false,
        'certificate_chain' => '',
        'private_key' => '',
        'certificate_path' => '',
        'private_key_path' => '',
        'strict_sni_check' => false,
      },
      'querylog' => {
        'enabled' => true,
        'file_enabled' => true,
        'interval' => '2160h',
        'size_memory' => 1000,
        'ignored' => [],
      },
      'statistics' => {
        'enabled' => true,
        'interval' => '24h',
        'ignored' => [],
      },
      'filters' => [],
      'whitelist_filters' => [],
      'user_rules' => [],
      'dhcp' => {
        'enabled' => false,
        'interface_name' => '',
        'local_domain_name' => 'lan',
        'dhcpv4' => {
          'gateway_ip' => '',
          'subnet_mask' => '',
          'range_start' => '',
          'range_end' => '',
          'lease_duration' => 86400,
          'icmp_timeout_msec' => 1000,
          'options' => [],
        },
        'dhcpv6' => {
          'range_start' => '',
          'lease_duration' => 86400,
          'ra_slaac_only' => false,
          'ra_allow_slaac' => false,
        },
      },
      'filtering' => {
        'enabled' => $ha_adguard::enable_filtering,
        'blocking_mode' => 'default',
        'blocking_ipv4' => '',
        'blocking_ipv6' => '',
        'blocked_services' => {
          'schedule' => {
            'time_zone' => 'UTC',
          },
          'ids' => [],
        },
        'protection_disabled_until' => undef,
        'safe_search' => {
          'enabled' => false,
          'bing' => true,
          'duckduckgo' => true,
          'google' => true,
          'pixabay' => true,
          'yandex' => true,
          'youtube' => true,
        },
        'parental_enabled' => false,
        'parental_sensitivity' => 0,
        'safebrowsing_enabled' => false,
        'safebrowsing_cache_size' => 1048576,
        'safesearch_cache_size' => 1048576,
        'parental_cache_size' => 1048576,
        'cache_time' => 30,
        'filters_update_interval' => 24,
        'blocked_response_ttl' => 10,
        'filtering_enabled' => $ha_adguard::enable_filtering,
        'rewrites' => [],
        'safebrowsing_block_host' => '',
        'parental_block_host' => '',
      },
      'clients' => {
        'runtime_sources' => {
          'whois' => true,
          'arp' => true,
          'rdns' => true,
          'dhcp' => true,
          'hosts' => true,
        },
        'persistent' => [],
      },
      'log' => {
        'file' => '',
        'max_backups' => 0,
        'max_size' => 100,
        'max_age' => 3,
        'compress' => false,
        'local_time' => false,
        'verbose' => false,
      },
      'os' => {
        'group' => '',
        'user' => '',
        'rlimit_nofile' => 0,
      },
      'schema_version' => 28,
    }

    # Deep merge user config with defaults
    $merged_config = deep_merge($default_config, $ha_adguard::adguard_config)

    # replace => false: AdGuard Home rewrites this file at runtime, so Puppet
    # only seeds it. Parameter changes never reach an existing file.
    file { "${ha_adguard::config_dir}/AdGuardHome.yaml":
      ensure  => file,
      owner   => $ha_adguard::user,
      group   => $ha_adguard::group,
      mode    => '0600',
      content => stdlib::to_yaml($merged_config),
      replace => false,
      require => File[$ha_adguard::config_dir],
    }
  } else {
    # Removal
    file { $ha_adguard::config_dir:
      ensure  => absent,
      force   => true,
      recurse => true,
    }
  }
}
