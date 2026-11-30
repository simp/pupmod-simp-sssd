# List of valid types for sssd domain authentication provider
# `files` is deprecated: sssd 2.12 (EL10) no longer has a files provider.
type Sssd::AuthProvider = Enum['ldap', 'krb5','ipa','ad','idp','proxy','files', 'none']
