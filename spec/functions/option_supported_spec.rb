require 'spec_helper'

describe 'sssd::option_supported' do
  {
    # [OS major, sssd_version fact] => ipa_enable_dns_sites
    ['8', nil]       => true,
    ['9', nil]       => false,
    ['10', nil]      => false,
    ['8', '2.9.4']   => true,
    ['9', '2.9.7']   => true,
    ['9', '2.9.8']   => false,
    ['9', '2.9.9']   => false,
    ['10', '2.10.2'] => true,
    ['10', '2.11.1'] => true,
    ['10', '2.12.0'] => false,
    ['10', '2.13.1'] => false,
  }.each do |(major, version), supported|
    context "on OS release #{major} with sssd_version #{version.inspect}" do
      let(:facts) do
        f = { os: { release: { major: major } } }
        version ? f.merge(sssd_version: version) : f
      end

      it { is_expected.to run.with_params('ipa_enable_dns_sites').and_return(supported) }
    end
  end

  it { is_expected.to run.with_params('ldap_uri').and_raise_error(%r{expects a match for Enum}) }
end
