# @summary List of valid types for sssd domain authentication provider
#
# List of valid types for sssd domain authentication provider.  See
# `sssd::domain`'s `id_provider` for the SSSD releases that lack `files` or
# `idp`.
type Sssd::AuthProvider = Enum['ldap', 'krb5','ipa','ad','idp','proxy','files', 'none']
