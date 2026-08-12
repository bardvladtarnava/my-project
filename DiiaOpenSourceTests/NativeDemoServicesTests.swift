import XCTest
import UIKit
@testable import DiiaOpenSource

final class NativeDemoServicesTests: XCTestCase {
    private let categoryIDs = [
        "armyHelp", "invincibility", "diiaCard", "militaryBonds", "droneLine",
        "nationalCashback", "enemyBot", "restoration", "damageRegistry", "veteranSport",
        "driver", "residence", "survey", "stateHelp", "marriage", "idpServices",
        "business", "unemployment", "courtServices", "eHouse", "enforcement", "certificates",
        "entertainment", "depositRefund", "veteranRegistry", "housingVoucher",
        "carInsuranceCompensation"
    ]

    func testServicesExposeAllAndroidCategoriesInOrderWithOnlyHiddenSingleTab() {
        let controller = NativeDemoServicesViewController(repository: NativeDemoRepository())

        XCTAssertEqual(controller.categoryIDs, categoryIDs)
        XCTAssertEqual(controller.categoryIDs.count, 27)
        XCTAssertEqual(controller.tabTitles, ["Усі послуги"])
        XCTAssertTrue(controller.isTabControlHidden)
    }

    func testEveryRepositoryCategoryHasOneDedicatedTemplatePDF() throws {
        let categories = NativeDemoRepository().serviceCategories
        let mappedNames = categoryIDs.compactMap(NativeDemoServiceIconRenderer.resourceName(for:))

        XCTAssertEqual(categories.map(\.id), categoryIDs)
        XCTAssertEqual(mappedNames, categoryIDs.map { "service_\($0)" })
        XCTAssertEqual(Set(mappedNames).count, 27)
        XCTAssertNil(NativeDemoServiceIconRenderer.resourceName(for: "unknown"))
        XCTAssertNil(NativeDemoServiceIconRenderer.image(for: "unknown"))

        for categoryID in categoryIDs {
            let image = try XCTUnwrap(
                NativeDemoServiceIconRenderer.image(for: categoryID),
                "Missing rendered PDF for \(categoryID)"
            )
            XCTAssertEqual(image.renderingMode, .alwaysTemplate, categoryID)
        }
    }

    func testReferenceMotifResourcesRenderAsDistinctGlyphs() throws {
        let referenceMotifIDs = [
            "armyHelp", "invincibility", "diiaCard", "militaryBonds", "nationalCashback",
            "enemyBot", "restoration", "veteranSport", "damageRegistry", "residence"
        ]
        let renderedGlyphs = try referenceMotifIDs.map { categoryID in
            try XCTUnwrap(NativeDemoServiceIconRenderer.image(for: categoryID)?.pngData(), categoryID)
        }

        XCTAssertEqual(Set(renderedGlyphs).count, referenceMotifIDs.count)
    }

    func testReferenceGeometryAt390PointsUsesApprovedGridMetrics() {
        let layout = NativeDemoServicesVisualLayout(canvasWidth: 390)

        XCTAssertEqual(layout.sideMargin, 24, accuracy: 0.001)
        XCTAssertEqual(layout.titleFontSize, 32, accuracy: 0.001)
        XCTAssertEqual(layout.searchSize, CGSize(width: 342, height: 42))
        XCTAssertEqual(layout.searchCornerRadius, 18, accuracy: 0.001)
        XCTAssertEqual(layout.columnGap, 8, accuracy: 0.001)
        XCTAssertEqual(layout.rowGap, 8, accuracy: 0.001)
        XCTAssertEqual(layout.cardSize, CGSize(width: 167, height: 113))
        XCTAssertEqual(layout.cardCornerRadius, 20, accuracy: 0.001)
        XCTAssertEqual(layout.iconChipFrame, CGRect(x: 16, y: 16, width: 33, height: 33))
        XCTAssertEqual(layout.cardTitleLeading, 16, accuracy: 0.001)
        XCTAssertEqual(layout.cardTitleBottom, 16, accuracy: 0.001)
        XCTAssertEqual(layout.gridTop, 165, accuracy: 0.001)
    }

