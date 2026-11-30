# List of valid type for sssd domain ID provider.
# `files` is deprecated: sssd 2.12 (EL10) no longer has a files provider.
type Sssd::IdProvider = Enum['proxy','ldap','ipa','ad','idp','files']
