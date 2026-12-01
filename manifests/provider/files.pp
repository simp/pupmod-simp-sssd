# @summary Configures the 'files' id_provider section of a particular domain.
#
# NOTE: This defined type has no effect on SSSD < 1.16.0, and is not
# supported on EL10 and later, whose SSSD (2.10+) no longer has a files
# provider.  Use an `sssd::domain` with `id_provider => 'proxy'` and
# `proxy_lib_name => 'files'` instead.
#
# $name should be the name of the associated domain in sssd.conf.
#
# This is not necessary for the file provider unless you want to use
# files other then /etc/passwd and /etc/group
#
# See man 'sssd-files' for additional information.
#
# @param name
#   The name of the associated domain section in the configuration file.
#
# @param passwd_files
# @param group_files
#
# @author https://github.com/simp/pupmod-simp-sssd/graphs/contributors
#
define sssd::provider::files (
  Optional[Array[Stdlib::Absolutepath]] $passwd_files = undef,
  Optional[Array[Stdlib::Absolutepath]] $group_files  = undef,
) {
  if Integer($facts['os']['release']['major']) >= 10 {
    deprecation("sssd::provider::files::${name}", "sssd::provider::files[${name}] configures the 'files' provider, which SSSD 2.10 and later (EL10+) no longer has. Use an sssd::domain with id_provider 'proxy' and proxy_lib_name 'files' instead.", false)
  }

  # Settings left undef, or set to an empty list, are not managed.
  $_settings = {
    'passwd_files' => $passwd_files ? { Array[Any, 1] => $passwd_files.join(', '), default => undef },
    'group_files'  => $group_files ? { Array[Any, 1] => $group_files.join(', '), default => undef },
  }

  sssd::config::entry { "puppet_provider_${name}_files":
    section  => "domain/${title}",
    settings => $_settings,
  }
}