    func testSearchPillKeepsReferenceVisualSizeAndExpandsItsHitAndAccessibilityArea() {
        for width in [CGFloat(390), CGFloat(320)] {
            let controller = NativeDemoServicesViewController(repository: NativeDemoRepository())
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 844))
            window.rootViewController = controller
            window.makeKeyAndVisible()
            controller.loadViewIfNeeded()
            controller.view.layoutIfNeeded()

            XCTAssertEqual(controller.searchButton.frame.height, 42, accuracy: 0.001)
            if width == 390 {
                XCTAssertEqual(controller.searchButton.frame.width, 342, accuracy: 0.001)
            }
            XCTAssertGreaterThanOrEqual(controller.searchButton.minimumHitBounds.width, 44)
            XCTAssertGreaterThanOrEqual(controller.searchButton.minimumHitBounds.height, 44)
            XCTAssertGreaterThanOrEqual(controller.searchButton.accessibilityFrame.width, 44)
            XCTAssertGreaterThanOrEqual(controller.searchButton.accessibilityFrame.height, 44)
            XCTAssertTrue(controller.searchButton.point(
                inside: CGPoint(x: controller.searchButton.bounds.midX, y: -0.5),
                with: nil
            ))
            window.isHidden = true
        }
    }

    func testServicesApplyReferenceGeometryAndAccessibleIconCards() {
        let controller = NativeDemoServicesViewController(repository: NativeDemoRepository())
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        controller.view.layoutIfNeeded()

        XCTAssertEqual(controller.overrideUserInterfaceStyle, .light)
        XCTAssertEqual(controller.servicesTitleLabel.text, "Сервіси")
        XCTAssertEqual(controller.servicesTitleLabel.font.pointSize, 32, accuracy: 0.001)
        XCTAssertEqual(controller.searchButton.frame.minX, 24, accuracy: 0.001)
        XCTAssertEqual(controller.searchButton.frame.width, 342, accuracy: 0.001)
        XCTAssertEqual(controller.searchButton.frame.height, 42, accuracy: 0.001)
        XCTAssertEqual(controller.searchButton.layer.cornerRadius, 18, accuracy: 0.001)
        XCTAssertEqual(controller.searchButton.accessibilityLabel, "Пошук послуг")

        guard let firstCard = controller.collectionView(
            controller.servicesCollectionView,
            cellForItemAt: IndexPath(item: 0, section: 0)
        ) as? NativeDemoServiceCategoryCell else {
            return XCTFail("Services must vend native category cards")
        }
        XCTAssertEqual(firstCard.categoryID, "armyHelp")
        XCTAssertNotNil(firstCard.resolvedIcon)

        let category = NativeDemoRepository().serviceCategories[0]
        let card = NativeDemoServiceCategoryCell(frame: CGRect(x: 0, y: 0, width: 167, height: 113))
        card.configure(category: category)
        card.layoutIfNeeded()

        XCTAssertEqual(card.iconChipFrame, CGRect(x: 16, y: 16, width: 33, height: 33))
        XCTAssertEqual(card.categoryID, "armyHelp")
        XCTAssertNotNil(card.resolvedIcon)
        XCTAssertEqual(card.accessibilityLabel, category.title)
        XCTAssertTrue(card.accessibilityTraits.contains(.button))
    }

    func testSearchButtonNavigationCreatesFullScreenSearchController() {
        let controller = NativeDemoServicesViewController(repository: NativeDemoRepository())
        controller.loadViewIfNeeded()

        controller.searchButton.sendActions(for: .touchUpInside)

        guard let search = controller.activeSearchController else {
            return XCTFail("The search button must request a search controller")
        }
        XCTAssertEqual(search.title, "Сервіси")
        XCTAssertEqual(search.modalPresentationStyle, .fullScreen)
        XCTAssertEqual(search.overrideUserInterfaceStyle, .light)
    }

    func testSearchUsesTwoCharacterThresholdAndLocalizedCaseInsensitiveMatching() {
        let search = NativeDemoServiceSearchViewController(categories: NativeDemoRepository().serviceCategories)
        search.loadViewIfNeeded()

        XCTAssertEqual(search.searchTextField.placeholder, "Що шукаєте?")

        search.updateQuery("д")
        XCTAssertTrue(search.visibleResults.isEmpty)
        XCTAssertNil(search.emptyStateTitle)

        search.updateQuery("дІ")
        XCTAssertEqual(search.visibleResults.map(\.title), ["Дія.Картка"])
        XCTAssertNil(search.emptyStateTitle)
    }

    func testSearchShowsExactEmptyStateOnlyPastTwoCharacters() {
        let search = NativeDemoServiceSearchViewController(categories: NativeDemoRepository().serviceCategories)

        search.updateQuery("zz")
        XCTAssertTrue(search.visibleResults.isEmpty)
        XCTAssertNil(search.emptyStateTitle)

        search.updateQuery("zzz")
        XCTAssertEqual(search.emptyStateTitle, "Не знайдено жодної послуги")
    }

    func testSearchPresentsReferenceControlsAndRequestsFocus() {
        for width in [CGFloat(390), CGFloat(320)] {
            let search = NativeDemoServiceSearchViewController(categories: NativeDemoRepository().serviceCategories)
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 844))
            window.rootViewController = search
            window.makeKeyAndVisible()
            search.loadViewIfNeeded()
            search.view.layoutIfNeeded()

            XCTAssertTrue(search.shouldFocusSearchField)
            XCTAssertEqual(search.overrideUserInterfaceStyle, .light)
            XCTAssertEqual(search.searchTextField.frame.minX, 24, accuracy: 0.001)
            if width == 390 {
                XCTAssertEqual(search.searchTextField.frame.width, 342, accuracy: 0.001)
            }
            XCTAssertEqual(search.searchTextField.frame.height, 42, accuracy: 0.001)
            XCTAssertEqual(search.backButton.accessibilityLabel, "Назад")
            XCTAssertEqual(search.backButton.accessibilityIdentifier, "nativeDemo.services.search.close")
            XCTAssertGreaterThanOrEqual(search.searchTextField.minimumHitBounds.height, 44)
            XCTAssertGreaterThanOrEqual(search.searchTextField.accessibilityFrame.height, 44)
            window.isHidden = true
        }
    }

    func testSearchResultActionIsNoOpAndServicesUseOnlyOfflineRepositoryData() {
        let repository = NetworkProhibitedRepository()
        let controller = NativeDemoServicesViewController(repository: repository)
        let search = controller.makeSearchViewController()

        search.updateQuery("ар")
        XCTAssertFalse(search.selectResult(at: 0))
        XCTAssertFalse(controller.selectCategory(at: 0))
        XCTAssertEqual(repository.serviceCategoryReads, 1)
        XCTAssertTrue(search.shouldFocusSearchField)
    }
}

private final class NetworkProhibitedRepository: NativeDemoRepositoryProtocol {
    private let fixture = NativeDemoRepository()
    private(set) var serviceCategoryReads = 0

    var documents: [NativeDemoDocument] { fatalError("Services must not read documents") }
    var feed: NativeDemoFeed { fatalError("Services must not read feed") }
    var serviceCategories: [NativeDemoServiceCategory] {
        serviceCategoryReads += 1
        return fixture.serviceCategories
    }
    var menuSections: [NativeDemoMenuSection] { fatalError("Services must not read menu") }
    var menuFooter: NativeDemoMenuFooter { fatalError("Services must not read menu") }
    var settingsRows: [NativeDemoSettingsRow] { fatalError("Services must not read settings") }
    var demoVersion: String { fatalError("Services must not read version") }
}
