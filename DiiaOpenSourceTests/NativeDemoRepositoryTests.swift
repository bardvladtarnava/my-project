import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoRepositoryTests: XCTestCase {
    func testRepositoryUsesTheFiveAndroidDocumentsInTheirDeclaredOrder() {
        let repository = NativeDemoRepository()

        XCTAssertEqual(repository.documents.map(\.id), [
            "id-card", "foreign-passport", "taxpayer", "e-document", "driver-license"
        ])
    }

    func testRepositoryCopiesTheAndroidDocumentFixtureValues() {
        let documents = NativeDemoRepository().documents

        XCTAssertEqual(documents.first(where: { $0.id == "id-card" })?.birthDate, "23.06.2009")
        XCTAssertEqual(documents.first(where: { $0.id == "taxpayer" })?.number, "4015002570")
        XCTAssertEqual(documents.first(where: { $0.id == "taxpayer" })?.birthDate, "04.12.2009")
        XCTAssertEqual(documents.first(where: { $0.id == "foreign-passport" })?.number, "FH123456")
        XCTAssertEqual(documents.first(where: { $0.id == "driver-license" })?.category, "B")
    }

    func testRepositoryExposesOnlyAndroidEditablePhotoDocuments() {
        let documents = NativeDemoRepository().documents

        XCTAssertEqual(documents.first(where: { $0.id == "id-card" })?.editablePhotoKey,
                       "flip/internal-passport/tmpl/PassportCitizen/photo")
        XCTAssertEqual(documents.first(where: { $0.id == "foreign-passport" })?.editablePhotoKey,
                       "flip/foreign-passport/tmpl/ForeignPassport/photo")
        XCTAssertEqual(documents.first(where: { $0.id == "e-document" })?.editablePhotoKey,
                       "flip/e-document/tmpl/EDocument/photo")
        XCTAssertNil(documents.first(where: { $0.id == "taxpayer" })?.photoAssetName)
        XCTAssertNil(documents.first(where: { $0.id == "taxpayer" })?.editablePhotoKey)
        XCTAssertNil(documents.first(where: { $0.id == "driver-license" })?.photoAssetName)
        XCTAssertNil(documents.first(where: { $0.id == "driver-license" })?.editablePhotoKey)
    }

    func testRepositoryDefaultPhotosResolveFromTheNativeDocumentBundle() throws {
        let documents = NativeDemoRepository().documents
        let expectedAssets = [
            "id-card": "demo_face_id_card.jpg",
            "foreign-passport": "demo_face_foreign_passport.jpg",
            "e-document": "demo_face_edocument.jpg"
        ]

        for (documentID, expectedAsset) in expectedAssets {
            let document = try XCTUnwrap(documents.first { $0.id == documentID })
            XCTAssertEqual(document.photoAssetName, expectedAsset)
            let url = try XCTUnwrap(NativeDemoDocumentAssetLoader.url(named: expectedAsset))
            XCTAssertEqual(url.lastPathComponent, expectedAsset)
            let image = try XCTUnwrap(NativeDemoDocumentAssetLoader.image(named: expectedAsset))
            XCTAssertGreaterThan(image.size.width, 0)
            XCTAssertGreaterThan(image.size.height, 0)
        }
    }

    func testRepositoryIncludesAndroidMenuFooterActions() {
        let footer = NativeDemoRepository().menuFooter

        XCTAssertEqual(footer.logout.title, "Вийти")
        XCTAssertEqual(footer.policy.title, "Повідомлення про обробку персональних даних")
        XCTAssertEqual(footer.policy.resource, "https://diia.gov.ua/app_policy")
    }

    func testRepositoryUsesAuthoritativeAndroidSettingsDescriptorsAndVersion() {
        let repository = NativeDemoRepository()

        XCTAssertEqual(repository.settingsRows.map(\.kind), [
            .documentOrder, .pin, .notifications, .biometric
        ])
        XCTAssertEqual(repository.settingsRows.map(\.title), [
            "Змінити порядок документів",
            "Змінити код для входу",
            "Налаштувати сповіщення",
            "Біометрична авторизація"
        ])
        XCTAssertEqual(repository.demoVersion, "4.25.4.3")
    }

    func testRepositoryContainsEveryAndroidPublicServiceCategory() {
        let repository = NativeDemoRepository()

        XCTAssertEqual(repository.serviceCategories.count, 27)
        XCTAssertEqual(repository.serviceCategories.first?.id, "armyHelp")
        XCTAssertEqual(repository.serviceCategories.last?.id, "carInsuranceCompensation")
        XCTAssertTrue(repository.serviceCategories.allSatisfy { $0.services.count == 1 })
        XCTAssertTrue(repository.serviceCategories.allSatisfy { $0.services.first?.action == nil })
    }
}
