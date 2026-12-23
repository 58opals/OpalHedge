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
        let referenceDocument = try OpalHedgeContractFixtureBuilder.makeSettledContractDataDocument()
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
}
