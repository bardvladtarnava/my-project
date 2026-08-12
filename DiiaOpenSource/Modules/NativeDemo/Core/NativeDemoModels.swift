import Foundation

enum NativeDemoDocumentField: String, Codable, CaseIterable {
    case title
    case owner
    case birthDate
    case number
    case category
    case status
}

enum NativeDemoPhotoSlot: String, Codable, CaseIterable {
    case portrait
}

enum NativeDemoEditableTextField: CaseIterable, Equatable {
    case title
    case owner
    case birthLabel
    case birthValue
    case numberLabel
    case numberValue
    case categoryLabel
    case categoryValue
}

struct NativeDemoDocument: Codable, Equatable, Identifiable {
    let id: String
    let documentId: String
    let documentType: String
    let title: String
    let owner: String
    let birthDate: String
    let number: String
    let numberLabel: String
    let visualTemplateKey: String
    let photoAssetName: String?
    let editablePhotoKey: String?
    let category: String?
    let status: String?
    let stackCount: Int

    func value(for field: NativeDemoDocumentField) -> String? {
        switch field {
        case .title: return title
        case .owner: return owner
        case .birthDate: return birthDate
        case .number: return number
        case .category: return category
        case .status: return status
        }
    }

    func photoKey(for slot: NativeDemoPhotoSlot) -> String? {
        slot == .portrait ? editablePhotoKey : nil
    }
}

struct NativeDemoFeed: Codable, Equatable {
    let greeting: String
    let notifications: [NativeDemoFeedItem]
    let invincibilityCard: NativeDemoFeedItem
    let quickActions: [NativeDemoFeedItem]
    let droneLineBanner: NativeDemoFeedItem
    let news: [NativeDemoFeedItem]
    let popularServices: [NativeDemoFeedItem]
}

struct NativeDemoFeedItem: Codable, Equatable, Identifiable {
    let id: String
    let label: String
    let title: String?
    let imageName: String?
    let action: String?
}

struct NativeDemoServiceCategory: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let sortOrder: Int
    let services: [NativeDemoService]
}

struct NativeDemoService: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let action: String?
}

struct NativeDemoMenuItem: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let route: String
}

struct NativeDemoMenuSection: Codable, Equatable, Identifiable {
    let id: String
    let items: [NativeDemoMenuItem]
}

struct NativeDemoMenuPolicy: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let resource: String
}

struct NativeDemoMenuFooter: Codable, Equatable {
    let logout: NativeDemoMenuItem
    let policy: NativeDemoMenuPolicy
}

enum NativeDemoSettingsRowKind: Equatable {
    case documentOrder
    case pin
    case notifications
    case biometric
}

struct NativeDemoSettingsRow: Equatable {
    let kind: NativeDemoSettingsRowKind
    let title: String
}

struct NativeDemoOffset: Codable, Equatable {
    let x: Double
    let y: Double
}

struct NativeDemoStateSnapshot: Codable, Equatable {
    let isSecretModeEnabled: Bool
    let documentOrder: [String]
    let texts: [String: String]
    let photos: [String: String]
    let offsets: [String: NativeDemoOffset]

    var secretModeEnabled: Bool { isSecretModeEnabled }
}
