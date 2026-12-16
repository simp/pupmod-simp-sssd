require 'spec_helper'
require_relative '../../lib/sssd_spec_helpers'

describe 'sssd::provider::ipa' do
  context 'supported operating systems' do
    on_supported_os.each do |os, os_facts|
      context "on #{os}" do
        let(:facts) { os_facts.merge(sssd_version: '2.9.4') }
        let(:title) { 'test_ldap_provider' }
        let(:dns_sites) do
          "sssd /etc/sssd/conf.d/50_puppet_provider_#{title}_ipa.conf [domain/#{title}] ipa_enable_dns_sites"
        end

        context('with default parameters') do
          let(:params) do
            {
              ipa_domain: facts[:networking][:domain],
              ipa_server: ["ipaserver.#{facts[:networking][:domain]}"],
            }
          end

          it { is_expected.to compile.with_all_deps }
          it {
            expected = <<~EXPECTED
              [domain/#{title}]
              ipa_domain = #{facts[:networking][:domain]}
              ipa_server = _srv_,ipaserver.#{facts[:networking][:domain]}
              ipa_hostname = #{facts[:networking][:fqdn]}
              ipa_server_mode = false
              dyndns_auth = GSS-TSIG
              dyndns_update = true
              krb5_store_password_if_offline = true
              ldap_tls_cacert = /etc/ipa/ca.crt
              ldap_tls_cipher_suite = HIGH:-SSLv2
            EXPECTED

            expect(entry_content("puppet_provider_#{title}_ipa")).to content_matching(expected)
          }

          it 'leaves ipa_enable_dns_sites alone' do
            is_expected.not_to contain_ini_setting(dns_sites)
          end

          ['2.9.8', '2.12.0'].each do |version|
            context "with SSSD #{version}, which has no ipa_enable_dns_sites" do
              let(:facts) { os_facts.merge(sssd_version: version) }

              it { is_expected.to compile.with_all_deps }
              it { is_expected.to contain_ini_setting(dns_sites).with_ensure('absent') }
            end
          end

          context 'before SSSD is installed' do
            let(:facts) { os_facts.reject { |k, _| k == :sssd_version } }

            if os_facts.dig(:os, :release, :major).to_i >= 9
              it { is_expected.to contain_ini_setting(dns_sites).with_ensure('absent') }
            else
              it { is_expected.not_to contain_ini_setting(dns_sites) }
            end
          end
        end

        context 'with ipa_enable_dns_sites set' do
          # A title no other example uses, so rspec-puppet compiles afresh
          # instead of returning a cached catalog that skipped deprecation().
          let(:title) { 'dns_sites_provider' }
          let(:key) { 'sssd::provider::ipa::ipa_enable_dns_sites' }
          let(:params) do
            {
              ipa_domain: facts[:networking][:domain],
              ipa_server: ["ipaserver.#{facts[:networking][:domain]}"],
              ipa_enable_dns_sites: true,
            }
          end

          before(:each) { allow(Puppet).to receive(:deprecation_warning) }

          it 'writes it, with a deprecation warning' do
            expect(Puppet).to receive(:deprecation_warning).with(%r{ipa_enable_dns_sites is deprecated}, key)
            is_expected.to compile.with_all_deps
            is_expected.to contain_ini_setting(dns_sites).with_ensure('present').with_value('true')
          end

          context 'with SSSD 2.9.8, which has no ipa_enable_dns_sites' do
            let(:title) { 'dns_sites_provider_sssd298' }
            let(:facts) { os_facts.merge(sssd_version: '2.9.8') }

            it 'removes it, with a deprecation warning' do
              expect(Puppet).to receive(:deprecation_warning).with(%r{ipa_enable_dns_sites is deprecated}, key)
              is_expected.to compile.with_all_deps
              is_expected.to contain_ini_setting(dns_sites).with_ensure('absent')
            end
          end
        end

        context 'with ipa_enable_dns_sites absent' do
          let(:params) do
            {
              ipa_domain: facts[:networking][:domain],
              ipa_server: ["ipaserver.#{facts[:networking][:domain]}"],
              ipa_enable_dns_sites: 'absent',
            }
          end

          it { is_expected.to contain_ini_setting(dns_sites).with_ensure('absent') }
        end

        context('with explicit parameters and use_service_discovery=false') do
          # The parameters being set are NOT realistic....just want to verify
          # content gets generated appropriately.
          let(:params) do
            {
              ipa_domain: facts[:networking][:domain],
              ipa_server: ["ipaserver1.#{facts[:networking][:domain]}"],
              ipa_backup_server: ["ipaserver2.#{facts[:networking][:domain]}"],
              ipa_hostname: "ipaclient1.#{facts[:networking][:domain]}",
              ipa_enable_dns_sites: true,
              ipa_server_mode: true,
              dyndns_auth: 'none',
              dyndns_force_tcp: false,
              dyndns_iface: ['*'],
              dyndns_refresh_interval: 20,
              dyndns_server: "dns1.#{facts[:networking][:domain]}",
              dyndns_ttl: 10,
              dyndns_update: false,
              dyndns_update_ptr: false,
              ipa_automount_location: 'export',
              ipa_hbac_refresh: 30,
              ipa_hbac_search_base: 'cn=hbacSearch,dc=example,dc=com',
              ipa_hbac_selinux: 40,
              ipa_host_search_base: 'cn=hostSearch,dc=example,dc=com',
              ipa_master_domains_search_base: 'cn=masterDomainsSearch,dc=example,dc=com',
              ipa_selinux_search_base: 'cn=selinuxSearch,dc=example,dc=com',
              ipa_subdomains_search_base: 'cn=subdomainsSearch,dc=example,dc=com',
              ipa_views_search_base: 'cn=ipaViewsSearch,dc=example,dc=com',
              krb5_confd_path: '/etc/sssd/krb5',
              krb5_realm: 'EXAMPLE.COM',
              krb5_store_password_if_offline: false,
              ldap_tls_cacert: '/etc/ipa/cacert.crt',
              ldap_tls_cipher_suite: ['HIGH'],
              use_service_discovery: false,
            }
          end

          it { is_expected.to compile.with_all_deps }
          it {
            expected = <<~EXPECTED
              [domain/#{title}]
              ipa_domain = #{facts[:networking][:domain]}
              ipa_server = ipaserver1.#{facts[:networking][:domain]}
              ipa_backup_server = ipaserver2.#{facts[:networking][:domain]}
              ipa_enable_dns_sites = true
              ipa_hostname = ipaclient1.#{facts[:networking][:domain]}
              ipa_server_mode = true
              dyndns_auth = none
              dyndns_force_tcp = false
              dyndns_iface = *
              dyndns_refresh_interval = 20
              dyndns_server = dns1.#{facts[:networking][:domain]}
              dyndns_ttl = 10
              dyndns_update = false
              dyndns_update_ptr = false
              ipa_automount_location = export
              ipa_hbac_refresh = 30
              ipa_hbac_search_base = cn=hbacSearch,dc=example,dc=com
              ipa_hbac_selinux = 40
              ipa_host_search_base = cn=hostSearch,dc=example,dc=com
              ipa_master_domains_search_base = cn=masterDomainsSearch,dc=example,dc=com
              ipa_selinux_search_base = cn=selinuxSearch,dc=example,dc=com
              ipa_subdomains_search_base = cn=subdomainsSearch,dc=example,dc=com
              ipa_views_search_base = cn=ipaViewsSearch,dc=example,dc=com
              krb5_confd_path = /etc/sssd/krb5
              krb5_realm = EXAMPLE.COM
              krb5_store_password_if_offline = false
              ldap_tls_cacert = /etc/ipa/cacert.crt
              ldap_tls_cipher_suite = HIGH
            EXPECTED

            expect(entry_content("puppet_provider_#{title}_ipa")).to content_matching(expected)
          }
        end
      end
    end
  end
end
