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

require 'spec_helper'

# On Raspbian, Puppet finds both init and systemd as default service providers
# and picks init, which cannot find systemd-only units. The module installs its
# services as systemd units, so every service it declares must pin systemd.
describe 'ha_adguard' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      context 'with ensure => present' do
        it { is_expected.to contain_service('adguardhome').with_provider('systemd') }
      end

      context 'with ensure => absent' do
        let(:params) { { ensure: 'absent' } }

        it { is_expected.to contain_service('adguardhome').with_provider('systemd') }
      end

      context 'with sync enabled on a replica' do
        let(:params) do
          {
            ha_role: 'replica',
            sync_enabled: true,
            sync_origin_url: 'http://primary.example.com:3000',
            sync_password: sensitive('supersecret'),
          }
        end

        it { is_expected.to contain_service('adguardhome-sync').with_provider('systemd') }
      end
    end
  end
end
