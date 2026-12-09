# GBO wallet integration

Retains the optional issuer metadata cache setting. Cache synchronization is
supplied by upstream PR #562. Storage uses the official 0.27.1 release,
including the merged Keychain overwrite fix; no GBO storage fork is needed.

The transfer dependency points to `jeroendk/eudi-lib-ios-iso18013-data-transfer`
0.30.1-gbo.1, which in turn selects the GBO security fork.

Upstream base: `95f6eeb88f0eda02e64ebbb08014e89de0440b0b`.
`main` follows upstream; `gbo/main` contains these integration changes.
The GBO dependency tags are reserved and have not been created or pushed.
Publication, lockfile refresh and the final app dependency switch are pending.
The existing app builds retain the validated prepared SDK set in the meantime.

The public fork version is `0.62.2001` and selects transfer `0.30.1001`
and security `0.31.3001`. Numeric fork versions allow the existing upstream
DC-API version range to resolve the same shared GBO packages.

## Credential identifiers after a refresh

The stored authorization of a document keeps the credential identifiers of
its token response (`AuthorizedRequestData` in `Extensions.swift`). Data
stored before has no identifiers and still loads. A background re-issuance
then names a `credential_identifier` instead of falling back to
`credential_configuration_id` (OpenID4VCI 1.0 section 8.2).

The OpenID4VCI dependency points to `jeroendk/eudi-lib-ios-openid4vci-swift`
`0.55.7001`, which keeps the identifiers of a refresh response. The kit
version with this change is `0.62.2002`.
Tests: `Tests/EudiWalletKitTests/AuthorizedRequestDataTests.swift`.
