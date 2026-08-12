import PhotosUI
import UIKit

enum NativeDemoTextDialogAction {
    case save
    case reset
    case cancel
}

final class NativeDemoSecretModeController: NSObject {
    struct TextDialog: Equatable {
        let title: String
        let saveTitle: String
        let resetTitle: String
        let cancelTitle: String
        let current: String
        let hasLengthCap: Bool
    }

    struct PhotoError: Equatable {
        let title: String
        let message: String
        let dismissTitle: String
    }

    static let photoErrorModel = PhotoError(
        title: "\u{041D}\u{0435} \u{0432}\u{0434}\u{0430}\u{043B}\u{043E}\u{0441}\u{044F} \u{0434}\u{043E}\u{0434}\u{0430}\u{0442}\u{0438} \u{0444}\u{043E}\u{0442}\u{043E}",
        message: "\u{0421}\u{043F}\u{0440}\u{043E}\u{0431}\u{0443}\u{0439}\u{0442}\u{0435} \u{0432}\u{0438}\u{0431}\u{0440}\u{0430}\u{0442}\u{0438} \u{0456}\u{043D}\u{0448}\u{0435} \u{0437}\u{043E}\u{0431}\u{0440}\u{0430}\u{0436}\u{0435}\u{043D}\u{043D}\u{044F}.",
        dismissTitle: "OK"
    )

    private weak var presenter: UIViewController?
    private let stateStore: NativeDemoStateStoreProtocol
    private var photoKeyAwaitingSelection: String?
    private var picker: PHPickerViewController?
    private var registeredFaces = NSHashTable<NativeDemoDocumentFaceView>.weakObjects()
    private(set) var lastPhotoError: PhotoError?

    init(stateStore: NativeDemoStateStoreProtocol) {
        self.stateStore = stateStore
        super.init()
    }

    func setPresenter(_ presenter: UIViewController?) {
        self.presenter = presenter
    }

    func register(_ face: NativeDemoDocumentFaceView) {
        registeredFaces.add(face)
    }

    func unregister(_ face: NativeDemoDocumentFaceView) {
        registeredFaces.remove(face)
    }

    func refreshRegisteredFaces() {
        registeredFaces.allObjects.forEach { $0.refreshSecretState() }
    }

    func textDialog(for key: String, current: String) -> TextDialog {
        TextDialog(
            title: "\u{0420}\u{0435}\u{0434}\u{0430}\u{0433}\u{0443}\u{0432}\u{0430}\u{0442}\u{0438} \u{0442}\u{0435}\u{043A}\u{0441}\u{0442}",
            saveTitle: "\u{0417}\u{0431}\u{0435}\u{0440}\u{0435}\u{0433}\u{0442}\u{0438}",
            resetTitle: "\u{0421}\u{043A}\u{0438}\u{043D}\u{0443}\u{0442}\u{0438}",
            cancelTitle: "\u{0421}\u{043A}\u{0430}\u{0441}\u{0443}\u{0432}\u{0430}\u{0442}\u{0438}",
            current: current,
            hasLengthCap: false
        )
    }

    func requestTextEditing(for key: String, current: String, from source: UIView?) {
        guard stateStore.snapshot.isSecretModeEnabled else { return }
        let dialog = textDialog(for: key, current: current)
        let host = presenter ?? source?.nearestViewController
        guard let host else { return }
        let alert = UIAlertController(title: dialog.title, message: nil, preferredStyle: .alert)
        alert.addTextField { $0.text = dialog.current }
        alert.addAction(UIAlertAction(title: dialog.saveTitle, style: .default) { [weak self, weak alert] _ in
            self?.performTextDialogAction(.save, key: key, value: alert?.textFields?.first?.text ?? "")
        })
        alert.addAction(UIAlertAction(title: dialog.resetTitle, style: .default) { [weak self] _ in
            self?.performTextDialogAction(.reset, key: key, value: nil)
        })
        alert.addAction(UIAlertAction(title: dialog.cancelTitle, style: .cancel) { [weak self] _ in
            self?.performTextDialogAction(.cancel, key: key, value: nil)
        })
        host.present(alert, animated: true)
    }

    func performTextDialogAction(_ action: NativeDemoTextDialogAction, key: String, value: String?) {
        switch action {
        case .save:
            saveText(value ?? "", for: key)
        case .reset:
            resetText(for: key)
        case .cancel:
            cancelTextEditing()
        }
    }

