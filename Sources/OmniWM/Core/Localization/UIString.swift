// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

struct UIString: ExpressibleByStringInterpolation, Equatable, Sendable {
    struct StringInterpolation: StringInterpolationProtocol {
        var key = ""
        var arguments: [String] = []

        init(literalCapacity: Int, interpolationCount: Int) {
            key.reserveCapacity(literalCapacity + interpolationCount * 3)
            arguments.reserveCapacity(interpolationCount)
        }

        mutating func appendLiteral(_ literal: String) {
            key += literal
        }

        mutating func appendInterpolation(_ value: some Any) {
            arguments.append(String(describing: value))
            key += "{\(arguments.count)}"
        }
    }

    @TaskLocal static var usesSource = false

    let key: String
    let arguments: [String]

    init(stringLiteral value: String) {
        key = value
        arguments = []
    }

    init(stringInterpolation: StringInterpolation) {
        key = stringInterpolation.key
        arguments = stringInterpolation.arguments
    }

    var source: String {
        Self.fill(key, with: arguments)
    }

    var localized: String {
        localized(context: nil)
    }

    func localized(context: String?) -> String {
        guard !Self.usesSource else { return source }
        let lookup = context.map { "\($0)|\(key)" } ?? key
        return Self.fill(Bundle.main.localizedString(forKey: lookup, value: key, table: nil), with: arguments)
    }

    static func source<Value>(_ build: () throws -> Value) rethrows -> Value {
        try $usesSource.withValue(true, operation: build)
    }

    static func fill(_ template: String, with arguments: [String]) -> String {
        guard !arguments.isEmpty else { return template }
        var result = ""
        var rest = template[...]
        while let brace = rest.firstIndex(of: "{") {
            result += rest[..<brace]
            rest = rest[brace...]
            let digit = rest.index(after: brace)
            let close = digit < rest.endIndex ? rest.index(after: digit) : rest.endIndex
            if close < rest.endIndex, rest[close] == "}",
               let number = rest[digit].wholeNumberValue, arguments.indices.contains(number - 1)
            {
                result += arguments[number - 1]
                rest = rest[rest.index(after: close)...]
            } else {
                result += "{"
                rest = rest[digit...]
            }
        }
        return result + rest
    }
}

extension String {
    init(ui text: UIString, context: String? = nil) {
        self = text.localized(context: context)
    }
}
