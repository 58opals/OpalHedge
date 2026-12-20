// OpalHedgeBitcoinCashAnyHedgeContractFundingRecordValidator.swift

import Testing
import OpalHedge
import OpalHedgeBitcoinCash

struct OpalHedgeBitcoinCashAnyHedgeContractFundingRecordValidator {
    @Test("Creates AnyHedge contract funding record")
    func createAnyHedgeContractFundingRecord() throws {
        let bundle = try makeBundle()
        let record = try bundle.createFundingRecord(
            fundingTransactionHash: String(repeating: "1", count: 64),
            fundingOutputIndex: 0
        )
        let expectedFunding = OpalHedge.Core.ContractFunding(
            fundingTransactionHash: String(repeating: "1", count: 64),
            fundingOutputIndex: 0,
            fundingSatoshis: 5_651_049
        )

        #expect(record.funding == expectedFunding)
        #expect(record.fundingOutput == bundle.fundingRequest.fundingOutput)
        #expect(record.draftData.fundings == [expectedFunding])
        #expect(record.draftData.fees == bundle.fundingRequest.domainDataDocument.draftData.fees)
        #expect(record.dataDocument.jsonText.contains("\"fundingSatoshis\":5651049"))
        #expect(record.dataDocument.jsonText.contains("\"fundingOutputIndex\":0"))
    }

    @Test("Appends AnyHedge contract funding record to existing fundings")
    func appendAnyHedgeContractFundingRecordToExistingFundings() throws {
        let existingFunding = OpalHedge.Core.ContractFunding(
            fundingTransactionHash: String(repeating: "0", count: 64),
            fundingOutputIndex: 0,
            fundingSatoshis: 5_651_049
        )
        let bundle = try makeBundle(fundings: [existingFunding])
        let record = try bundle.createFundingRecord(
            fundingTransactionHash: String(repeating: "1", count: 64),
            fundingOutputIndex: 1,
            fundingSatoshis: 5_651_049
        )

        #expect(record.draftData.fundings.first == existingFunding)
        #expect(record.draftData.fundings.last == record.funding)
        #expect(record.draftData.fundings.count == 2)
    }

