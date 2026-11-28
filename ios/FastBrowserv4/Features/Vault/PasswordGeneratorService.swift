import Foundation
import Security

nonisolated struct PasswordGeneratorService {
    /// Bound allocations even for callers outside the length-limited UI.
    static let supportedLengths = 1...4096
    static func generate(
        length: Int = 20,
        includeUppercase: Bool = true,
        includeLowercase: Bool = true,
        includeNumbers: Bool = true,
        includeSymbols: Bool = true
    ) -> String {
        guard supportedLengths.contains(length) else { return "" }
        var chars = ""
        if includeUppercase { chars += "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
        if includeLowercase { chars += "abcdefghijklmnopqrstuvwxyz" }
        if includeNumbers { chars += "0123456789" }
        if includeSymbols { chars += "!@#$%^&*()-_=+[]{}|;:,.<>?" }

        guard !chars.isEmpty else { return "" }

        let alphabet = Array(chars.utf8)
        let acceptanceLimit = 256 - (256 % alphabet.count)
        var output: [UInt8] = []
        output.reserveCapacity(length)
        var randomBytes = [UInt8](repeating: 0, count: 128)

        // Reject the incomplete remainder of the byte range. Every alphabet
        // index then has exactly the same number of possible source bytes.
        // A generous finite budget also bounds an abnormal entropy source.
        for _ in 0..<max(8, length / 8 + 1) {
            var generated = false
            for _ in 0..<3 where !generated {
                generated = randomBytes.withUnsafeMutableBytes { buffer in
                    guard let baseAddress = buffer.baseAddress else { return false }
                    return SecRandomCopyBytes(kSecRandomDefault, buffer.count, baseAddress) == errSecSuccess
                }
            }
            guard generated else { return "" }
            for byte in randomBytes where Int(byte) < acceptanceLimit {
                output.append(alphabet[Int(byte) % alphabet.count])
                if output.count == length {
                    return String(decoding: output, as: UTF8.self)
                }
            }
        }
        return ""
    }

    static func calculateStrength(_ password: String) -> PasswordStrength {
        let length = password.count
        if length == 0 { return .empty }
        if length < 8 { return .weak }

        var score = 0
        if length >= 12 { score += 1 }
        if length >= 16 { score += 1 }
        if password.range(of: "[A-Z]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[a-z]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[0-9]", options: .regularExpression) != nil { score += 1 }
        if password.range(of: "[^A-Za-z0-9]", options: .regularExpression) != nil { score += 1 }

        if score <= 2 { return .weak }
        if score <= 4 { return .medium }
        return .strong
    }
}

nonisolated enum PasswordStrength: String {
    case empty = ""
    case weak = "Weak"
    case medium = "Medium"
    case strong = "Strong"

    var color: String {
        switch self {
        case .empty: return "secondary"
        case .weak: return "red"
        case .medium: return "orange"
        case .strong: return "green"
        }
    }
}
