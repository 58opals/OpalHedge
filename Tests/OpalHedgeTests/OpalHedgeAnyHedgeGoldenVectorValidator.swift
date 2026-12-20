// OpalHedgeAnyHedgeGoldenVectorValidator.swift

import Foundation
import Testing
import OpalHedge
import OpalHedgeBitcoinCash

struct OpalHedgeAnyHedgeGoldenVectorValidator {
    @Test("Matches upstream hedge ten week AnyHedge golden vector")
    func matchUpstreamHedgeTenWeekAnyHedgeGoldenVector() throws {
        let startingProof = try OpalHedge.Oracle.verifyStartingPriceProof(
            messageHex: OpalHedgeFixtureData.startingOracleMessageHex,
            signatureHex: OpalHedgeFixtureData.startingOracleSignatureHex,
            publicKeyHex: OpalHedgeFixtureData.oraclePublicKeyHex
        )
        let plan = try OpalHedge.Core.ContractPlanner.createPlan(
            from: OpalHedgeFixtureData.contractCreationContext
        )
        let parameterData = try OpalHedgeBitcoinCashAnyHedgeContractParameterData(
            from: plan
        )
        let constructorStackPushHexTexts = try OpalHedgeBitcoinCashAnyHedgeContractParameterEncoder
            .encodeConstructorStackPushes(from: parameterData)
            .map(makeHexText)
        let bytecode = try OpalHedgeBitcoinCashAnyHedgeContractBytecode(
            parameters: parameterData
        )
        let address = try bytecode.deriveContractAddress(network: .mainnet)
        let request = try OpalHedge.Client.Context().createAnyHedgeContractFundingRequest(
            from: plan
        )

        #expect(startingProof == OpalHedgeFixtureData.contractStartingOracleProof)
        #expect(plan.parameters == OpalHedgeFixtureData.contractParameters)
        #expect(constructorStackPushHexTexts == OpalHedgeAnyHedgeGoldenVectorData
            .constructorStackPushHexTexts)
        #expect(makeHexText(bytecode.rawConstructorStackBytecode) == OpalHedgeAnyHedgeGoldenVectorData
            .rawConstructorStackBytecodeHex)
        #expect(bytecode.rawConstructorStackPushes.count == OpalHedgeAnyHedgeGoldenVectorData
            .constructorStackPushCount)
        #expect(bytecode.rawConstructorStackBytecode.count == OpalHedgeAnyHedgeGoldenVectorData
            .rawConstructorStackBytecodeByteCount)
        #expect(bytecode.rawRedeemScriptBytecode.count == OpalHedgeAnyHedgeGoldenVectorData
            .redeemScriptBytecodeByteCount)
        #expect(makeHexText(bytecode.rawRedeemScriptBytecode).hasSuffix(
            OpalHedgeAnyHedgeGoldenVectorData.contractScriptBytecodeSuffixHex
        ))
        #expect(makeHexText(address.rawScriptHash) == OpalHedgeAnyHedgeGoldenVectorData
            .mainnetContractScriptHashHex)
        #expect(address.rawValue == OpalHedgeAnyHedgeGoldenVectorData.mainnetContractAddress)
        #expect(request.fundingOutput.contractAddress == address)
        #expect(request.domainDataDocument.draftData.parameters == plan.parameters)
        #expect(request.domainDataDocument.draftData.metadata == plan.metadata)
        #expect(request.fundingOutput.payoutSatoshis == OpalHedgeAnyHedgeGoldenVectorData
            .payoutSatoshis)
        #expect(request.fundingOutput.dustReserveSatoshis == OpalHedgeAnyHedgeGoldenVectorData
            .dustReserveSatoshis)
        #expect(request.fundingOutput.satoshis == OpalHedgeAnyHedgeGoldenVectorData
            .fundingOutputSatoshis)
        #expect(request.domainDataDocument.jsonText == OpalHedgeAnyHedgeGoldenVectorData
            .contractDataDocumentJsonText)
        #expect(request.rawRedeemScriptBytecode == bytecode.rawRedeemScriptBytecode)
        #expect(request.contractScriptArtifact == .anyHedgeV0_12)
    }

    @Test("Keeps official AnyHedge and PriceOracle source references with vector")
    func keepOfficialAnyHedgeAndPriceOracleSourceReferencesWithVector() {
        #expect(OpalHedgeAnyHedgeGoldenVectorData.sourceUrls.contains(
            OpalHedgeFixtureReferenceData.anyHedgeContractMetadataV1Url
        ))
        #expect(OpalHedgeAnyHedgeGoldenVectorData.sourceUrls.contains(
            OpalHedgeFixtureReferenceData.anyHedgeContractFundingV1Url
        ))
        #expect(OpalHedgeAnyHedgeGoldenVectorData.sourceUrls.contains(
            OpalHedgeFixtureReferenceData.anyHedgeContractAutomatedPayoutV1Url
        ))
        #expect(OpalHedgeAnyHedgeGoldenVectorData.sourceUrls.contains(
            OpalHedgeFixtureReferenceData.priceOracleLibraryUrl
        ))
    }

    @Test("Documents golden vector source reference coverage")
    func documentGoldenVectorSourceReferenceCoverage() {
        for reference in OpalHedgeAnyHedgeGoldenVectorData.sourceReferences {
            #expect(!reference.title.isEmpty)
            #expect(!reference.url.isEmpty)
            #expect(reference.url.hasPrefix("https://"))
            #expect(!reference.coveredFixtureNames.isEmpty)
        }

        let fixtureNames = Set(OpalHedgeAnyHedgeGoldenVectorData.sourceReferences
            .flatMap(\.coveredFixtureNames))
        let expectedFixtureNames: Set<String> = [
            OpalHedgeAnyHedgeGoldenVectorData.upstreamHedgeTenWeekContractMetadataFixtureName,
            OpalHedgeAnyHedgeGoldenVectorData.upstreamHedgeTenWeekContractFundingsFixtureName,
            OpalHedgeAnyHedgeGoldenVectorData.upstreamHedgeTenWeekContractSettlementFixtureName,
            "oraclePublicKeyHex",
            "startingOracleMessageHex",
            "startingOracleSignatureHex"
        ]
        #expect(fixtureNames.isSuperset(of: expectedFixtureNames))
    }

    @Test("Groups golden vector source references by interface family")
    func groupGoldenVectorSourceReferencesByInterfaceFamily() {
        let sourceReferencesByFamily = Dictionary(
            grouping: OpalHedgeAnyHedgeGoldenVectorData.sourceReferences,
            by: \.family
        )
        let expectedSourceFamilies: Set<OpalHedgeFixtureSourceFamilyKind> = [
            .anyHedgeContractMetadata,
            .anyHedgeContractFunding,
            .anyHedgeContractAutomatedPayout,
            .priceOracle
        ]

        #expect(Set(sourceReferencesByFamily.keys) == expectedSourceFamilies)
        #expect(sourceReferencesByFamily[.anyHedgeContractMetadata]?
            .flatMap(\.coveredFixtureNames) == [
                OpalHedgeAnyHedgeGoldenVectorData.upstreamHedgeTenWeekContractMetadataFixtureName
            ])
        #expect(sourceReferencesByFamily[.anyHedgeContractFunding]?
            .flatMap(\.coveredFixtureNames) == [
                OpalHedgeAnyHedgeGoldenVectorData.upstreamHedgeTenWeekContractFundingsFixtureName
            ])
        #expect(sourceReferencesByFamily[.anyHedgeContractAutomatedPayout]?
            .flatMap(\.coveredFixtureNames) == [
                OpalHedgeAnyHedgeGoldenVectorData.upstreamHedgeTenWeekContractSettlementFixtureName
            ])
        #expect(sourceReferencesByFamily[.priceOracle]?.flatMap(\.coveredFixtureNames) == [
            "oraclePublicKeyHex",
            "startingOracleMessageHex",
            "startingOracleSignatureHex"
        ])
    }

    private func makeHexText(_ data: Data) -> String {
        data.map { String(format: "%02x", $0) }.joined()
    }
}