    func saveText(_ value: String, for key: String) {
        stateStore.setText(value, for: key)
        refreshRegisteredFaces()
    }

    func resetText(for key: String) {
        stateStore.setText(nil, for: key)
        refreshRegisteredFaces()
    }

    func cancelTextEditing() {
        // UIAlertController dismissal intentionally leaves the selected override untouched.
    }

    func canEditPhoto(document: NativeDemoDocument, slot: NativeDemoPhotoSlot) -> Bool {
        stateStore.photoKey(document: document, slot: slot) != nil
    }

    func requestPhotoPicking(for key: String, from source: UIView?) {
        guard stateStore.snapshot.isSecretModeEnabled else { return }
        let host = presenter ?? source?.nearestViewController
        guard let host else { return }
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        photoKeyAwaitingSelection = key
        self.picker = picker
        host.present(picker, animated: true)
    }

    func savePhoto(_ base64: String, for key: String) {
        stateStore.setPhoto(base64, for: key)
        lastPhotoError = nil
        refreshRegisteredFaces()
    }

    func resetPhoto(for key: String) {
        stateStore.setPhoto(nil, for: key)
        refreshRegisteredFaces()
    }

    func cancelPhotoPicking() {
        photoKeyAwaitingSelection = nil
        picker = nil
    }

    func handlePhotoPickerCancellation() {
        cancelPhotoPicking()
    }

    // Common real-PHPicker result path, also exposed for focused tests.
    func handlePhotoPickerResult(image: UIImage?, for key: String) {
        guard let image, let encoded = Self.encodedPhoto(from: image) else {
            presentPhotoError()
            return
        }
        savePhoto(encoded, for: key)
    }

    private func presentPhotoError() {
        let model = Self.photoErrorModel
        lastPhotoError = model
        guard let presenter else { return }
        let alert = UIAlertController(title: model.title, message: model.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: model.dismissTitle, style: .default))
        presenter.present(alert, animated: true)
    }

    static func photoSampleFactor(width: Int, height: Int) -> Int {
        let longest = max(width, height)
        var sample = 1
        while longest / (sample * 2) >= 1024 {
            sample *= 2
        }
        return sample
    }

    static func base64JPEG(_ data: Data) -> String {
        data.base64EncodedString()
    }

    static func encodedPhoto(from image: UIImage) -> String? {
        let sourceSize = pixelSize(of: image)
        guard sourceSize.width > 0, sourceSize.height > 0 else { return nil }
        let factor = photoSampleFactor(width: sourceSize.width, height: sourceSize.height)
        let target = CGSize(width: CGFloat(sourceSize.width / factor), height: CGFloat(sourceSize.height / factor))
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        let sampled = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: target)) }
        guard let jpeg = sampled.jpegData(compressionQuality: 0.80) else { return nil }
        return base64JPEG(jpeg)
    }

    private static func pixelSize(of image: UIImage) -> (width: Int, height: Int) {
        let width = image.cgImage?.width ?? Int((image.size.width * image.scale).rounded())
        let height = image.cgImage?.height ?? Int((image.size.height * image.scale).rounded())
        switch image.imageOrientation {
        case .left, .leftMirrored, .right, .rightMirrored:
            return (height, width)
        default:
            return (width, height)
        }
    }
}

extension NativeDemoSecretModeController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        let key = photoKeyAwaitingSelection
        picker.dismiss(animated: true) { [weak self] in
            guard let self else { return }
            defer { self.cancelPhotoPicking() }
            guard let key else { return }
            guard let provider = results.first?.itemProvider else {
                self.handlePhotoPickerCancellation()
                return
            }
            guard provider.canLoadObject(ofClass: UIImage.self) else {
                self.handlePhotoPickerResult(image: nil, for: key)
                return
            }
            provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
                DispatchQueue.main.async {
                    self?.handlePhotoPickerResult(image: image as? UIImage, for: key)
                }
            }
        }
    }
}

private extension UIView {
    var nearestViewController: UIViewController? {
        var responder: UIResponder? = self
        while let current = responder {
            if let controller = current as? UIViewController { return controller }
            responder = current.next
        }
        return nil
    }
}
