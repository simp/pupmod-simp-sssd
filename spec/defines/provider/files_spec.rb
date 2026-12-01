require 'spec_helper'
require_relative '../../lib/sssd_spec_helpers'

describe 'sssd::provider::files' do
  context 'supported operating systems' do
    on_supported_os.each do |os, os_facts|
      context "on #{os}" do
        let(:facts) { os_facts }
        let(:title) { 'test_files_provider' }

        context('the EL10 warning') do
          # A title no other example uses, so rspec-puppet compiles afresh
          # instead of returning a cached catalog that skipped deprecation().
          let(:title) { 'warn_files' }

          it 'warns only on EL10 and later' do
            if os_facts.dig(:os, :release, :major).to_i >= 10
              expect(Puppet).to receive(:deprecation_warning).with(%r{SSSD 2\.10 and later}, "sssd::provider::files::#{title}")
            else
              expect(Puppet).not_to receive(:deprecation_warning)
            end

            is_expected.to compile.with_all_deps
          end
        end

        context('with default parameters') do
          it { is_expected.to compile.with_all_deps }

          it {
            expected = <<~EOM
              [domain/#{title}]
            EOM

            expect(entry_content("puppet_provider_#{title}_files")).to content_matching(expected)
          }
        end

        context('with explicit parameters') do
          let(:params) do
            {
              passwd_files: [ '/etc/passwd1', '/etc/passwd2'],
              group_files: [ '/etc/group1', '/etc/group2'],
            }
          end

          it { is_expected.to compile.with_all_deps }

          it {
            expected = <<~EOM
              [domain/#{title}]
              passwd_files = /etc/passwd1, /etc/passwd2
              group_files = /etc/group1, /etc/group2
            EOM

            expect(entry_content("puppet_provider_#{title}_files")).to content_matching(expected)
          }
        end
      end
    end
  end
end
