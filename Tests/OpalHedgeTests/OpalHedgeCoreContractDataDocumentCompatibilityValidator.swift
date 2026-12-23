// OpalHedgeCoreContractDataDocumentCompatibilityValidator.swift

import Foundation
import Testing
import OpalHedge

struct OpalHedgeCoreContractDataDocumentCompatibilityValidator {
    @Test("Matches AnyHedge settled contract data document field families")
    func matchAnyHedgeSettledContractDataDocumentFieldFamilies() throws {
        let document = try OpalHedgeContractFixtureBuilder.makeSettledContractDataDocument()
        let dictionary = try documentDictionary(for: document)
        let metadata = try #require(dictionary["metadata"] as? [String: Any])
        let parameters = try #require(dictionary["parameters"] as? [String: Any])
        let fundings = try #require(dictionary["fundings"] as? [[String: Any]])
        let funding = try #require(fundings.first)
        let settlement = try #require(funding["settlement"] as? [String: Any])
        let fees = try #require(dictionary["fees"] as? [[String: Any]])
        let fee = try #require(fees.first)

        #expect(Set(dictionary.keys) == OpalHedgeFixtureReferenceData
            .anyHedgeContractDataDocumentFieldNames)
        #expect(Set(metadata.keys) == OpalHedgeFixtureReferenceData
            .anyHedgeContractMetadataV1FieldNames)
        #expect(Set(parameters.keys) == OpalHedgeFixtureReferenceData
            .anyHedgeContractParametersV1FieldNames)
        #expect(Set(funding.keys) == OpalHedgeFixtureReferenceData
            .anyHedgeContractFundingWithSettlementV1FieldNames)
        #expect(Set(settlement.keys) == OpalHedgeFixtureReferenceData
            .anyHedgeContractAutomatedPayoutV1FieldNames)
        #expect(Set(fee.keys) == OpalHedgeFixtureReferenceData
            .anyHedgeContractFeeFieldNames)
    }

    private func documentDictionary(
        for document: OpalHedge.Core.ContractDataDocument
    ) throws -> [String: Any] {
        try #require(JSONSerialization.jsonObject(
            with: document.utf8Data
        ) as? [String: Any])
    }
}
