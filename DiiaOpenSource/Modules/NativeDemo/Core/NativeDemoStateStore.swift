import Foundation

protocol NativeDemoStateStoreProtocol: AnyObject {
    var snapshot: NativeDemoStateSnapshot { get }

    func textKey(document: NativeDemoDocument, field: NativeDemoDocumentField) -> String
    func textKey(originalText: String) -> String
    func setSecretMode(_ enabled: Bool)
    func setText(_ value: String?, document: NativeDemoDocument, field: NativeDemoDocumentField)
    func setText(_ value: String?, for key: String)
    func photoKey(document: NativeDemoDocument, slot: NativeDemoPhotoSlot) -> String?
    func setPhoto(_ value: String?, document: NativeDemoDocument, slot: NativeDemoPhotoSlot)
    func setPhoto(_ value: String?, for key: String)
    func setOffset(_ offset: NativeDemoOffset?, for key: String)
    func setDocumentOrder(_ order: [String])
}

final class NativeDemoStateStore: NativeDemoStateStoreProtocol {
    private enum Key {
        static let enabled = "nativeDemo.enabled"
        static let order = "nativeDemo.order"
        static let texts = "nativeDemo.texts"
        static let photos = "nativeDemo.photos"
        static let offsets = "nativeDemo.offsets"
    }

    private let defaults: UserDefaults
    private let queue = DispatchQueue(label: "ua.gov.diia.native-demo.state-store")
    private let encoder = JSONEncoder()

    private var isSecretModeEnabled: Bool
    private var documentOrder: [String]
    private var texts: [String: String]
    private var photos: [String: String]
    private var offsets: [String: NativeDemoOffset]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isSecretModeEnabled = Self.loadEnabled(from: defaults)
        documentOrder = Self.loadPayload(
            [String].self,
            from: defaults,
            key: Key.order,
            defaultValue: NativeDemoRepository.defaultDocumentOrder
        )
        texts = Self.loadPayload([String: String].self, from: defaults, key: Key.texts, defaultValue: [:])
        photos = Self.loadPayload([String: String].self, from: defaults, key: Key.photos, defaultValue: [:])
        offsets = Self.loadPayload([String: NativeDemoOffset].self, from: defaults, key: Key.offsets, defaultValue: [:])
    }

    var snapshot: NativeDemoStateSnapshot {
        queue.sync {
            NativeDemoStateSnapshot(
                isSecretModeEnabled: isSecretModeEnabled,
                documentOrder: documentOrder,
                texts: texts,
                photos: photos,
                offsets: offsets
            )
        }
    }

    func textKey(document: NativeDemoDocument, field: NativeDemoDocumentField) -> String {
        switch field {
        case .owner:
            return "text/shared/document/holder_full_name"
        case .birthDate:
            return "text/shared/document/holder_birth_date"
        default:
            return textKey(originalText: document.value(for: field) ?? field.rawValue)
        }
    }

    func textKey(originalText: String) -> String {
        "text/\(originalText)"
    }

    func photoKey(document: NativeDemoDocument, slot: NativeDemoPhotoSlot) -> String? {
        document.photoKey(for: slot)
    }

    func setSecretMode(_ enabled: Bool) {
        queue.sync {
            isSecretModeEnabled = enabled
            defaults.set(enabled, forKey: Key.enabled)
        }
    }

    func setText(_ value: String?, document: NativeDemoDocument, field: NativeDemoDocumentField) {
        setText(value, for: textKey(document: document, field: field))
    }

    func setText(_ value: String?, for key: String) {
        queue.sync {
            if let value = value {
                texts[key] = value
            } else {
                texts.removeValue(forKey: key)
            }
            persist(texts, forKey: Key.texts)
        }
    }

    func setPhoto(_ value: String?, document: NativeDemoDocument, slot: NativeDemoPhotoSlot) {
        guard let key = photoKey(document: document, slot: slot) else { return }
        setPhoto(value, for: key)
    }

    func setPhoto(_ value: String?, for key: String) {
        queue.sync {
            if let value = value {
                photos[key] = value
            } else {
                photos.removeValue(forKey: key)
            }
            persist(photos, forKey: Key.photos)
        }
    }

    func setOffset(_ offset: NativeDemoOffset?, for key: String) {
        queue.sync {
            if let offset = offset {
                offsets[key] = offset
            } else {
                offsets.removeValue(forKey: key)
            }
            persist(offsets, forKey: Key.offsets)
        }
    }

    func setDocumentOrder(_ order: [String]) {
        queue.sync {
            documentOrder = order
            persist(order, forKey: Key.order)
        }
    }

    private func persist<Value: Encodable>(_ value: Value, forKey key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private static func loadEnabled(from defaults: UserDefaults) -> Bool {
        guard let value = defaults.object(forKey: Key.enabled) else { return false }
        guard let enabled = value as? Bool else {
            defaults.set(false, forKey: Key.enabled)
            return false
        }
        return enabled
    }

    private static func loadPayload<Value: Codable>(
        _ type: Value.Type,
        from defaults: UserDefaults,
        key: String,
        defaultValue: Value
    ) -> Value {
        guard let storedValue = defaults.object(forKey: key) else { return defaultValue }
        guard let data = storedValue as? Data,
              let decodedValue = try? JSONDecoder().decode(Value.self, from: data) else {
            repair(defaultValue, in: defaults, key: key)
            return defaultValue
        }
        return decodedValue
    }

    private static func repair<Value: Encodable>(_ value: Value, in defaults: UserDefaults, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}
