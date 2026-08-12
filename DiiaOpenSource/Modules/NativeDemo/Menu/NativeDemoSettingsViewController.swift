import UIKit

final class NativeDemoSettingsViewController: UIViewController {
    let rows: [NativeDemoSettingsRow]

    private let presenter: NativeDemoMenuPresenter
    private let onDismiss: (() -> Void)?
    private let gradientView = NativeDemoGradientView()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var biometricEnabled = false

    var isBiometricEnabled: Bool { biometricEnabled }

    init(presenter: NativeDemoMenuPresenter, onDismiss: (() -> Void)? = nil) {
        self.presenter = presenter
        self.onDismiss = onDismiss
        rows = presenter.settingsRows
        super.init(nibName: nil, bundle: nil)
        title = "Налаштування"
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        configureGradient()
        configureNavigationAppearance()
        configureCloseButton()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor.black.withAlphaComponent(0.10)
        tableView.showsVerticalScrollIndicator = false
        tableView.accessibilityIdentifier = "nativeDemo.settings.table"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "NativeDemoSettingsCell")
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    func setBiometricEnabled(_ enabled: Bool) {
        biometricEnabled = enabled
        guard isViewLoaded else { return }
        tableView.reloadData()
    }

    func makeDocumentOrderController() -> NativeDemoDocumentOrderViewController {
        presenter.makeDocumentOrderController()
    }

    private func configureGradient() {
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gradientView)
        NSLayoutConstraint.activate([
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gradientView.topAnchor.constraint(equalTo: view.topAnchor),
            gradientView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func configureNavigationAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: UIColor.black]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
    }

    private func showMessage(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Гаразд", style: .default))
        present(alert, animated: true)
    }

    private func configureCloseButton() {
        let closeButton = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(close)
        )
        closeButton.accessibilityLabel = "Закрити"
        navigationItem.leftBarButtonItem = closeButton
    }

    @objc private func close() {
        if let onDismiss {
            onDismiss()
        } else {
            dismiss(animated: true)
        }
    }
}

extension NativeDemoSettingsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = rows[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "NativeDemoSettingsCell", for: indexPath)
        cell.textLabel?.text = row.title
        cell.textLabel?.font = nativeDemoFont("e-Ukraine-Regular", size: 16, fallback: .regular)
        cell.textLabel?.textColor = .black
        cell.textLabel?.adjustsFontForContentSizeCategory = true
        cell.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(NativeDemoVisualStyle.cardOpacity)
        cell.tintColor = .black
        cell.accessibilityIdentifier = "nativeDemo.settings.row.\(row.kind.accessibilityComponent)"
        cell.accessoryView = nil
        cell.accessoryType = .disclosureIndicator
        if row.kind == .biometric {
            let toggle = UISwitch()
            toggle.isOn = biometricEnabled
            toggle.accessibilityLabel = row.title
            toggle.accessibilityIdentifier = "nativeDemo.settings.biometric.toggle"
            toggle.addTarget(self, action: #selector(biometricChanged(_:)), for: .valueChanged)
            cell.accessoryType = .none
            cell.accessoryView = toggle
        }
        return cell
    }

    func tableView(_: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.tableView.deselectRow(at: indexPath, animated: true)
        switch rows[indexPath.row].kind {
        case .documentOrder:
            let navigationController = UINavigationController(rootViewController: makeDocumentOrderController())
            navigationController.overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
            navigationController.modalPresentationStyle = .fullScreen
            present(navigationController, animated: true)
        case .pin:
            showMessage(title: "PIN-код", message: "Зміна PIN-коду недоступна у демо-версії.")
        case .biometric:
            break
        case .notifications:
            showMessage(title: "Налаштування сповіщень", message: "Налаштування сповіщень недоступні у демо-версії.")
        }
    }

    @objc private func biometricChanged(_ sender: UISwitch) {
        setBiometricEnabled(sender.isOn)
    }
}

private extension NativeDemoSettingsRowKind {
    var accessibilityComponent: String {
        switch self {
        case .documentOrder: return "document-order"
        case .pin: return "pin"
        case .notifications: return "notifications"
        case .biometric: return "biometric"
        }
    }
}
