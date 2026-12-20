// OpalHedgeContractDataDocumentMutationTool.swift

import Foundation
import Testing

enum OpalHedgeContractDataDocumentMutationTool {
    static func makeJsonText(
        replacingFieldAt fieldPath: OpalHedgeContractDataDocumentFieldPathData,
        with fieldValue: Any?,
        in jsonText: String
    ) throws -> String {
        var dictionary = try #require(JSONSerialization.jsonObject(
            with: Data(jsonText.utf8)
        ) as? [String: Any])
        let fieldName = fieldPath.fieldName

        switch fieldPath {
        case .topLevel:
            dictionary[fieldName] = fieldValue
        case .parameter, .metadata:
            let key = if case .parameter = fieldPath { "parameters" } else { "metadata" }
            var object = try #require(dictionary[key] as? [String: Any])
            object[fieldName] = fieldValue
            dictionary[key] = object
        case .firstFunding, .firstFee, .firstFundingSettlement:
            let key = if case .firstFee = fieldPath { "fees" } else { "fundings" }
            var entries = try #require(dictionary[key] as? [[String: Any]])
            var entry = try #require(entries.first)
            if case .firstFundingSettlement = fieldPath {
                var settlement = try #require(entry["settlement"] as? [String: Any])
                settlement[fieldName] = fieldValue
                entry["settlement"] = settlement
            } else {
                entry[fieldName] = fieldValue
            }
            entries[0] = entry
            dictionary[key] = entries
        }

        let data = try JSONSerialization.data(withJSONObject: dictionary, options: [.sortedKeys])
        return String(decoding: data, as: UTF8.self)
    }

    static func makeJsonText(
        replacingFieldAt fieldPath: OpalHedgeContractDataDocumentFieldPathData,
        withRawJSONValue rawJSONValue: String,
        in jsonText: String
    ) throws -> String {
        let marker = "__OPAL_HEDGE_RAW_JSON_VALUE__"
        let markerJsonText = try Self.makeJsonText(
            replacingFieldAt: fieldPath,
            with: marker,
            in: jsonText
        )

        return markerJsonText.replacingOccurrences(
            of: "\"\(marker)\"",
            with: rawJSONValue
        )
    }
}
