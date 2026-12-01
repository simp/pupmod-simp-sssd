# @summary Returns whether this node's SSSD has the given domain provider
#
# Uses the `sssd_version` fact when SSSD is installed.  Before SSSD is
# installed, assumes the SSSD that the OS release ships.
#
# * `files` was removed upstream in SSSD 2.11.0.  EL10 builds SSSD without it
#   from its first release (SSSD 2.10.2), so it is unsupported on EL10 and
#   later whatever the SSSD version.
# * `idp` was added in SSSD 2.11.0 (EL10.1 and later).  Before SSSD is
#   installed, EL10 is assumed to have it, which is wrong only for EL10.0
#   (SSSD 2.10.2); there the next run, with the fact, fails instead.  It also
#   needs the `sssd-idp` package, which this function does not check.
#
# @param provider
#   The provider to check.
#
# @return [Boolean]
#
function sssd::provider_supported(Enum['files', 'idp'] $provider) >> Boolean {
  $_el_major = Integer($facts['os']['release']['major'])
  $_version  = $facts['sssd_version'] ? {
    String[1] => $facts['sssd_version'],
    default   => undef,
  }

  if $provider == 'files' {
    $_el_major < 10 and ($_version =~ Undef or versioncmp($_version, '2.11.0') < 0)
  } elsif $_version =~ Undef {
    $_el_major >= 10
  } else {
    versioncmp($_version, '2.11.0') >= 0
  }
}
