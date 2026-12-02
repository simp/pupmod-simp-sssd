# Define: sssd::domain
#
# This define sets up a domain section in /etc/sssd/conf.d. This domain will
# be named after '$name' and should be listed in `sssd::domains_entries` if
# you wish to activate it.
#
# Each setting is edited in place, so settings in the section that this
# define does not manage are left alone, and a parameter left `undef` leaves
# its setting alone.
#
# You will need to call the associated provider segments to make this fully
# functional.
#
# It is entirely possible to make a configuration file that is complete
# nonsense by failing to set the correct combinations of providers. See the
# SSSD documentation for details.
#
# When you call the associated providers, you should be sure to name them based
# on the name of this domain.
#
# Full documentation of the parameters that map directly to SSSD
# configuration options can be found in the sssd.conf(5) man page.
#
# @param name
#   The name of the domain.
#   This will be placed at [domain/$name] in the configuration file.
#
# @param id_provider
#   The ID provider.
#
#   * `files` is not in SSSD 2.11 and later, or in EL10's SSSD.  There it
#     logs a deprecation warning; use `proxy` with `proxy_lib_name => 'files'`
#     instead.
#   * `idp` needs SSSD 2.11 or later (EL10.1 and later), and fails
#     compilation on an older SSSD.  It also needs the `sssd-idp` package,
#     which this module does not install.
# @param debug_level
# @param debug_timestamps
# @param debug_microseconds
# @param description
# @param min_id
# @param max_id
# @param enumerate
# @param subdomain_enumerate
# @param force_timeout
# @param entry_cache_timeout
# @param entry_cache_user_timeout
# @param entry_cache_group_timeout
# @param entry_cache_netgroup_timeout
# @param entry_cache_service_timeout
# @param entry_cache_sudo_timeout
# @param entry_cache_autofs_timeout
# @param entry_cache_ssh_host_timeout
# @param refresh_expired_interval
# @param cache_credentials
# @param account_cache_expiration
# @param pwd_expiration_warning
# @param use_fully_qualified_names
# @param ignore_group_members
# @param access_provider
# @param auth_provider
#   The authentication provider.  `files` and `idp` have the same limits as
#   for `id_provider`.  Where `files` is unavailable, use `proxy` with
#   `proxy_pam_target` instead.
# @param chpass_provider
# @param sudo_provider
# @param selinux_provider
# @param subdomains_provider
# @param autofs_provider
# @param hostid_provider
# @param re_expression
# @param full_name_format
# @param lookup_family_order
# @param dns_resolver_timeout
# @param dns_discovery_domain
# @param override_gid
# @param case_sensitive
# @param proxy_fast_alias
# @param realmd_tags
# @param proxy_pam_target
# @param proxy_lib_name
# @param ldap_user_search_filter
#
# @param simple_allow_users
#   Users always allowed to log in when `access_provider` is `simple`.
#
#   Rendered as the comma-separated list that the `simple_allow_users` option
#   of `sssd-simple(5)` expects.  When unset or empty, the option is not
#   managed, and `'absent'` removes it.  See `sssd-simple(5)` for how the
#   allow and deny lists interact.
#
#   * Dropping this parameter from a declaration leaves the setting in place,
#     so set it to `'absent'` to stop allowing these users.
#
#   * `sssd.conf` provides no way to quote or escape a comma, so a name that
#     contains one cannot be expressed here and is rejected at compile time.
#     Rendering it would split the name in two and silently produce a rule
#     that matches nobody.
#
# @param simple_deny_users
#   Users always denied access when `access_provider` is `simple`.
#   Rendered like `simple_allow_users`.
#
# @param simple_allow_groups
#   Groups whose members are allowed to log in when `access_provider` is
#   `simple`.  Rendered like `simple_allow_users`.
#
# @param simple_deny_groups
#   Groups whose members are denied access when `access_provider` is
#   `simple`.  Rendered like `simple_allow_users`.
#
# @param custom_options
#   A hash of additional options to add to this domain's section.
#
#   Each entry in the hash is managed as a setting `key = value`, **in
#   addition to** the settings from the other parameters.  A value of
#   `'absent'` removes that setting.  Unlike the `sssd::service::*` classes,
#   this does **not** replace the parameter-driven configuration.
#
#   Use this for any `sssd.conf(5)` domain option that this define does not
#   expose as a parameter:
#
#   ```puppet
#   sssd::domain { 'my.ad.domain':
#     id_provider    => 'ad',
#     custom_options => {
#       'ad_site' => 'Default-First-Site-Name'
#     }
#   }
#   ```
#
#   No error checking is performed.  If a key here duplicates an option that
#   is already set by a parameter, the value here is the one written.
#
# @author https://github.com/simp/pupmod-simp-sssd/graphs/contributors
#
define sssd::domain (
  Sssd::IdProvider                           $id_provider,
  Optional[Sssd::DebugLevel]                 $debug_level                  = undef,
  Boolean                                    $debug_timestamps             = true,
  Boolean                                    $debug_microseconds           = false,
  Optional[String]                           $description                  = undef,
  Integer[0]                                 $min_id                       = 1,
  Integer[0]                                 $max_id                       = 0,
  Boolean                                    $enumerate                    = false,
  Boolean                                    $subdomain_enumerate          = false,
  Optional[Integer]                          $force_timeout                = undef,
  Optional[Integer]                          $entry_cache_timeout          = undef,
  Optional[Integer]                          $entry_cache_user_timeout     = undef,
  Optional[Integer]                          $entry_cache_group_timeout    = undef,
  Optional[Integer]                          $entry_cache_netgroup_timeout = undef,
  Optional[Integer]                          $entry_cache_service_timeout  = undef,
  Optional[Integer]                          $entry_cache_sudo_timeout     = undef,
  Optional[Integer]                          $entry_cache_autofs_timeout   = undef,
  Optional[Integer]                          $entry_cache_ssh_host_timeout = undef,
  Optional[Integer]                          $refresh_expired_interval     = undef,
  Boolean                                    $cache_credentials            = false,
  Integer[0]                                 $account_cache_expiration     = 0,
  Optional[Integer[0]]                       $pwd_expiration_warning       = undef,
  Boolean                                    $use_fully_qualified_names    = false,
  Boolean                                    $ignore_group_members         = true,
  Optional[Sssd::AccessProvider]             $access_provider              = undef,
  Optional[Sssd::AuthProvider]               $auth_provider                = undef,
  Optional[Sssd::ChpassProvider]             $chpass_provider              = undef,
  Optional[Enum['ldap', 'ipa','ad','none']]  $sudo_provider                = undef,
  Optional[Enum['ipa', 'none']]              $selinux_provider             = undef,
  Optional[Enum['ipa', 'ad','none']]         $subdomains_provider          = undef,
  Optional[Enum['ad', 'ldap', 'ipa','none']] $autofs_provider              = undef,
  Optional[Enum['ipa', 'none']]              $hostid_provider              = undef,
  Optional[String]                           $re_expression                = undef,
  Optional[String]                           $full_name_format             = undef,
  Optional[String]                           $lookup_family_order          = undef,
  Integer[0]                                 $dns_resolver_timeout         = 5,
  Optional[String]                           $dns_discovery_domain         = undef,
  Optional[String]                           $override_gid                 = undef,
  Variant[Boolean,Enum['preserving']]        $case_sensitive               = true,
  Boolean                                    $proxy_fast_alias             = false,
  Optional[String]                           $realmd_tags                  = undef,
  Optional[String]                           $proxy_pam_target             = undef,
  Optional[String]                           $proxy_lib_name               = undef,
  Optional[String]                           $ldap_user_search_filter      = undef,
  Optional[Sssd::SimpleAccessList]           $simple_allow_users           = undef,
  Optional[Sssd::SimpleAccessList]           $simple_deny_users            = undef,
  Optional[Sssd::SimpleAccessList]           $simple_allow_groups          = undef,
  Optional[Sssd::SimpleAccessList]           $simple_deny_groups           = undef,
  Optional[Hash]                             $custom_options               = undef,
) {
  # Check the provider first, so domains that use neither never read facts.
  if 'idp' in [$id_provider, $auth_provider] and !sssd::provider_supported('idp') {
    fail("sssd::domain[${name}]: the 'idp' provider needs SSSD 2.11 or later (EL10.1 and later)")
  }

  if 'files' in [$id_provider, $auth_provider] and !sssd::provider_supported('files') {
    if $id_provider == 'files' {
      deprecation("sssd::domain::${name}::id_provider", "sssd::domain[${name}]: this node's SSSD has no 'files' provider. Use id_provider 'proxy' with proxy_lib_name 'files' instead.", false)
    }
    if $auth_provider == 'files' {
      deprecation("sssd::domain::${name}::auth_provider", "sssd::domain[${name}]: this node's SSSD has no 'files' provider. Use auth_provider 'proxy' with proxy_pam_target set to a PAM service instead.", false)
    }
  }

  # Settings left undef are not managed.  subdomain_enumerate has always been
  # written only when it is turned on.
  $_settings = {
    'debug_level'                  => $debug_level,
    'debug_timestamps'             => $debug_timestamps,
    'debug_microseconds'           => $debug_microseconds,
    'description'                  => $description,
    'min_id'                       => $min_id,
    'max_id'                       => $max_id,
    'enumerate'                    => $enumerate,
    'subdomain_enumerate'          => $subdomain_enumerate ? { false => undef, default => $subdomain_enumerate },
    'force_timeout'                => $force_timeout,
    'entry_cache_timeout'          => $entry_cache_timeout,
    'entry_cache_user_timeout'     => $entry_cache_user_timeout,
    'entry_cache_group_timeout'    => $entry_cache_group_timeout,
    'entry_cache_netgroup_timeout' => $entry_cache_netgroup_timeout,
    'entry_cache_service_timeout'  => $entry_cache_service_timeout,
    'entry_cache_sudo_timeout'     => $entry_cache_sudo_timeout,
    'entry_cache_autofs_timeout'   => $entry_cache_autofs_timeout,
    'entry_cache_ssh_host_timeout' => $entry_cache_ssh_host_timeout,
    'refresh_expired_interval'     => $refresh_expired_interval,
    'cache_credentials'            => $cache_credentials,
    'account_cache_expiration'     => $account_cache_expiration,
    'pwd_expiration_warning'       => $pwd_expiration_warning,
    'use_fully_qualified_names'    => $use_fully_qualified_names,
    'ignore_group_members'         => $ignore_group_members,
    'id_provider'                  => $id_provider,
    'auth_provider'                => $auth_provider,
    'access_provider'              => $access_provider,
    'chpass_provider'              => $chpass_provider,
    'sudo_provider'                => $sudo_provider,
    'selinux_provider'             => $selinux_provider,
    'subdomains_provider'          => $subdomains_provider,
    'autofs_provider'              => $autofs_provider,
    'hostid_provider'              => $hostid_provider,
    're_expression'                => $re_expression,
    'full_name_format'             => $full_name_format,
    'lookup_family_order'          => $lookup_family_order,
    'dns_resolver_timeout'         => $dns_resolver_timeout,
    'dns_discovery_domain'         => $dns_discovery_domain,
    'override_gid'                 => $override_gid,
    'case_sensitive'               => $case_sensitive,
    'proxy_fast_alias'             => $proxy_fast_alias,
    'realmd_tags'                  => $realmd_tags,
    'ldap_user_search_filter'      => $ldap_user_search_filter,
    'proxy_pam_target'             => $proxy_pam_target,
    'proxy_lib_name'               => $proxy_lib_name,
  }

  # 'simple' access provider settings, rendered as the comma-separated lists
  # that sssd-simple(5) expects.
  #
  # An empty list is left unmanaged rather than written as a bare 'key =':
  # sssd-simple(5) documents no behaviour for an empty value, so writing one
  # would commit this module to whatever sssd happens to do with it today.
  # 'absent' removes the setting.
  $_simple_access = {
    'simple_allow_users'  => $simple_allow_users,
    'simple_deny_users'   => $simple_deny_users,
    'simple_allow_groups' => $simple_allow_groups,
    'simple_deny_groups'  => $simple_deny_groups,
  }.filter |$_opt, $_value| { $_value == 'absent' or $_value =~ Array[Sssd::IniListItem, 1] }.reduce({}) |$_memo, $_opt| {
    $_memo + { $_opt[0] => $_opt[1] ? { Array => $_opt[1].join(','), default => $_opt[1] } }
  }

  # custom_options are added to the settings above, and win where both set the
  # same setting.
  $_custom_options = pick_default($custom_options, {}).keys.sort.reduce({}) |$_memo, $_opt| {
    $_memo + { $_opt => $custom_options[$_opt] }
  }

  sssd::config::entry { "puppet_domain_${name}":
    section  => "domain/${name}",
    settings => $_settings + $_simple_access + $_custom_options,
  }
}
