// OpalHedgeCoreContractDataDocumentMissingFieldValidator~Support.swift

import Testing
import OpalHedge

extension OpalHedgeCoreContractDataDocumentMissingFieldValidator {
    func expectMissingOptionalSettlementField(
        _ fieldName: String,
        in settlement: OpalHedge.Core.ContractSettlement
    ) throws {
        switch fieldName {
        case "settlementMessage":
            #expect(settlement.settlementMessageHex == nil)
        case "settlementSignature":
            #expect(settlement.settlementSignatureHex == nil)
        case "previousMessage":
            #expect(settlement.previousMessageHex == nil)
        case "previousSignature":
            #expect(settlement.previousSignatureHex == nil)
        case "settlementPrice":
            #expect(settlement.settlementPrice == nil)
        default:
            try #require(Bool(false))
        }
    }
}
