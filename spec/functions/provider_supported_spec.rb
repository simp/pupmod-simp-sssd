require 'spec_helper'

describe 'sssd::provider_supported' do
  {
    # [OS major, sssd_version fact] => [files, idp]
    ['8', nil]       => [true, false],
    ['9', nil]       => [true, false],
    ['10', nil]      => [false, true],
    ['8', '2.9.4']   => [true, false],
    ['9', '2.9.9']   => [true, false],
    ['9', '2.11.0']  => [false, true],
    ['10', '2.10.2'] => [false, false],
    ['10', '2.11.1'] => [false, true],
    ['10', '2.13.1'] => [false, true],
  }.each do |(major, version), (files, idp)|
    context "on OS release #{major} with sssd_version #{version.inspect}" do
      let(:facts) do
        f = { os: { release: { major: major } } }
        version ? f.merge(sssd_version: version) : f
      end

      it { is_expected.to run.with_params('files').and_return(files) }
      it { is_expected.to run.with_params('idp').and_return(idp) }
    end
  end

  it { is_expected.to run.with_params('ldap').and_raise_error(%r{expects a match for Enum}) }
end
