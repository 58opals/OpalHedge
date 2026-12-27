# Opal Hedge

Swift-native, AnyHedge-compatible Bitcoin Cash hedge contract library for apps, wallets, and server-side Swift.

Opal Hedge is an open-source Swift package for building AnyHedge-compatible Bitcoin Cash hedge contract functionality. It is intended for Swift developers who want native BCH value-locking primitives without JavaScript, WebView, or dependency on General Protocols runtime code. The project goal is an independent Swift implementation that remains compatible at the protocol layer.

## Status

Status: Pilot on develop.

This package is in Pilot for Opal Wallet integration as a protocol and data library. The current focus is deterministic AnyHedge-compatible data, oracle proof handling, payout math, contract bytecode artifacts, funding data, settlement data, and plan-first client APIs.

See [Changelog](CHANGELOG.md) for notable public-facing package changes.

For the Opal Wallet Pilot path, the intended dependency route is `OpalHedge` into `OpalBase`, then Opal Wallet consumes the wallet-facing hedge facade exposed by Opal Base. Opal Hedge owns protocol data and verification. Opal Base owns reusable wallet integration, transaction construction, signing, broadcast, and Bitcoin Cash app-domain adapters. Opal Wallet owns product UI, Pilot gates, copy, routing, and app persistence policy.

Currently supported:

- AnyHedge-compatible metadata, parameter, funding, fee, and settlement data.
- Price oracle message parsing and signature verification.
- Hedge-side payout calculation for maturation and liquidation paths.
- AnyHedge v0.12 script bytecode composition and constructor parameter encoding.
- P2SH CashAddr contract address derivation for Bitcoin Cash networks.
- Funding request, funding record, settlement request, settlement record, and settlement summary value types.
- USD simple hedge thirty day policy defaults.
- Golden tests against upstream AnyHedge-style fixture data.

Not yet supported:

- Transaction signing.
- Transaction broadcast.
- Wallet UI.
- Liquidity provider discovery.
- Merchant invoicing.
- Early settlement user flows.

See [Opal Wallet Pilot Integration](Docs/OpalWalletPilotIntegration.md) for the supported integration boundary and checklist.

## Requirements

- Swift tools version: `6.4`
- Platforms: `macOS 27.2`, `iOS 27.2`, `watchOS 27.2`, `tvOS 27.2`, `visionOS 27.2`
- Xcode's Metal Toolchain component, required by the current OpalCrypto build plugin.

Use the Xcode 27 family with a compiler supporting Swift tools 6.4 and Swift 6 language mode. The supported platform versions above are 27.2 deployment minimums; a newer selected 27.x SDK does not raise them. Before validation, record the active developer-directory selection and overrides, Xcode build, effective Swift compiler and each selected SDK version/path. Record the Metal compiler version and tool paths separately. After any of these inputs changes, use a new external scratch or derived-data lane and rerun the affected builds and tests against the existing dependency lock. Preserve earlier receipts and normal signing/security/plugin settings; selecting newer tools neither updates package pins nor renews earlier validation.

## Installation

For the pilot, replace the placeholder with the full commit hash of a reviewed public `develop` revision.

```swift
.package(
    url: "https://github.com/58opals/OpalHedge.git",
    revision: "<reviewed-public-develop-commit>"
)
```

The package pins exact public revisions of `OpalCrypto` and `OpalDiagnostics` in [Package.swift](Package.swift). [Package.resolved](Package.resolved) records the complete resolved graph. No SemVer tag is prepared by this migration.

Then depend on the `OpalHedge` library product:

```swift
.product(name: "OpalHedge", package: "OpalHedge")
```

The package exposes one umbrella module:

```swift
import OpalHedge
```

