import UIKit

final class NativeDemoServiceSearchViewController: UIViewController {
    private let allServices: [NativeDemoService]
    private let gradientView = NativeDemoGradientView()
    let searchTextField = NativeDemoMinimumHitSearchTextField()
    let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let resultsContainer = UIView()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let emptyLabel = UILabel()

    private(set) var visibleResults: [NativeDemoService] = []
    private(set) var emptyStateTitle: String?
    var shouldFocusSearchField: Bool { true }

    init(categories: [NativeDemoServiceCategory]) {
        allServices = categories
            .sorted { $0.sortOrder < $1.sortOrder }
            .flatMap(\.services)
        super.init(nibName: nil, bundle: nil)
        title = "Сервіси"
        modalPresentationStyle = .fullScreen
        overrideUserInterfaceStyle = NativeDemoVisualStyle.interfaceStyle
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NativeDemoVisualStyle.topBlue
        configureGradient()
        configureNavigation()
        configureSearchField()
        configureResults()
        renderResults()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if shouldFocusSearchField {
            searchTextField.becomeFirstResponder()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let layout = NativeDemoServicesVisualLayout(canvasWidth: view.bounds.width)
        titleLabel.font = nativeDemoFont(
            "e-UkraineHead-Regular",
            size: layout.titleFontSize,
            fallback: .regular
        )
        searchTextField.layer.cornerRadius = layout.searchCornerRadius
    }

    func updateQuery(_ query: String) {
        searchTextField.text = query
        if query.count >= 2 {
            visibleResults = allServices.filter { $0.title.localizedCaseInsensitiveContains(query) }
        } else {
            visibleResults = []
        }
        emptyStateTitle = query.count > 2 && visibleResults.isEmpty
            ? "Не знайдено жодної послуги"
            : nil
        if isViewLoaded {
            renderResults()
        }
    }

    @discardableResult
    func selectResult(at index: Int) -> Bool {
        guard visibleResults.indices.contains(index) else { return false }
        return false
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

    private func configureNavigation() {
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.accessibilityIdentifier = "nativeDemo.services.search.close"
        backButton.accessibilityLabel = "Назад"
        backButton.tintColor = .black
        backButton.setImage(
            UIImage(systemName: "chevron.backward")?.withConfiguration(
                UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)
            ),
            for: .normal
        )
        backButton.addTarget(self, action: #selector(close), for: .touchUpInside)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.textColor = .black
        titleLabel.font = nativeDemoFont("e-UkraineHead-Regular", size: 32, fallback: .regular)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.accessibilityTraits = .header

        view.addSubview(backButton)
        view.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 50),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.heightAnchor.constraint(equalToConstant: 39),
            backButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            backButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func configureSearchField() {
        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        searchTextField.accessibilityIdentifier = "nativeDemo.services.searchField"
        searchTextField.accessibilityLabel = "Пошук послуг"
        searchTextField.placeholder = "Що шукаєте?"
        searchTextField.textColor = .black
        searchTextField.tintColor = .black
        searchTextField.backgroundColor = .white
        searchTextField.borderStyle = .none
        searchTextField.layer.cornerRadius = 18
        searchTextField.clipsToBounds = true
        searchTextField.font = nativeDemoFont("e-Ukraine-Regular", size: 14, fallback: .regular)
        searchTextField.returnKeyType = .search
        searchTextField.clearButtonMode = .whileEditing
        searchTextField.autocorrectionType = .no
        searchTextField.autocapitalizationType = .none
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        view.addSubview(searchTextField)
        NSLayoutConstraint.activate([
            searchTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
            searchTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            searchTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            searchTextField.heightAnchor.constraint(equalToConstant: 42)
        ])
    }

    private func configureResults() {
        resultsContainer.translatesAutoresizingMaskIntoConstraints = false
        resultsContainer.backgroundColor = NativeDemoVisualStyle.paleCard.withAlphaComponent(
            NativeDemoVisualStyle.cardOpacity
        )
        resultsContainer.layer.cornerRadius = NativeDemoVisualStyle.cardCornerRadius
        resultsContainer.clipsToBounds = true

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor.black.withAlphaComponent(0.12)
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.rowHeight = 64
        tableView.keyboardDismissMode = .onDrag
        tableView.dataSource = self
        tableView.delegate = self
        tableView.accessibilityIdentifier = "nativeDemo.services.search.results"

        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyLabel.font = nativeDemoFont("e-Ukraine-Regular", size: 16, fallback: .regular)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.textColor = UIColor.black.withAlphaComponent(0.55)
        emptyLabel.accessibilityIdentifier = "nativeDemo.services.search.empty"

        resultsContainer.addSubview(tableView)
        resultsContainer.addSubview(emptyLabel)
        view.addSubview(resultsContainer)
        NSLayoutConstraint.activate([
            resultsContainer.topAnchor.constraint(equalTo: searchTextField.bottomAnchor, constant: 19),
            resultsContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            resultsContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            resultsContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            tableView.topAnchor.constraint(equalTo: resultsContainer.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: resultsContainer.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: resultsContainer.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: resultsContainer.bottomAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: resultsContainer.leadingAnchor, constant: 24),
            emptyLabel.trailingAnchor.constraint(equalTo: resultsContainer.trailingAnchor, constant: -24),
            emptyLabel.centerYAnchor.constraint(equalTo: resultsContainer.centerYAnchor)
        ])
    }

    private func renderResults() {
        emptyLabel.text = emptyStateTitle
        emptyLabel.isHidden = emptyStateTitle == nil
        tableView.isHidden = emptyStateTitle != nil
        tableView.reloadData()
    }

    @objc private func close() {
        dismiss(animated: true)
    }

    @objc private func searchTextChanged() {
        updateQuery(searchTextField.text ?? "")
    }
}

extension NativeDemoServiceSearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        visibleResults.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "NativeDemoServiceSearchCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .default, reuseIdentifier: identifier)
        let service = visibleResults[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = service.title
        content.textProperties.font = nativeDemoFont("e-Ukraine-Regular", size: 16, fallback: .regular)
        content.textProperties.color = .black
        cell.contentConfiguration = content
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.accessibilityIdentifier = "nativeDemo.services.search.result.\(service.id)"
        cell.accessibilityLabel = service.title
        cell.accessibilityTraits = .button
        return cell
    }

    func tableView(_: UITableView, didSelectRowAt indexPath: IndexPath) {
        _ = selectResult(at: indexPath.row)
    }
}
