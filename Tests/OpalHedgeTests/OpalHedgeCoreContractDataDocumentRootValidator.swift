// OpalHedgeCoreContractDataDocumentRootValidator.swift

import Foundation
import Testing
import OpalHedge

struct OpalHedgeCoreContractDataDocumentRootValidator {
    @Test("Rejects malformed contract data document JSON")
    func rejectMalformedContractDataDocumentJson() {
        for jsonText in ["", "{", #"{"parameters":}"#] {
            #expect(throws: OpalHedge.Core.ContractDataDocumentError.invalidJson) {
                try OpalHedge.Core.ContractDataDocument(utf8Data: Data(jsonText.utf8))
            }
        }
        #expect(throws: OpalHedge.Core.ContractDataDocumentError.invalidJson) {
            try OpalHedge.Core.ContractDataDocument(jsonText: "{")
        }
    }

    @Test("Rejects non-finite contract data document JSON numbers")
    func rejectNonFiniteContractDataDocumentJsonNumbers() {
        let jsonText = OpalHedgeFixtureData.upstreamHedgeTenWeekContractDataDocumentJsonText
            .replacingOccurrences(
                of: #""nominalUnits":1000"#,
                with: #""nominalUnits":1e999"#
            )
        #expect(throws: OpalHedge.Core.ContractDataDocumentError.invalidJson) {
            try OpalHedge.Core.ContractDataDocument(jsonText: jsonText)
        }
    }

    @Test("Rejects contract data document JSON with invalid root object")
    func rejectContractDataDocumentInvalidRootObject() {
        for jsonText in ["[]", #"[{"parameters":{}}]"#] {
            #expect(throws: OpalHedge.Core.ContractDataDocumentError.invalidRootObject) {
                try OpalHedge.Core.ContractDataDocument(utf8Data: Data(jsonText.utf8))
            }
        }
        #expect(throws: OpalHedge.Core.ContractDataDocumentError.invalidRootObject) {
            try OpalHedge.Core.ContractDataDocument(jsonText: "[]")
        }
    }
}