For the Opal Wallet pilot, use the [recommended dependency path](Docs/OpalWalletPilotIntegration.md#recommended-dependency-path) through Opal Base. The guide lists the temporary exceptions before the facade is available.

## Public API Shape

The public facade is organized by domain:

```swift
OpalHedge.Core
OpalHedge.Oracle
OpalHedge.BitcoinCash
OpalHedge.Client
```

The package also contains implementation targets named `OpalHedgeCore`, `OpalHedgeOracle`, `OpalHedgeBitcoinCash`, and `OpalHedgeClient`. Application code should prefer the umbrella `OpalHedge` module unless it needs a specific implementation target.

## Quick Start

Verify a starting oracle proof:

```swift
let startingProof = try OpalHedge.Oracle.verifyStartingPriceProof(
    messageHex: startingOracleMessageHex,
    signatureHex: startingOracleSignatureHex,
    publicKeyHex: oraclePublicKeyHex
)
```

Create a contract creation context and derive a reusable contract plan:

```swift
let creationContext = try OpalHedge.Core.ContractCreationContext(
    takerSide: .short,
    makerSide: .long,
    startingOracleProof: startingProof,
    shortPayoutAddress: "bitcoincash:qq59hv6s3qdjrtyfwfxxldkuj9xsjmx48vrz882knz",
    longPayoutAddress: "bitcoincash:qpzlruwy4xu5rxjs3z37nsj29y7h59gwvsu4ddp0u4",
    shortLockScriptHex: shortLockScriptHex,
    longLockScriptHex: longLockScriptHex,
    nominalUnits: 1_000,
    maturityTimestamp: maturityTimestamp,
    isSimpleHedge: 1,
    highLiquidationPriceMultiplier: 10,
    lowLiquidationPriceMultiplier: 0.75,
    enableMutualRedemption: 1,
    shortMutualRedeemPublicKeyHex: shortMutualRedeemPublicKeyHex,
    longMutualRedeemPublicKeyHex: longMutualRedeemPublicKeyHex,
    minerCostInSatoshis: 632
)

let contractPlan = try OpalHedge.Core.ContractPlan(
    from: creationContext
)
```

Build AnyHedge-compatible funding data:

The client verifies the starting oracle proof against the plan’s oracle key when creating a funding request, including from a manually constructed plan. The initializer that takes a funding output, document, bytecode and script artifact stores those values as supplied. Use the validating client path for data you receive. When mutual redemption is enabled, both mutual-redemption keys must encode valid compressed secp256k1 points. Disabled mutual redemption continues to accept compressed placeholder keys.

```swift
let clientContext = OpalHedge.Client.Context()
let fundingRequest = try clientContext.createAnyHedgeContractFundingRequest(
    from: contractPlan,
    network: .mainnet
)

let fundingReview = fundingRequest.reviewSummary
let fundingDocument = fundingRequest.domainDataDocument
```

Present the review summary to the user and keep the document in private storage. Keep addresses, amounts and document contents out of logs. Once a funding transaction exists, record its output.

```swift
let fundingRecord = try clientContext.createAnyHedgeContractFundingRecord(
    from: contractPlan,
    fundingTransactionHash: fundingTransactionHash,
    fundingOutputIndex: fundingOutputIndex
)
```

Create settlement data from verified oracle proofs. Settlement request creation verifies both proofs against the funded contract's oracle public key before calculating the settlement:

```swift
let previousOracleProof = try OpalHedge.Oracle.verifySettlementOracleProof(
    messageHex: previousOracleMessageHex,
    signatureHex: previousOracleSignatureHex,
    publicKeyHex: oraclePublicKeyHex
)
let settlementOracleProof = try OpalHedge.Oracle.verifySettlementOracleProof(
    messageHex: settlementOracleMessageHex,
    signatureHex: settlementOracleSignatureHex,
    publicKeyHex: oraclePublicKeyHex
)

let settlementSummary = try clientContext.createAnyHedgeContractSettlementSummary(
    from: contractPlan,
    fundingTransactionHash: fundingTransactionHash,
    fundingOutputIndex: fundingOutputIndex,
    previousOracleProof: previousOracleProof,
    settlementOracleProof: settlementOracleProof,
    settlementTransactionHash: settlementTransactionHash
)

let settlementReview = settlementSummary.reviewSummary
let settlementDocument = settlementSummary.domainDataDocument
```

## Presets

The first product slice includes a fixed USD, hedge-side, thirty day preset:

```swift
let preset = OpalHedge.Core.ContractPreset.usdSimpleHedgeThirtyDay
```

The preset describes policy defaults. Contract creation still requires concrete oracle proofs, payout addresses, locking scripts, mutual redemption public keys, and timing values.

## License

Opal Hedge is available under the [Apache License 2.0](LICENSE). The embedded AnyHedge program retains its [upstream MIT notice and artifact provenance](Docs/AnyHedgeProvenance.md).

## Validation

Tests own oracle verification, payout arithmetic, contract bytecode, compatibility vectors, and funding/settlement data. Product presets and exact numeric boundaries are contracts, even when expressed as constants. Keep composed contract fixtures in their owning lifecycle suite and retain every distinct payout, dust, address, and validation assertion when consolidating duplicate setup.

Use the focused development lane for routine feedback, then select the owning suite for a feature change:

```sh
scripts/validate.sh
scripts/validate.sh focused OpalHedgeOracleStartingPriceProofValidator
scripts/validate.sh assurance
```

The default `develop` lane runs facade, upstream golden-vector, oracle signature, settlement arithmetic and artifact provenance contracts. This is a representative subset, not full package assurance. `focused` uses a literal substring of a discovered identifier and rejects empty/no-match selections. Every lane reports selected/total definitions; add leading `--list` to inspect selection without execution. `assurance` keeps all tests, including funding, settlement, lifecycle, malformed-input and diagnostics contracts. These tests use local fixture data and do not contact live oracle or liquidity services.

Discovery compiles the test products once with the tracked `Package.resolved`; execution reuses them within the same invocation. There is no separate `swift build` prerequisite. SwiftPM checks incremental inputs on subsequent invocations and the script rejects lock changes. Build products default to `.build/validation`; set absolute `OPAL_VALIDATION_SCRATCH_PATH` to select a different or fresh toolchain lane. Do not independently reuse `--skip-build` after source, dependency or toolchain changes. Run complete assurance and required platform checks for a publication or release; a focused pass does not replace them.

Historical result: passed on 2026-07-05 with 276 tests in 48 suites. This dated result is not a count or acceptance claim for the current tree.

## Development

The `Dependency graph` workflow runs on pushes and pull requests. It resolves the published package graph and requires the tracked lockfile to remain unchanged before accepting dependency updates; it does not replace the test suite.

Run complete offline assurance explicitly:

```sh
scripts/validate.sh assurance
```

The tests use Swift Testing and cover oracle parsing, oracle signature verification, contract planning, payout math, AnyHedge contract data documents, constructor parameter encoding, script bytecode composition, CashAddr derivation, funding lifecycle values, and settlement lifecycle values.
