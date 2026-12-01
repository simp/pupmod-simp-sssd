# @summary List of valid types for sssd domain authentication provider
#
# `files` is not supported on EL10+: SSSD 2.10 removed the files provider.
type Sssd::AuthProvider = Enum['ldap', 'krb5','ipa','ad','idp','proxy','files', 'none']
