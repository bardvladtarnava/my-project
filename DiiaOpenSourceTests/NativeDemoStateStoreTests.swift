import Foundation
import XCTest
@testable import DiiaOpenSource

final class NativeDemoStateStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "NativeDemoStateStoreTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testSharedOwnerAndBirthFieldsUseAndroidCanonicalKeys() {
        let repository = NativeDemoRepository()
        let store = NativeDemoStateStore(defaults: defaults)
        let foreign = try! XCTUnwrap(repository.documents.first(where: { $0.id == "foreign-passport" }))
        let driver = try! XCTUnwrap(repository.documents.first(where: { $0.id == "driver-license" }))

        XCTAssertEqual(store.textKey(document: foreign, field: .owner),
                       "text/shared/document/holder_full_name")
        XCTAssertEqual(store.textKey(document: driver, field: .birthDate),
                       "text/shared/document/holder_birth_date")
        XCTAssertEqual(Set(repository.documents.map { store.textKey(document: $0, field: .owner) }),
                       Set(["text/shared/document/holder_full_name"]))
        XCTAssertEqual(Set(repository.documents.map { store.textKey(document: $0, field: .birthDate) }),
                       Set(["text/shared/document/holder_birth_date"]))
    }

    func testOtherTextFieldsUseTheirOriginalTextAsTheAndroidStorageKey() {
        let foreign = try! XCTUnwrap(NativeDemoRepository().documents.first(where: { $0.id == "foreign-passport" }))
        let store = NativeDemoStateStore(defaults: defaults)

        XCTAssertEqual(store.textKey(document: foreign, field: .number), "text/FH123456")
    }

    func testPhotoOverridesUseOnlyReachableAndroidPhotoKeys() {
        let documents = NativeDemoRepository().documents
        let store = NativeDemoStateStore(defaults: defaults)
        let idCard = try! XCTUnwrap(documents.first(where: { $0.id == "id-card" }))
        let passport = try! XCTUnwrap(documents.first(where: { $0.id == "foreign-passport" }))
        let eDocument = try! XCTUnwrap(documents.first(where: { $0.id == "e-document" }))
        let taxpayer = try! XCTUnwrap(documents.first(where: { $0.id == "taxpayer" }))
        let driver = try! XCTUnwrap(documents.first(where: { $0.id == "driver-license" }))

        store.setPhoto("id-photo", document: idCard, slot: .portrait)
        store.setPhoto("passport-photo", document: passport, slot: .portrait)
        store.setPhoto("e-document-photo", document: eDocument, slot: .portrait)
        store.setPhoto("taxpayer-photo", document: taxpayer, slot: .portrait)
        store.setPhoto("driver-photo", document: driver, slot: .portrait)

        XCTAssertEqual(store.photoKey(document: idCard, slot: .portrait),
                       "flip/internal-passport/tmpl/PassportCitizen/photo")
        XCTAssertEqual(store.photoKey(document: passport, slot: .portrait),
                       "flip/foreign-passport/tmpl/ForeignPassport/photo")
        XCTAssertEqual(store.photoKey(document: eDocument, slot: .portrait),
                       "flip/e-document/tmpl/EDocument/photo")
        XCTAssertNil(store.photoKey(document: taxpayer, slot: .portrait))
        XCTAssertNil(store.photoKey(document: driver, slot: .portrait))
        XCTAssertEqual(store.snapshot.photos, [
            "flip/internal-passport/tmpl/PassportCitizen/photo": "id-photo",
            "flip/foreign-passport/tmpl/ForeignPassport/photo": "passport-photo",
            "flip/e-document/tmpl/EDocument/photo": "e-document-photo"
        ])
    }

    func testOffsetsRemainAvailableAfterSecretModeIsDisabled() {
        let store = NativeDemoStateStore(defaults: defaults)
        let offset = NativeDemoOffset(x: 18, y: -6)

        store.setSecretMode(true)
        store.setOffset(offset, for: "id-card/heading")
        store.setSecretMode(false)

        XCTAssertFalse(store.snapshot.isSecretModeEnabled)
        XCTAssertEqual(store.snapshot.offsets["id-card/heading"], offset)
    }

    func testTextOverridesPersistIndependentlyFromSecretMode() {
        let foreign = try! XCTUnwrap(NativeDemoRepository().documents.first(where: { $0.id == "foreign-passport" }))
        let store = NativeDemoStateStore(defaults: defaults)

        store.setText("Edited number", document: foreign, field: .number)
        store.setSecretMode(true)

        let reloaded = NativeDemoStateStore(defaults: defaults).snapshot
        XCTAssertEqual(reloaded.texts["text/FH123456"], "Edited number")
        XCTAssertTrue(reloaded.isSecretModeEnabled)
    }

    func testEachInvalidPayloadIsRepairedWithoutChangingTheOthers() throws {
        for corruptedKey in [
            "nativeDemo.enabled", "nativeDemo.order", "nativeDemo.texts", "nativeDemo.photos", "nativeDemo.offsets"
        ] {
            defaults.removePersistentDomain(forName: suiteName)
            let expected = try seedValidPayloads()
            let originalPayloads = storedPayloads()
            defaults.set(Data("not-json".utf8), forKey: corruptedKey)

            let snapshot = NativeDemoStateStore(defaults: defaults).snapshot

            XCTAssertEqual(snapshot.isSecretModeEnabled,
                           corruptedKey == "nativeDemo.enabled" ? false : expected.enabled,
                           "Unexpected enabled state after repairing \(corruptedKey)")
            XCTAssertEqual(snapshot.documentOrder,
                           corruptedKey == "nativeDemo.order" ? NativeDemoRepository.defaultDocumentOrder : expected.order,
                           "Unexpected document order after repairing \(corruptedKey)")
            XCTAssertEqual(snapshot.texts,
                           corruptedKey == "nativeDemo.texts" ? [:] : expected.texts,
                           "Unexpected text overrides after repairing \(corruptedKey)")
            XCTAssertEqual(snapshot.photos,
                           corruptedKey == "nativeDemo.photos" ? [:] : expected.photos,
                           "Unexpected photo overrides after repairing \(corruptedKey)")
            XCTAssertEqual(snapshot.offsets,
                           corruptedKey == "nativeDemo.offsets" ? [:] : expected.offsets,
                           "Unexpected offsets after repairing \(corruptedKey)")

            try assertStoredPayloadIsRepaired(for: corruptedKey)
            assertValidPayloadsWereNotRewritten(originalPayloads, except: corruptedKey)
        }
    }

    private func seedValidPayloads() throws -> (enabled: Bool, order: [String], texts: [String: String], photos: [String: String], offsets: [String: NativeDemoOffset]) {
        let expected = (
            enabled: true,
            order: ["driver-license", "id-card"],
            texts: ["text/FH123456": "replacement"],
            photos: ["flip/internal-passport/tmpl/PassportCitizen/photo": "photo"],
            offsets: ["id-card/heading": NativeDemoOffset(x: 2, y: -4)]
        )
        defaults.set(expected.enabled, forKey: "nativeDemo.enabled")
        defaults.set(try JSONEncoder().encode(expected.order), forKey: "nativeDemo.order")
        defaults.set(try JSONEncoder().encode(expected.texts), forKey: "nativeDemo.texts")
        defaults.set(try JSONEncoder().encode(expected.photos), forKey: "nativeDemo.photos")
        defaults.set(try JSONEncoder().encode(expected.offsets), forKey: "nativeDemo.offsets")
        return expected
    }

    private func assertStoredPayloadIsRepaired(for key: String) throws {
        switch key {
        case "nativeDemo.enabled":
            XCTAssertEqual(defaults.object(forKey: key) as? Bool, false)
        case "nativeDemo.order":
            XCTAssertEqual(try decode([String].self, forKey: key), NativeDemoRepository.defaultDocumentOrder)
        case "nativeDemo.texts":
            XCTAssertEqual(try decode([String: String].self, forKey: key), [:])
        case "nativeDemo.photos":
            XCTAssertEqual(try decode([String: String].self, forKey: key), [:])
        case "nativeDemo.offsets":
            XCTAssertEqual(try decode([String: NativeDemoOffset].self, forKey: key), [:])
        default:
            XCTFail("Unexpected payload key \(key)")
        }
    }

    private func storedPayloads() -> StoredPayloads {
        StoredPayloads(
            enabled: defaults.object(forKey: "nativeDemo.enabled") as? Bool,
            order: defaults.data(forKey: "nativeDemo.order"),
            texts: defaults.data(forKey: "nativeDemo.texts"),
            photos: defaults.data(forKey: "nativeDemo.photos"),
            offsets: defaults.data(forKey: "nativeDemo.offsets")
        )
    }

    private func assertValidPayloadsWereNotRewritten(_ original: StoredPayloads, except corruptedKey: String) {
        if corruptedKey != "nativeDemo.enabled" {
            XCTAssertEqual(defaults.object(forKey: "nativeDemo.enabled") as? Bool, original.enabled)
        }
        if corruptedKey != "nativeDemo.order" {
            XCTAssertEqual(defaults.data(forKey: "nativeDemo.order"), original.order)
        }
        if corruptedKey != "nativeDemo.texts" {
            XCTAssertEqual(defaults.data(forKey: "nativeDemo.texts"), original.texts)
        }
        if corruptedKey != "nativeDemo.photos" {
            XCTAssertEqual(defaults.data(forKey: "nativeDemo.photos"), original.photos)
        }
        if corruptedKey != "nativeDemo.offsets" {
            XCTAssertEqual(defaults.data(forKey: "nativeDemo.offsets"), original.offsets)
        }
    }

    private func decode<Value: Decodable>(_ type: Value.Type, forKey key: String) throws -> Value {
        let data = try XCTUnwrap(defaults.data(forKey: key))
        return try JSONDecoder().decode(Value.self, from: data)
    }

    private struct StoredPayloads {
        let enabled: Bool?
        let order: Data?
        let texts: Data?
        let photos: Data?
        let offsets: Data?
    }
}
