# @summary List of valid types for sssd domain ID provider
#
# List of valid types for sssd domain ID provider.  See `sssd::domain`'s
# `id_provider` for the SSSD releases that lack `files` or `idp`.
type Sssd::IdProvider = Enum['proxy','ldap','ipa','ad','idp','files']
