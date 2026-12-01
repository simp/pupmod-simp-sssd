# @summary List of valid type for sssd domain ID provider.
#
# `files` is not supported on EL10+: SSSD 2.10 removed the files provider.
type Sssd::IdProvider = Enum['proxy','ldap','ipa','ad','idp','files']
