import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoSecretModeTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var store: NativeDemoStateStore!
    private var repository: NativeDemoRepository!

    override func setUp() {
        super.setUp()
        suiteName = "NativeDemoSecretModeTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        store = NativeDemoStateStore(defaults: defaults)
        repository = NativeDemoRepository()
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        store = nil
        repository = nil
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testReferenceFaceRecompositionRetainsEditableViewsAndSecretOffsetTransforms() throws {
        let titleOffsetKey = "flip/internal-passport/tmpl/PassportCitizen/title"
        store.setSecretMode(true)
        store.setOffset(.init(x: 6, y: -4), for: titleOffsetKey)
        let document = try XCTUnwrap(repository.documents.first { $0.id == "id-card" })
        let face = NativeDemoDocumentFaceView(document: document, stateStore: store)
        let layout = NativeDemoDocumentVisualLayout(canvasWidth: 390)
        face.frame = CGRect(origin: .zero, size: layout.cardSize)
        face.apply(layout: layout)
        face.layoutIfNeeded()

        let editableTexts = face.subviews.recursiveViews(of: NativeDemoEditableTextView.self)
        let editablePhoto = try XCTUnwrap(face.subviews.recursiveFirst(of: NativeDemoEditablePhotoView.self))
        let title = try XCTUnwrap(editableTexts.first { $0.accessibilityIdentifier == "text/\(document.title)" })

        XCTAssertEqual(editableTexts.count, 8)
        XCTAssertEqual(editablePhoto.frame, CGRect(x: 18, y: 96, width: 139, height: 185))
        XCTAssertEqual(title.transform.tx, 6, accuracy: 0.001)
        XCTAssertEqual(title.transform.ty, -4, accuracy: 0.001)
        XCTAssertEqual(title.layer.borderWidth, 1, accuracy: 0.001)
        XCTAssertTrue(editablePhoto.isEditTapGestureEnabled)
        XCTAssertTrue(editablePhoto.isResetLongPressGestureEnabled)
    }

    func testTextDialogUsesExactActionsAndSavesResetsOrCancelsOnlySelectedKey() throws {
        let document = try XCTUnwrap(repository.documents.first { $0.id == "foreign-passport" })
        let controller = NativeDemoSecretModeController(stateStore: store)
        let key = store.textKey(document: document, field: .number)
        let dialog = controller.textDialog(for: key, current: document.number)

        XCTAssertEqual(dialog.title, "\u{0420}\u{0435}\u{0434}\u{0430}\u{0433}\u{0443}\u{0432}\u{0430}\u{0442}\u{0438} \u{0442}\u{0435}\u{043A}\u{0441}\u{0442}")
        XCTAssertEqual(dialog.saveTitle, "\u{0417}\u{0431}\u{0435}\u{0440}\u{0435}\u{0433}\u{0442}\u{0438}")
        XCTAssertEqual(dialog.resetTitle, "\u{0421}\u{043A}\u{0438}\u{043D}\u{0443}\u{0442}\u{0438}")
        XCTAssertEqual(dialog.cancelTitle, "\u{0421}\u{043A}\u{0430}\u{0441}\u{0443}\u{0432}\u{0430}\u{0442}\u{0438}")
        XCTAssertFalse(dialog.hasLengthCap)

        let longText = "a very long value \(String(repeating: "x", count: 20_000))"
        controller.saveText(longText, for: key)
        controller.cancelTextEditing()
        XCTAssertEqual(store.snapshot.texts[key], longText)
        controller.resetText(for: key)
        XCTAssertNil(store.snapshot.texts[key])
        XCTAssertTrue(store.snapshot.texts.isEmpty)
    }

    func testSharedTextAndDuplicateOriginalLabelsRefreshEveryDocument() throws {
        let controller = NativeDemoSecretModeController(stateStore: store)
        let documents = repository.documents
        let cards = documents.map { NativeDemoDocumentFaceView(document: $0, stateStore: store, secretController: controller) }
        let sharedName = store.textKey(document: documents[0], field: .owner)
        let sharedBirth = store.textKey(document: documents[0], field: .birthDate)
        controller.saveText("Спільне імʼя", for: sharedName)
        controller.saveText("01.01.2001", for: sharedBirth)
        cards.forEach { $0.refreshSecretState() }

        XCTAssertTrue(cards.allSatisfy { $0.renderedText(for: .owner) == "Спільне імʼя" })
        XCTAssertTrue(cards.allSatisfy { $0.renderedText(for: .birthDate) == "01.01.2001" })

        let foreign = try XCTUnwrap(documents.first { $0.id == "foreign-passport" })
        let driver = try XCTUnwrap(documents.first { $0.id == "driver-license" })
        let duplicateLabel = "\u{041D}\u{043E}\u{043C}\u{0435}\u{0440}:"
        XCTAssertEqual(store.textKey(originalText: duplicateLabel), store.textKey(originalText: duplicateLabel))
        controller.saveText("\u{2116}", for: store.textKey(originalText: duplicateLabel))
        XCTAssertEqual(store.snapshot.texts["text/\u{041D}\u{043E}\u{043C}\u{0435}\u{0440}:"], "\u{2116}")
    }

    func testOnlyThreePhotoSlotsCanBeChangedAndCancelOrResetIsSlotLocal() throws {
        let controller = NativeDemoSecretModeController(stateStore: store)
        let id = try XCTUnwrap(repository.documents.first { $0.id == "id-card" })
        let taxpayer = try XCTUnwrap(repository.documents.first { $0.id == "taxpayer" })
        let driver = try XCTUnwrap(repository.documents.first { $0.id == "driver-license" })
        let idKey = try XCTUnwrap(store.photoKey(document: id, slot: .portrait))

        XCTAssertTrue(controller.canEditPhoto(document: id, slot: .portrait))
        XCTAssertFalse(controller.canEditPhoto(document: taxpayer, slot: .portrait))
        XCTAssertFalse(controller.canEditPhoto(document: driver, slot: .portrait))
        controller.savePhoto("base64", for: idKey)
        controller.cancelPhotoPicking()
        XCTAssertEqual(store.snapshot.photos[idKey], "base64")
        controller.resetPhoto(for: idKey)
        XCTAssertNil(store.snapshot.photos[idKey])
    }

    func testPhotoSamplingUsesAndroidPowerOfTwoRuleAndNoLineBreakBase64() {
        XCTAssertEqual(NativeDemoSecretModeController.photoSampleFactor(width: 4096, height: 2048), 4)
        XCTAssertEqual(NativeDemoSecretModeController.photoSampleFactor(width: 2047, height: 100), 1)
        XCTAssertEqual(NativeDemoSecretModeController.photoSampleFactor(width: 2048, height: 800), 2)
        XCTAssertFalse(NativeDemoSecretModeController.base64JPEG(Data([0, 1, 2])).contains("\n"))
    }

    func testEncodedPhotoUsesPixelDimensionsWithAndroidSamplingRule() throws {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let source = UIGraphicsImageRenderer(size: CGSize(width: 4096, height: 1024), format: format).image { context in
            UIColor.red.setFill()
            context.cgContext.fill(CGRect(x: 0, y: 0, width: 4096, height: 1024))
        }

        let base64 = try XCTUnwrap(NativeDemoSecretModeController.encodedPhoto(from: source))
        let decoded = try XCTUnwrap(UIImage(data: try XCTUnwrap(Data(base64Encoded: base64))))
        XCTAssertEqual(Int(decoded.size.width * decoded.scale), 1024)
        XCTAssertEqual(Int(decoded.size.height * decoded.scale), 256)
    }

    func testOffsetRemainsAppliedWhenModeOffButBorderAndDragOnlyWorkWhenOn() {
        let key = "flip/internal-passport/tmpl/PassportCitizen/title"
        store.setOffset(NativeDemoOffset(x: 3, y: -7), for: key)
        let view = UIView()
        let behavior = NativeDemoEditableOffsetBehavior(view: view, key: key, stateStore: store)
        behavior.refresh()
        XCTAssertEqual(view.transform.tx, 3)
        XCTAssertEqual(view.transform.ty, -7)
        XCTAssertEqual(view.layer.borderWidth, 0)
        XCTAssertFalse(behavior.isPanGestureEnabled)
        XCTAssertFalse(behavior.drag(by: CGPoint(x: 4, y: 5)))

        store.setSecretMode(true)
        behavior.refresh()
        XCTAssertEqual(view.layer.borderWidth, 1)
        XCTAssertEqual(view.layer.cornerRadius, 6)
        XCTAssertTrue(behavior.isPanGestureEnabled)
        XCTAssertTrue(behavior.drag(by: CGPoint(x: 4, y: 5)))
        behavior.persistCurrentOffset()
        XCTAssertEqual(store.snapshot.offsets[key], NativeDemoOffset(x: 7, y: -2))
        store.setSecretMode(false)
        behavior.refresh()
        XCTAssertEqual(view.layer.borderWidth, 0)
        XCTAssertEqual(view.transform.tx, 7)
        XCTAssertFalse(behavior.isPanGestureEnabled)
    }

    func testAppearanceRefreshAppliesExternalModeChangeToRegisteredFaces() throws {
        let documentsController = NativeDemoDocumentsViewController(repository: repository, stateStore: store)
        let secretController = documentsController.secretModeController
        let document = try XCTUnwrap(repository.documents.first)
        let face = NativeDemoDocumentFaceView(document: document, stateStore: store, secretController: secretController)
        let text = try XCTUnwrap(face.subviews.recursiveFirst(of: NativeDemoEditableTextView.self))

        XCTAssertFalse(text.isEditGestureEnabled)
        store.setSecretMode(true) // Future Task 9 changes this shared store outside Documents.
        documentsController.refreshSecretModeAppearance()

        XCTAssertTrue(text.isEditGestureEnabled)
        XCTAssertEqual(text.layer.borderWidth, 1)
    }

    func testProductionCardFlipDecisionAndEditableRecognizersFollowMode() throws {
        let controller = NativeDemoSecretModeController(stateStore: store)
        let document = try XCTUnwrap(repository.documents.first { $0.id == "id-card" })
        let cell = NativeDemoDocumentCell(frame: CGRect(x: 0, y: 0, width: 320, height: 430))
        cell.configure(document: document, qrService: NativeDemoQRService(), stateStore: store, secretController: controller)
        let editable = try XCTUnwrap(cell.faceView.subviews.recursiveFirst(of: NativeDemoEditableTextView.self))
        let photo = try XCTUnwrap(cell.faceView.subviews.first { $0 is NativeDemoEditablePhotoView } as? NativeDemoEditablePhotoView)

        XCTAssertTrue(cell.cardFlipShouldReceiveTouch(in: editable))
        XCTAssertFalse(editable.isEditGestureEnabled)
        XCTAssertFalse(photo.isEditTapGestureEnabled)
        XCTAssertFalse(photo.isResetLongPressGestureEnabled)

        store.setSecretMode(true)
        cell.faceView.refreshSecretState()

        XCTAssertFalse(cell.cardFlipShouldReceiveTouch(in: editable))
        XCTAssertTrue(editable.isEditGestureEnabled)
        XCTAssertTrue(photo.isEditTapGestureEnabled)
        XCTAssertTrue(photo.isResetLongPressGestureEnabled)
    }

    func testUnreadablePickerResultShowsNativeErrorAndDoesNotChangePhotoState() throws {
        let controller = NativeDemoSecretModeController(stateStore: store)
        let document = try XCTUnwrap(repository.documents.first { $0.id == "id-card" })
        let key = try XCTUnwrap(store.photoKey(document: document, slot: .portrait))
        controller.savePhoto("existing", for: key)

        controller.handlePhotoPickerResult(image: nil, for: key)

        XCTAssertEqual(store.snapshot.photos[key], "existing")
        XCTAssertEqual(controller.lastPhotoError, NativeDemoSecretModeController.photoErrorModel)
        XCTAssertEqual(controller.lastPhotoError?.title, "\u{041D}\u{0435} \u{0432}\u{0434}\u{0430}\u{043B}\u{043E}\u{0441}\u{044F} \u{0434}\u{043E}\u{0434}\u{0430}\u{0442}\u{0438} \u{0444}\u{043E}\u{0442}\u{043E}")
    }

    func testPickerCancellationDoesNotShowErrorOrMutatePhoto() throws {
        let controller = NativeDemoSecretModeController(stateStore: store)
        let key = try XCTUnwrap(store.photoKey(document: try XCTUnwrap(repository.documents.first), slot: .portrait))
        controller.savePhoto("existing", for: key)

        controller.handlePhotoPickerCancellation()

        XCTAssertEqual(store.snapshot.photos[key], "existing")
        XCTAssertNil(controller.lastPhotoError)
    }

    func testCardsExposeOnlyAndroidEditableFieldsAndChildGesturesDoNotFlip() throws {
        let controller = NativeDemoSecretModeController(stateStore: store)
        store.setSecretMode(true)
        let cards = Dictionary(uniqueKeysWithValues: repository.documents.map {
            ($0.id, NativeDemoDocumentFaceView(document: $0, stateStore: store, secretController: controller))
        })
        let id = try XCTUnwrap(cards["id-card"])
        let taxpayer = try XCTUnwrap(cards["taxpayer"])
        let edoc = try XCTUnwrap(cards["e-document"])
        let driver = try XCTUnwrap(cards["driver-license"])

        XCTAssertEqual(id.editableTextFields, [.title, .owner, .birthLabel, .birthValue, .numberLabel, .numberValue])
        XCTAssertEqual(taxpayer.editableTextFields, [.title, .owner, .birthLabel, .birthValue, .numberLabel, .numberValue])
        XCTAssertEqual(edoc.editableTextFields, [.title, .owner, .birthLabel, .birthValue, .numberLabel, .numberValue])
        XCTAssertNil(edoc.renderedStatus)
        XCTAssertEqual(driver.editableTextFields, [.title, .owner, .birthLabel, .birthValue, .numberLabel, .numberValue, .categoryLabel, .categoryValue])
        XCTAssertFalse(taxpayer.hasEditablePhoto)
        XCTAssertFalse(driver.hasEditablePhoto)
        XCTAssertTrue(id.hasEditablePhoto)
    }

    func testDriverUsesAllFourAndroidOffsetGroupsAndKeepsPersistedTransformsWhenDisabled() throws {
        let expectedOffsets: [String: NativeDemoOffset] = [
            "flip/driver-license/heading": .init(x: 7, y: -3),
            "flip/driver-license/table2col": .init(x: -4, y: 9),
            "flip/driver-license/ticker": .init(x: 2, y: 5),
            "flip/driver-license/button": .init(x: 11, y: -6)
        ]
        expectedOffsets.forEach { store.setOffset($0.value, for: $0.key) }
        store.setSecretMode(true)
        let document = try XCTUnwrap(repository.documents.first { $0.id == "driver-license" })
        let face = NativeDemoDocumentFaceView(
            document: document,
            stateStore: store,
            secretController: NativeDemoSecretModeController(stateStore: store)
        )

        for (key, offset) in expectedOffsets {
            let group = try XCTUnwrap(face.subviews.recursiveView(withAccessibilityIdentifier: key))
            XCTAssertEqual(group.transform.tx, CGFloat(offset.x), key)
            XCTAssertEqual(group.transform.ty, CGFloat(offset.y), key)
            XCTAssertEqual(group.layer.borderWidth, 1, key)
            XCTAssertFalse(group.subviews.isEmpty, "\(key) must move a complete populated group")
        }
        let table = try XCTUnwrap(face.subviews.recursiveView(withAccessibilityIdentifier: "flip/driver-license/table2col"))
        XCTAssertGreaterThanOrEqual(table.subviews.count, 6)
        let ticker = try XCTUnwrap(face.subviews.recursiveView(withAccessibilityIdentifier: "flip/driver-license/ticker"))
        XCTAssertNotNil(ticker.subviews.compactMap { $0 as? UILabel }.first?.text)
        let button = try XCTUnwrap(face.subviews.recursiveView(withAccessibilityIdentifier: "flip/driver-license/button"))
        XCTAssertNotNil(button.subviews.recursiveFirst(of: NativeDemoEditableTextView.self))
        XCTAssertNotNil(button.subviews.recursiveFirst(of: UIButton.self))

        store.setSecretMode(false)
        face.refreshSecretState()

        for (key, offset) in expectedOffsets {
            let group = try XCTUnwrap(face.subviews.recursiveView(withAccessibilityIdentifier: key))
            XCTAssertEqual(group.transform.tx, CGFloat(offset.x), key)
            XCTAssertEqual(group.transform.ty, CGFloat(offset.y), key)
            XCTAssertEqual(group.layer.borderWidth, 0, key)
        }
    }
}

private extension Array where Element == UIView {
    func recursiveViews<View: UIView>(of type: View.Type) -> [View] {
        flatMap { view -> [View] in
            let own = (view as? View).map { [$0] } ?? []
            return own + view.subviews.recursiveViews(of: type)
        }
    }

    func recursiveView(withAccessibilityIdentifier identifier: String) -> UIView? {
        for view in self {
            if view.accessibilityIdentifier == identifier { return view }
            if let match = view.subviews.recursiveView(withAccessibilityIdentifier: identifier) { return match }
        }
        return nil
    }

    func recursiveFirst<View: UIView>(of type: View.Type) -> View? {
        for view in self {
            if let match = view as? View { return match }
            if let match = view.subviews.recursiveFirst(of: type) { return match }
        }
        return nil
    }
}
