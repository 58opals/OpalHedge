// OpalHedgeCoreContractDataDocumentUnknownFieldValidator.swift

import Testing
import OpalHedge

struct OpalHedgeCoreContractDataDocumentUnknownFieldValidator {
    @Test("Ignores unknown top-level, parameter, and metadata fields")
    func ignoreUnknownContractDataDocumentFields() throws {
        let referenceDocument = try OpalHedge.Core.ContractDataDocument(
            jsonText: OpalHedgeFixtureData.upstreamHedgeTenWeekContractDataDocumentJsonText
        )
        try expectUnknownFieldIgnored(
            .topLevel("futureExtension"),
            value: ["value": "ignored"],
            in: referenceDocument
        )
        for field in [
            OpalHedgeContractDataDocumentFieldPathData.parameter("futureParameter"),
            .metadata("futureMetadata")
        ] {
            try expectUnknownFieldIgnored(field, in: referenceDocument)
        }
    }

    @Test("Ignores unknown funding, fee, and settlement fields")
    func ignoreUnknownSettledContractDataDocumentFields() throws {
        let referenceDocument = try OpalHedge.Core.ContractDataDocument(
            draftData: makeSettledDraftData()
        )
        for field in [
            OpalHedgeContractDataDocumentFieldPathData.firstFunding("futureFunding"),
            .firstFee("futureFee"),
            .firstFundingSettlement("futureSettlement")
        ] {
            try expectUnknownFieldIgnored(field, in: referenceDocument)
        }
    }

    private func expectUnknownFieldIgnored(
        _ field: OpalHedgeContractDataDocumentFieldPathData,
        value: Any = "ignored",
        in referenceDocument: OpalHedge.Core.ContractDataDocument
    ) throws {
        let jsonText = try OpalHedgeContractDataDocumentMutationTool.makeJsonText(
            replacingFieldAt: field,
            with: value,
            in: referenceDocument.jsonText
        )
        let document = try OpalHedge.Core.ContractDataDocument(jsonText: jsonText)

        #expect(document.draftData == referenceDocument.draftData, "\(field.pathText)")
        #expect(document.jsonText == referenceDocument.jsonText, "\(field.pathText)")
    }

    private func makeSettledDraftData() throws -> OpalHedge.Core.ContractDraftData {
        let plan = try OpalHedge.Core.ContractPlanner.createPlan(
            from: OpalHedgeFixtureData.contractCreationContext
        )

        return OpalHedge.Core.ContractDraftData(
            plan: plan,
            fundings: [
                OpalHedge.Core.ContractFunding(
                    fundingTransactionHash: String(repeating: "1", count: 64),
                    fundingOutputIndex: 1,
                    fundingSatoshis: 5_651_049,
                    settlement: OpalHedge.Core.ContractSettlement(
                        kind: .maturation,
                        settlementTransactionHash: String(repeating: "2", count: 64),
                        shortPayoutInSatoshis: 4_237_288,
                        longPayoutInSatoshis: 1_412_429,
                        settlementMessageHex: OpalHedgeFixtureData.startingOracleMessageHex,
                        settlementSignatureHex: OpalHedgeFixtureData.startingOracleSignatureHex,
                        previousMessageHex: OpalHedgeFixtureData.startingOracleMessageHex,
                        previousSignatureHex: OpalHedgeFixtureData.startingOracleSignatureHex,
                        settlementPrice: 23_600
                    )
                )
            ],
            fees: [
                OpalHedge.Core.ContractFeeData(
                    name: "settlement",
                    description: "Settlement service fee",
                    address: OpalHedgeFixtureData.longPayoutAddress,
                    satoshis: 1_000
                )
            ]
        )
    }
}
