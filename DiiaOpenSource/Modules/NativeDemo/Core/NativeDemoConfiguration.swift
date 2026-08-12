import Foundation

enum NativeDemoConfiguration {
    static var isEnabled: Bool { isEnabled(arguments: ProcessInfo.processInfo.arguments) }

    static func isEnabled(arguments: [String]) -> Bool {
        !arguments.contains("-UseLegacyIOSFlow")
    }
}