    @Test("Reconstructs AnyHedge contract funding record from data document")
    func reconstructAnyHedgeContractFundingRecordFromDataDocument() throws {
        let bundle = try makeBundle()
        let record = try bundle.createFundingRecord(
            fundingTransactionHash: String(repeating: "1", count: 64),
            fundingOutputIndex: 0
        )
        let decodedDocument = try OpalHedge.Core.ContractDataDocument(
            jsonText: record.dataDocument.jsonText
        )
        let reconstructedRecord = try OpalHedge.BitcoinCash
            .AnyHedgeContractFundingRecord(
                dataDocument: decodedDocument
            )

        #expect(reconstructedRecord == record)
        #expect(reconstructedRecord.fundingOutput.contractAddress.rawValue ==
            "bitcoincash:ppk0waq58v6sgc2g4y8nlypykt7ev4q7tsa5nzzwvx")
    }

    @Test("Rejects invalid AnyHedge contract funding record")
    func rejectInvalidAnyHedgeContractFundingRecord() throws {
        let bundle = try makeBundle()
        let hashError = OpalHedgeTypedErrorCaptureTool.captureFundingRecordError {
            _ = try bundle.createFundingRecord(
                fundingTransactionHash: "zz",
                fundingOutputIndex: 0
            )
        }
        let satoshisError = OpalHedgeTypedErrorCaptureTool.captureFundingRecordError {
            _ = try bundle.createFundingRecord(
                fundingTransactionHash: String(repeating: "1", count: 64),
                fundingOutputIndex: 0,
                fundingSatoshis: 5_651_048
            )
        }
        let outputIndexError = OpalHedgeTypedErrorCaptureTool.captureFundingRecordError {
            _ = try bundle.createFundingRecord(
                fundingTransactionHash: String(repeating: "1", count: 64),
                fundingOutputIndex: 4_294_967_296
            )
        }

        #expect(hashError == .invalidFundingTransactionHash("zz"))
        #expect(
            satoshisError == .inconsistentFundingSatoshis(
                expected: 5_651_049,
                actual: 5_651_048
            )
        )
        #expect(outputIndexError == .invalidFundingOutputIndex(4_294_967_296))
    }

    @Test("Rejects invalid AnyHedge contract funding record data document")
    func rejectInvalidAnyHedgeContractFundingRecordDataDocument() throws {
        let missingFundingDocument = try OpalHedge.Core.ContractDataDocument(
            jsonText: OpalHedgeFixtureData.upstreamHedgeTenWeekContractDataDocumentJsonText
        )
        let missingFundingError = OpalHedgeTypedErrorCaptureTool.captureFundingRecordError {
            _ = try OpalHedge.BitcoinCash.AnyHedgeContractFundingRecord(
                dataDocument: missingFundingDocument
            )
        }
        let record = try makeBundle().createFundingRecord(
            fundingTransactionHash: String(repeating: "1", count: 64),
            fundingOutputIndex: 0
        )
        let invalidSatoshisDocument = try OpalHedge.Core.ContractDataDocument(
            jsonText: record.dataDocument.jsonText.replacingOccurrences(
                of: #""fundingSatoshis":5651049"#,
                with: #""fundingSatoshis":5651048"#
            )
        )
        let invalidSatoshisError = OpalHedgeTypedErrorCaptureTool.captureFundingRecordError {
            _ = try OpalHedge.BitcoinCash.AnyHedgeContractFundingRecord(
                dataDocument: invalidSatoshisDocument
            )
        }
        let invalidOutputIndexError = OpalHedgeTypedErrorCaptureTool.captureConstraintError {
            _ = try OpalHedge.Core.ContractDataDocument(
                jsonText: record.dataDocument.jsonText.replacingOccurrences(
                    of: #""fundingOutputIndex":0"#,
                    with: #""fundingOutputIndex":4294967296"#
                )
            )
        }

        #expect(missingFundingError == .missingFundingRecord(index: 0))
        #expect(
            invalidSatoshisError == .inconsistentFundingSatoshis(
                expected: 5_651_049,
                actual: 5_651_048
            )
        )
        #expect(
            invalidOutputIndexError == .invalidNonnegativeInteger(
                name: "fundings[0].fundingOutputIndex",
                value: 4_294_967_296
            )
        )
    }

    @Test("Rejects settled funding record data document")
    func rejectSettledFundingRecordDataDocument() throws {
        let fundingRecord = try OpalHedge.Client.Context().createAnyHedgeContractFundingRecord(
            from: OpalHedgeContractFixtureBuilder.makeVerifiedCreationContext(),
            fundingTransactionHash: String(repeating: "1", count: 64),
            fundingOutputIndex: 0
        )
        let settlementRequest = try fundingRecord.createSettlementRequest(
            previousOracleProof: OpalHedgeContractFixtureBuilder
                .makeVerifiedStartingSettlementOracleProof(),
            settlementOracleProof: OpalHedgeContractFixtureBuilder
                .makeVerifiedSettlementOracleProof()
        )
        let settlementRecord = try settlementRequest.createSettlementRecord(
            settlementTransactionHash: String(repeating: "2", count: 64)
        )
        let settledDocument = try OpalHedge.Core.ContractDataDocument(
            jsonText: settlementRecord.dataDocument.jsonText
        )
        let error = OpalHedgeTypedErrorCaptureTool.captureFundingRecordError {
            _ = try OpalHedge.BitcoinCash.AnyHedgeContractFundingRecord(
                dataDocument: settledDocument
            )
        }

        #expect(error == .fundingAlreadySettled(index: 0))
    }

    private func makeBundle(
        fundings: [OpalHedge.Core.ContractFunding] = []
    ) throws -> OpalHedgeBitcoinCashAnyHedgeContractBundle {
        try OpalHedgeBitcoinCashAnyHedgeContractBundle(
            plan: OpalHedge.Core.ContractPlan(
                from: OpalHedgeFixtureData.contractCreationContext
            ),
            fundings: fundings
        )
    }
}
