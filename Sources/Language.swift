import Foundation

/// Uygulamanın dili: Mac'in birinci dili Türkçeyse Türkçe, başka her dilde İngilizce.
enum Language {
    static let isTurkish = isTurkish(Locale.preferredLanguages)

    static func isTurkish(_ preferred: [String]) -> Bool {
        guard let first = preferred.first else { return false }
        return Locale(identifier: first).language.languageCode == .turkish
    }

    static func percent(_ value: Int) -> String { isTurkish ? "%\(value)" : "\(value)%" }
}

/// Ekranda görünen her metin iki dilde, kullanıldığı yerde yazılır.
func text(_ turkish: String, _ english: String) -> String { Language.isTurkish ? turkish : english }
