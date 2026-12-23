// OpalHedgeCoreContractDataDocumentDecodeValidator~Support.swift

import Testing
import OpalHedge

extension OpalHedgeCoreContractDataDocumentDecodeValidator {
    func rejectInvalidContractDataDocumentIntegerFields(
        replacingWithRawJSONValue rawJSONValue: String
    ) throws {
        for fieldPath in integerFieldPaths {
            let jsonText = try OpalHedgeContractDataDocumentMutationTool.makeJsonText(
                replacingFieldAt: fieldPath,
                withRawJSONValue: rawJSONValue,
                in: try makeSourceJsonText(for: fieldPath)
            )
            let error = OpalHedgeTypedErrorCaptureTool.captureContractDataDocumentError {
                _ = try OpalHedge.Core.ContractDataDocument(jsonText: jsonText)
            }

            OpalHedgeContractDataDocumentErrorExpectationTool.expectInvalidFieldType(
                error,
                at: fieldPath,
                expectedFieldType: "integer"
            )
        }
    }

    var integerFieldPaths: [OpalHedgeContractDataDocumentFieldPathData] {
        [
            .parameter("lowLiquidationPrice"),
            .parameter("highLiquidationPrice"),
            .parameter("startTimestamp"),
            .parameter("maturityTimestamp"),
            .parameter("nominalUnitsXSatsPerBch"),
            .parameter("satsForNominalUnitsAtHighLiquidation"),
            .parameter("payoutSats"),
            .parameter("enableMutualRedemption"),
            .metadata("startPrice"),
            .metadata("durationInSeconds"),
            .metadata("hedgeInputInSatoshis"),
            .metadata("longInputInSatoshis"),
            .metadata("minerCostInSatoshis"),
            .firstFunding("fundingOutputIndex"),
            .firstFunding("fundingSatoshis"),
            .firstFee("satoshis"),
            .firstFundingSettlement("hedgePayoutInSatoshis"),
            .firstFundingSettlement("longPayoutInSatoshis"),
            .firstFundingSettlement("settlementPrice")
        ]
    }

    var numberFieldPaths: [OpalHedgeContractDataDocumentFieldPathData] {
        [
            .metadata("nominalUnits"),
            .metadata("lowLiquidationPriceMultiplier"),
            .metadata("highLiquidationPriceMultiplier"),
            .metadata("hedgeInputInOracleUnits"),
            .metadata("longInputInOracleUnits")
        ]
    }

    func makeSourceJsonText(
        for fieldPath: OpalHedgeContractDataDocumentFieldPathData
    ) throws -> String {
        switch fieldPath {
        case .firstFunding,
            .firstFee,
            .firstFundingSettlement:
            return try OpalHedgeContractFixtureBuilder.makeSettledContractDataDocument().jsonText
        default:
            return OpalHedgeFixtureData.upstreamHedgeTenWeekContractDataDocumentJsonText
        }
    }
}
