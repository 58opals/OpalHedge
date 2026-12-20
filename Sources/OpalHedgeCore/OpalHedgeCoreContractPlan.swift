// OpalHedgeCoreContractPlan.swift

import OpalDiagnostics

public struct OpalHedgeCoreContractPlan: Sendable, Equatable {
    public let parameters: OpalHedgeCoreContractParameters
    public let metadata: OpalHedgeCoreContractMetadata

    public init(
        parameters: OpalHedgeCoreContractParameters,
        metadata: OpalHedgeCoreContractMetadata
    ) {
        self.parameters = parameters
        self.metadata = metadata
    }

    public init(from context: OpalHedgeCoreContractCreationContext) throws {
        let derivationContext: OpalHedgeCoreContractPlanDerivationContext
        do {
            derivationContext = try OpalHedgeCoreContractPlanDerivationContext(
                creationContext: context
            )
        } catch {
            Self.recordCreationFailure(error)
            throw error
        }

        try self.init(from: derivationContext)
    }

    public init(from context: OpalHedgeCoreContractPlanDerivationContext) throws {
        do {
            self.init(
                parameters: try OpalHedgeCoreContractParameters(from: context),
                metadata: try OpalHedgeCoreContractMetadata(from: context)
            )
            OpalDiagnostics.logger(category: OpalDiagnostics.Category.contract).record(
                event: OpalDiagnostics.Event.contractPlanCreated,
                level: .debug,
                fields: [
                    OpalDiagnostics.Field.operationField("create_contract_plan"),
                    OpalDiagnostics.Field.moduleField("core")
                ]
            )
        } catch {
            Self.recordCreationFailure(error)
            throw error
        }
    }

    private static func recordCreationFailure(_ error: any Error) {
        OpalDiagnostics.logger(category: OpalDiagnostics.Category.contract).record(
            event: OpalDiagnostics.Event.contractPlanCreationFailed,
            level: .error,
            fields: [
                OpalDiagnostics.Field.operationField("create_contract_plan"),
                OpalDiagnostics.Field.moduleField("core")
            ] + OpalDiagnostics.Field.makeErrorFields(for: error)
        )
    }
}
