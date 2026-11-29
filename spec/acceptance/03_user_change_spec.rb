# frozen_string_literal: true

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

require 'spec_helper_acceptance'

describe 'changing the service user on an existing install' do
  before(:all) do
    apply_manifest_with_debug(<<-MANIFEST, catch_failures: true)
      class { 'ha_adguard':
        ensure => present,
      }
    MANIFEST
    wait_for_service(default, 'adguardhome', 30)
    wait_for_port(default, 3000, 30)
  end

  after(:all) do
    apply_manifest_with_debug(<<-MANIFEST, catch_failures: true)
      class { 'ha_adguard':
        ensure => absent,
        user   => 'newuser',
        group  => 'newgroup',
      }
      user { 'adguard': ensure => absent }
      group { 'adguard': ensure => absent, require => User['adguard'] }
    MANIFEST
  end

  let(:pp) do
    <<-MANIFEST
      class { 'ha_adguard':
        ensure => present,
        user   => 'newuser',
        group  => 'newgroup',
      }
    MANIFEST
  end

  it 'applies without errors' do
    apply_manifest_with_debug(pp, catch_failures: true)
  end

  it 'leaves nothing under the AdGuard Home directories owned by the old user' do
    result = on(default, 'find /var/lib/adguardhome /etc/adguardhome /opt/AdGuardHome -user adguard')
    expect(result.stdout).to eq('')
  end

  it 'keeps AdGuard Home running as the new user' do
    wait_for_service(default, 'adguardhome', 30)
    result = on(default, 'systemctl show -p User --value adguardhome')
    expect(result.stdout.strip).to eq('newuser')
  end

  it 'still serves the web interface' do
    wait_for_port(default, 3000, 30)
  end
end
