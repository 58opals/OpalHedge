// OpalHedgeCoreContractPlannerValidator.swift

import Testing
import OpalHedge

struct OpalHedgeCoreContractPlannerValidator {
    @Test("Derives a plan, parameters, and metadata from validated funding amounts")
    func deriveContractPlanFromDerivationContext() throws {
        let creationContext = OpalHedgeFixtureData.contractCreationContext
        let fundingAmounts = try OpalHedge.Core.ContractFundingAmounts(from: creationContext)
        let context = try OpalHedge.Core.ContractPlanDerivationContext(
            creationContext: creationContext,
            fundingAmounts: fundingAmounts
        )
        let expectedPlan = try OpalHedge.Core.ContractPlanner.createPlan(from: creationContext)
        let plan = try OpalHedge.Core.ContractPlan(from: context)

        #expect(plan == expectedPlan)
        #expect(try OpalHedge.Core.ContractParameters(from: context) == expectedPlan.parameters)
        #expect(try OpalHedge.Core.ContractMetadata(from: context) == expectedPlan.metadata)
    }

    @Test("Rejects funding derived from a different creation context")
    func rejectInconsistentFundingAmounts() {
        let mismatchedContext = OpalHedgeContractFixtureBuilder.makeCreationContext(
            nominalUnits: 900
        )
        let error = OpalHedgeTypedErrorCaptureTool.captureConstraintError {
            let fundingAmounts = try OpalHedge.Core.ContractFundingAmounts(
                from: mismatchedContext
            )
            _ = try OpalHedge.Core.ContractPlanDerivationContext(
                creationContext: OpalHedgeFixtureData.contractCreationContext,
                fundingAmounts: fundingAmounts
            )
        }

        #expect(
            error == .inconsistentContractFundingAmount(
                name: "nominalUnitsXSatsPerBitcoinCash",
                expected: 100_000_000_000,
                actual: 90_000_000_000
            )
        )
    }

    @Test("Derives upstream hedge10week contract funding amounts")
    func deriveUpstreamHedgeTenWeekContractFundingAmounts() throws {
        let fundingAmounts = try OpalHedge.Core.ContractFundingAmounts(
            from: OpalHedgeFixtureData.contractCreationContext
        )

        #expect(fundingAmounts.lowLiquidationPrice == 17_700)
        #expect(fundingAmounts.highLiquidationPrice == 236_000)
        #expect(fundingAmounts.nominalUnitsXSatsPerBitcoinCash == 100_000_000_000)
        #expect(fundingAmounts.satsForNominalUnitsAtHighLiquidation == 0)
        #expect(fundingAmounts.satsForNominalUnitsAtLowLiquidation == 5_649_717)
        #expect(fundingAmounts.satsForNominalUnitsAtStart == 4_237_288)
        #expect(fundingAmounts.shortInputInSatoshis == 4_237_288)
        #expect(fundingAmounts.longInputInSatoshis == 1_412_429)
        #expect(fundingAmounts.payoutSats == 5_649_717)
    }

    @Test("Rejects funding amounts above maximum contract satoshis")
    func rejectFundingAmountsAboveMaximumContractSatoshis() {
        let context = OpalHedgeContractFixtureBuilder.makeCreationContext(
            nominalUnits: 2_000_000_000
        )
        let error = OpalHedgeTypedErrorCaptureTool.captureConstraintError {
            _ = try OpalHedge.Core.ContractFundingAmounts(from: context)
        }

        #expect(error == .contractSatoshisExceedMaximum(11_299_435_028_248))
    }

    @Test("Derives upstream hedge10week contract metadata")
    func deriveUpstreamHedgeTenWeekContractMetadata() throws {
        let plan = try OpalHedge.Core.ContractPlanner.createPlan(
            from: OpalHedgeFixtureData.contractCreationContext
        )

        #expect(plan.metadata.takerSide == .short)
        #expect(plan.metadata.makerSide == .long)
        #expect(plan.metadata.shortPayoutAddress.rawValue == OpalHedgeFixtureData.shortPayoutAddress)
        #expect(plan.metadata.longPayoutAddress.rawValue == OpalHedgeFixtureData.longPayoutAddress)
        #expect(plan.metadata.startingOracleMessageHex == OpalHedgeFixtureData.startingOracleMessageHex)
        #expect(plan.metadata.startingOracleSignatureHex == OpalHedgeFixtureData.startingOracleSignatureHex)
        #expect(plan.metadata.startPrice == 23_600)
        #expect(plan.metadata.durationInSeconds == 6_048_000)
        #expect(plan.metadata.nominalUnits == 1_000)
        #expect(plan.metadata.lowLiquidationPriceMultiplier == 0.75)
        #expect(plan.metadata.highLiquidationPriceMultiplier == 10)
        #expect(plan.metadata.isSimpleHedge == 1)
        #expect(plan.metadata.shortInputInSatoshis == 4_237_288)
        #expect(plan.metadata.longInputInSatoshis == 1_412_429)
        #expect(plan.metadata.minerCostInSatoshis == 632)
        #expect(abs(plan.metadata.shortInputInOracleUnits - 999.999968) < 0.000001)
        #expect(abs(plan.metadata.longInputInOracleUnits - 333.3332444) < 0.000001)
    }

    @Test("Rejects matching contract sides")
    func rejectMatchingContractSides() {
        let context = OpalHedgeContractFixtureBuilder.makeCreationContext(
            takerSide: .short,
            makerSide: .short
        )

        #expect(throws: OpalHedge.Core.ContractConstraintError.makerSideMustOpposeTaker(
            taker: .short,
            maker: .short
        )) {
            try OpalHedge.Core.ContractPlanner.createPlan(from: context)
        }
    }
}
