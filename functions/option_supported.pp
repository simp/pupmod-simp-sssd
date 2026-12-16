# @summary Returns whether this node's SSSD accepts the given option
#
# Uses the `sssd_version` fact when SSSD is installed.  Before SSSD is
# installed, assumes the newest SSSD that the OS release ships.
#
# * `ipa_enable_dns_sites` was removed in SSSD 2.12.0 and, on the 2.9 branch,
#   in 2.9.8 (EL9.8).  EL8 ships 2.9.4, which still has it.  Before SSSD is
#   installed, EL9 and later are assumed not to have it, which is wrong only
#   for EL9 before 9.8 and EL10 before 10.2; the next run, with the fact,
#   corrects it.
#
# @param option
#   The option to check.
#
# @return [Boolean]
#
function sssd::option_supported(Enum['ipa_enable_dns_sites'] $option) >> Boolean {
  $_version = $facts['sssd_version'] ? {
    String[1] => $facts['sssd_version'],
    default   => undef,
  }

  if $_version =~ Undef {
    Integer($facts['os']['release']['major']) < 9
  } else {
    versioncmp($_version, '2.9.8') < 0 or (versioncmp($_version, '2.10.0') >= 0 and versioncmp($_version, '2.12.0') < 0)
  }
}
