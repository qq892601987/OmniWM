// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

public enum FormattingLocale {
    private static let key = "AppleLocale"

    public static func pinInterfaceLanguage(defaults: UserDefaults = .standard) {
        let base = Locale(identifier: defaults.string(forKey: key) ?? Locale.preferredLanguages.first ?? "en")
        var arguments = defaults.volatileDomain(forName: UserDefaults.argumentDomain)
        arguments[key] = identifier(for: base, language: Bundle.main.preferredLocalizations.first ?? "en")
        defaults.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain)
    }

    static func identifier(for base: Locale, language: String) -> String {
        var components = Locale.Components(locale: base)
        components.languageComponents = Locale.Language.Components(identifier: language)
        components.region = base.region
        return Locale(components: components).identifier
    }
}
