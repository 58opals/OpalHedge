// OpalHedgeCoreContractFundingAmounts.swift

public struct OpalHedgeCoreContractFundingAmounts: Sendable, Equatable {
    public let lowLiquidationPrice: Int64
    public let highLiquidationPrice: Int64
    public let nominalUnitsXSatsPerBitcoinCash: Int64
    public let satsForNominalUnitsAtHighLiquidation: Int64
    public let satsForNominalUnitsAtLowLiquidation: Int64
    public let satsForNominalUnitsAtStart: Int64
    public let shortInputInSatoshis: Int64
    public let longInputInSatoshis: Int64
    public let payoutSats: Int64

    public init(from context: OpalHedgeCoreContractCreationContext) throws {
        try OpalHedgeCoreContractConstraintEvaluator.validateCreationContext(context)

        let startingOracleProof = context.startingOracleProof
        self.lowLiquidationPrice = try OpalHedgeCoreContractConstraintEvaluator.roundedPrice(
            startPrice: startingOracleProof.priceValue,
            multiplier: context.lowLiquidationPriceMultiplier,
            name: "lowLiquidationPrice"
        )
        self.highLiquidationPrice = try OpalHedgeCoreContractConstraintEvaluator.roundedPrice(
            startPrice: startingOracleProof.priceValue,
            multiplier: context.highLiquidationPriceMultiplier,
            name: "highLiquidationPrice"
        )
        self.nominalUnitsXSatsPerBitcoinCash = try OpalHedgeCoreContractConstraintEvaluator
            .nominalUnitsXSatsPerBitcoinCash(
                for: context.nominalUnits
            )
        self.satsForNominalUnitsAtHighLiquidation = context.isSimpleHedge == 0
            ? nominalUnitsXSatsPerBitcoinCash / highLiquidationPrice
            : 0
        self.satsForNominalUnitsAtLowLiquidation = nominalUnitsXSatsPerBitcoinCash
            / lowLiquidationPrice
        self.payoutSats = satsForNominalUnitsAtLowLiquidation
            - satsForNominalUnitsAtHighLiquidation
        self.satsForNominalUnitsAtStart = nominalUnitsXSatsPerBitcoinCash
            / startingOracleProof.priceValue
        self.shortInputInSatoshis = satsForNominalUnitsAtStart
            - satsForNominalUnitsAtHighLiquidation
        self.longInputInSatoshis = payoutSats - shortInputInSatoshis

        try OpalHedgeCoreContractConstraintEvaluator.validateFundingAmounts(self)
    }
}
