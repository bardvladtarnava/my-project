import UIKit

enum NativeDemoServiceIconRenderer {
    private static let resourceNamesByCategoryID: [String: String] = [
        "armyHelp": "service_armyHelp",
        "invincibility": "service_invincibility",
        "diiaCard": "service_diiaCard",
        "militaryBonds": "service_militaryBonds",
        "droneLine": "service_droneLine",
        "nationalCashback": "service_nationalCashback",
        "enemyBot": "service_enemyBot",
        "restoration": "service_restoration",
        "damageRegistry": "service_damageRegistry",
        "veteranSport": "service_veteranSport",
        "driver": "service_driver",
        "residence": "service_residence",
        "survey": "service_survey",
        "stateHelp": "service_stateHelp",
        "marriage": "service_marriage",
        "idpServices": "service_idpServices",
        "business": "service_business",
        "unemployment": "service_unemployment",
        "courtServices": "service_courtServices",
        "eHouse": "service_eHouse",
        "enforcement": "service_enforcement",
        "certificates": "service_certificates",
        "entertainment": "service_entertainment",
        "depositRefund": "service_depositRefund",
        "veteranRegistry": "service_veteranRegistry",
        "housingVoucher": "service_housingVoucher",
        "carInsuranceCompensation": "service_carInsuranceCompensation"
    ]

    private static let imageCache = NSCache<NSString, UIImage>()

    static func resourceName(for categoryID: String) -> String? {
        resourceNamesByCategoryID[categoryID]
    }

    static func image(for categoryID: String) -> UIImage? {
        guard let resourceName = resourceName(for: categoryID) else { return nil }
        if let cached = imageCache.object(forKey: resourceName as NSString) {
            return cached
        }
        guard let resourceURL = resourceURL(named: resourceName),
              let data = try? Data(contentsOf: resourceURL),
              !data.isEmpty,
              let dataProvider = CGDataProvider(data: data as CFData),
              let document = CGPDFDocument(dataProvider),
              let page = document.page(at: 1) else {
            return nil
        }

        let pageBox = page.getBoxRect(.mediaBox)
        guard pageBox.width > 0, pageBox.height > 0 else { return nil }
        let size = CGSize(width: pageBox.width, height: pageBox.height)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = UIScreen.main.scale
        let renderedImage = UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cgContext = context.cgContext
            cgContext.translateBy(x: 0, y: size.height)
            cgContext.scaleBy(x: 1, y: -1)
            cgContext.translateBy(x: -pageBox.minX, y: -pageBox.minY)
            cgContext.drawPDFPage(page)
        }.withRenderingMode(.alwaysTemplate)
        imageCache.setObject(renderedImage, forKey: resourceName as NSString)
        return renderedImage
    }

    private static func resourceURL(named resourceName: String) -> URL? {
        for bundle in resourceBundles {
            if let nestedURL = bundle.url(
                forResource: resourceName,
                withExtension: "pdf",
                subdirectory: "NativeDemoServices"
            ) {
                return nestedURL
            }
            if let rootURL = bundle.url(forResource: resourceName, withExtension: "pdf") {
                return rootURL
            }
        }
        return nil
    }

    private static var resourceBundles: [Bundle] {
        let candidates = [Bundle.main, Bundle(for: NativeDemoServiceIconBundleToken.self)]
        return candidates.reduce(into: []) { bundles, candidate in
            guard !bundles.contains(where: { $0.bundleURL == candidate.bundleURL }) else { return }
            bundles.append(candidate)
        }
    }
}

private final class NativeDemoServiceIconBundleToken: NSObject {}
