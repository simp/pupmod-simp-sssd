# This define sets up the 'ipa' provider section of a particular domain.
# $name should be the name of the associated domain in sssd.conf.
#
# See sssd-ipa.conf(5) for additional information.
#
# Regarding: POODLE - CVE-2014-3566
#
# The tls_cipher_suite variable is set to HIGH:-SSLv2 by default because
# OpenLDAP cannot set the SSL provider natively. By default, it will run TLSv1
# but cannot handle TLSv1.2 therefore the SSLv3 ciphers cannot be eliminated.
# Take care to ensure that your clients only connect with TLSv1 if possible.
#
# @param name
# @param ipa_domain
# @param ipa_server
# @param ipa_backup_server
# @param ipa_enable_dns_sites
#   **Deprecated.**  The option never had an effect, because IPA servers do
#   not implement it, and SSSD removed it in 2.9.8 (EL9.8) and 2.12.0 (EL10.2).
#   This parameter will be removed in a future major release.
#
#   * `undef` (the default): not managed, where the installed SSSD still has
#     the option.
#   * A Boolean: written, where the installed SSSD still has the option, with
#     a deprecation warning.
#   * `'absent'`: removed.
#
#   Where the installed SSSD no longer has the option, it is always removed
#   from the section, whatever this is set to, so that SSSD's configuration
#   validation (`sssctl config-check`) passes.  See `sssd::option_supported()`
#   for how the installed SSSD is determined.
#
# @param ipa_hostname
# @param ipa_server_mode
# @param dyndns_auth
# @param dyndns_force_tcp
# @param dyndns_iface
# @param dyndns_refresh_interval
# @param dyndns_server
# @param dyndns_ttl
# @param dyndns_update
# @param dyndns_update_ptr
# @param ipa_automount_location
# @param ipa_hbac_refresh
# @param ipa_hbac_search_base
# @param ipa_hbac_selinux
# @param ipa_host_search_base
# @param ipa_master_domains_search_base
# @param ipa_selinux_search_base
# @param ipa_subdomains_search_base
# @param ipa_views_search_base
# @param krb5_confd_path
# @param krb5_realm
# @param krb5_store_password_if_offline
# @param ldap_tls_cacert
# @param ldap_tls_cipher_suite
# @param use_service_discovery  Whether to add '_srv_' to the list of IPA servers,
#   thereby enabling service discovery of these servers
#
# @author https://github.com/simp/pupmod-simp-sssd/graphs/contributors
#
define sssd::provider::ipa (
  String[1]                      $ipa_domain,
  Array[Simplib::Host]           $ipa_server,
  Optional[Array[Simplib::Host]] $ipa_backup_server              = undef,
  Optional[Variant[Boolean, Enum['absent']]] $ipa_enable_dns_sites = undef,
  Simplib::Hostname              $ipa_hostname                   = $facts['networking']['fqdn'],
  Boolean                        $ipa_server_mode                = false,
  Enum['none','GSS-TSIG']        $dyndns_auth                    = 'GSS-TSIG',
  Optional[Boolean]              $dyndns_force_tcp               = undef,
  Optional[Array[String[1]]]     $dyndns_iface                   = undef,
  Optional[Integer[0]]           $dyndns_refresh_interval        = undef,
  Optional[Simplib::Host]        $dyndns_server                  = undef,
  Optional[Integer[0]]           $dyndns_ttl                     = undef,
  Boolean                        $dyndns_update                  = true,
  Optional[Boolean]              $dyndns_update_ptr              = undef,
  Optional[String]               $ipa_automount_location         = undef,
  Optional[Integer[0]]           $ipa_hbac_refresh               = undef,
  Optional[String]               $ipa_hbac_search_base           = undef,
  Optional[Integer[0]]           $ipa_hbac_selinux               = undef,
  Optional[String]               $ipa_host_search_base           = undef,
  Optional[String]               $ipa_master_domains_search_base = undef,
  Optional[String]               $ipa_selinux_search_base        = undef,
  Optional[String]               $ipa_subdomains_search_base     = undef,
  Optional[String]               $ipa_views_search_base          = undef,
  Optional[Stdlib::AbsolutePath] $krb5_confd_path                = undef,
  Optional[String]               $krb5_realm                     = undef,
  Boolean                        $krb5_store_password_if_offline = true,
  Stdlib::AbsolutePath           $ldap_tls_cacert                = '/etc/ipa/ca.crt',
  Array[String]                  $ldap_tls_cipher_suite          = ['HIGH','-SSLv2'],
  Boolean                        $use_service_discovery          = true,
) {
  if $ipa_enable_dns_sites =~ Boolean {
    deprecation('sssd::provider::ipa::ipa_enable_dns_sites', 'sssd::provider::ipa: ipa_enable_dns_sites is deprecated and will be removed in a future major release. The option never had an effect, and SSSD 2.9.8 and 2.12.0 removed it; it is not written where the installed SSSD lacks it.', false)
  }

  # Earlier releases of this module always wrote ipa_enable_dns_sites, and an
  # SSSD without the option fails its configuration validation on it, so it
  # is removed there even when the parameter is unset.
  $_ipa_enable_dns_sites = sssd::option_supported('ipa_enable_dns_sites') ? {
    true    => $ipa_enable_dns_sites,
    default => 'absent',
  }

  # Settings left undef are not managed.
  $_settings = {
    'ipa_domain'                     => $ipa_domain,
    'ipa_server'                     => $use_service_discovery ? { true => "_srv_,${ipa_server.join(',')}", default => $ipa_server.join(',') },
    'ipa_backup_server'              => $ipa_backup_server.then |$_v| { $_v.join(',') },
    'ipa_enable_dns_sites'           => $_ipa_enable_dns_sites,
    'ipa_hostname'                   => $ipa_hostname,
    'ipa_server_mode'                => $ipa_server_mode,
    'dyndns_auth'                    => $dyndns_auth,
    'dyndns_force_tcp'               => $dyndns_force_tcp,
    'dyndns_iface'                   => $dyndns_iface.then |$_v| { $_v.join(',') },
    'dyndns_refresh_interval'        => $dyndns_refresh_interval,
    'dyndns_server'                  => $dyndns_server,
    'dyndns_ttl'                     => $dyndns_ttl,
    'dyndns_update'                  => $dyndns_update,
    'dyndns_update_ptr'              => $dyndns_update_ptr,
    'ipa_automount_location'         => $ipa_automount_location,
    'ipa_hbac_refresh'               => $ipa_hbac_refresh,
    'ipa_hbac_search_base'           => $ipa_hbac_search_base,
    'ipa_hbac_selinux'               => $ipa_hbac_selinux,
    'ipa_host_search_base'           => $ipa_host_search_base,
    'ipa_master_domains_search_base' => $ipa_master_domains_search_base,
    'ipa_selinux_search_base'        => $ipa_selinux_search_base,
    'ipa_subdomains_search_base'     => $ipa_subdomains_search_base,
    'ipa_views_search_base'          => $ipa_views_search_base,
    'krb5_confd_path'                => $krb5_confd_path,
    'krb5_realm'                     => $krb5_realm,
    'krb5_store_password_if_offline' => $krb5_store_password_if_offline,
    'ldap_tls_cacert'                => $ldap_tls_cacert,
    'ldap_tls_cipher_suite'          => $ldap_tls_cipher_suite.join(':'),
  }

  sssd::config::entry { "puppet_provider_${name}_ipa":
    section  => "domain/${title}",
    settings => $_settings,
  }
}
