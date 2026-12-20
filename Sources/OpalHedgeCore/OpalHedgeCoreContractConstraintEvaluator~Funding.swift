// OpalHedgeCoreContractConstraintEvaluator~Funding.swift

import OpalDiagnostics

extension OpalHedgeCoreContractConstraintEvaluator {
    public static func validatePlanDerivationContext(
        _ context: OpalHedgeCoreContractPlanDerivationContext
    ) throws {
        do {
            try performValidatePlanDerivationContext(context)
            OpalDiagnostics.logger(category: OpalDiagnostics.Category.contract).record(
                event: OpalDiagnostics.Event.contractConstraintsValidated,
                level: .debug,
                fields: [
                    OpalDiagnostics.Field.operationField("validate_plan_derivation_context"),
                    OpalDiagnostics.Field.moduleField("core")
                ]
            )
        } catch {
            OpalDiagnostics.logger(category: OpalDiagnostics.Category.contract).record(
                event: OpalDiagnostics.Event.contractConstraintValidationFailed,
                level: .error,
                fields: [
                    OpalDiagnostics.Field.operationField("validate_plan_derivation_context"),
                    OpalDiagnostics.Field.moduleField("core")
                ] + OpalDiagnostics.Field.makeConstraintFields(for: error)
                    + OpalDiagnostics.Field.makeErrorFields(for: error)
            )
            throw error
        }
    }

    private static func performValidatePlanDerivationContext(
        _ context: OpalHedgeCoreContractPlanDerivationContext
    ) throws {
        let expectedFundingAmounts = try OpalHedgeCoreContractFundingAmounts(
            from: context.creationContext
        )

        try validateFundingAmounts(context.fundingAmounts)
        let amounts = context.fundingAmounts
        let fields: [(String, KeyPath<OpalHedgeCoreContractFundingAmounts, Int64>)] = [
            ("lowLiquidationPrice", \.lowLiquidationPrice),
            ("highLiquidationPrice", \.highLiquidationPrice),
            ("nominalUnitsXSatsPerBitcoinCash", \.nominalUnitsXSatsPerBitcoinCash),
            ("satsForNominalUnitsAtHighLiquidation", \.satsForNominalUnitsAtHighLiquidation),
            ("satsForNominalUnitsAtLowLiquidation", \.satsForNominalUnitsAtLowLiquidation),
            ("satsForNominalUnitsAtStart", \.satsForNominalUnitsAtStart),
            ("shortInputInSatoshis", \.shortInputInSatoshis),
            ("longInputInSatoshis", \.longInputInSatoshis),
            ("payoutSats", \.payoutSats)
        ]
        for (name, field) in fields {
            let actual = amounts[keyPath: field]
            let expected = expectedFundingAmounts[keyPath: field]
            guard actual == expected else {
                throw OpalHedgeCoreContractConstraintError.inconsistentContractFundingAmount(
                    name: name,
                    expected: expected,
                    actual: actual
                )
            }
        }
    }

    public static func validateFundingAmounts(
        _ amounts: OpalHedgeCoreContractFundingAmounts
    ) throws {
        do {
            try performValidateFundingAmounts(amounts)
            OpalDiagnostics.logger(category: OpalDiagnostics.Category.contract).record(
                event: OpalDiagnostics.Event.contractConstraintsValidated,
                level: .debug,
                fields: [
                    OpalDiagnostics.Field.operationField("validate_funding_amounts"),
                    OpalDiagnostics.Field.moduleField("core"),
                    OpalDiagnostics.Field.satoshiCountField(amounts.payoutSats)
                ]
            )
        } catch {
            OpalDiagnostics.logger(category: OpalDiagnostics.Category.contract).record(
                event: OpalDiagnostics.Event.contractConstraintValidationFailed,
                level: .error,
                fields: [
                    OpalDiagnostics.Field.operationField("validate_funding_amounts"),
                    OpalDiagnostics.Field.moduleField("core")
                ] + OpalDiagnostics.Field.makeConstraintFields(for: error)
                    + OpalDiagnostics.Field.makeErrorFields(for: error)
            )
            throw error
        }
    }

    private static func performValidateFundingAmounts(
        _ amounts: OpalHedgeCoreContractFundingAmounts
    ) throws {
        try validatePriceOracleUnits(amounts.lowLiquidationPrice, name: "lowLiquidationPrice")
        try validatePriceOracleUnits(amounts.highLiquidationPrice, name: "highLiquidationPrice")
        try validatePositiveInteger(
            amounts.nominalUnitsXSatsPerBitcoinCash,
            name: "nominalUnitsXSatsPerBitcoinCash"
        )
        try validateNonnegativeInteger(
            amounts.satsForNominalUnitsAtHighLiquidation,
            name: "satsForNominalUnitsAtHighLiquidation"
        )
        try validatePositiveInteger(
            amounts.satsForNominalUnitsAtLowLiquidation,
            name: "satsForNominalUnitsAtLowLiquidation"
        )
        guard amounts.satsForNominalUnitsAtLowLiquidation <=
              OpalHedgeCoreContractConstraintPolicy.maxContractSatoshis else {
            throw OpalHedgeCoreContractConstraintError
                .contractSatoshisExceedMaximum(
                    amounts.satsForNominalUnitsAtLowLiquidation
                )
        }
        try validatePositiveInteger(
            amounts.satsForNominalUnitsAtStart,
            name: "satsForNominalUnitsAtStart"
        )
        try validateDerivedFunding(
            shortInputInSatoshis: amounts.shortInputInSatoshis,
            longInputInSatoshis: amounts.longInputInSatoshis,
            payoutSats: amounts.payoutSats
        )
    }
}
