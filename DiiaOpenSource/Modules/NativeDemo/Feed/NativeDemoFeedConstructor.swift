import Foundation
import DiiaCommonTypes
import DiiaUIComponents

protocol NativeDemoFeedModelDecoding {
    func decode(_ payload: Data) throws -> DSConstructorModel
}

struct NativeDemoFeedJSONDecoder: NativeDemoFeedModelDecoding {
    func decode(_ payload: Data) throws -> DSConstructorModel {
        try JSONDecoder().decode(DSConstructorModel.self, from: payload)
    }
}

enum NativeDemoFeedConstructor {
    static func buildModel(
        feed: NativeDemoFeed,
        decoder: NativeDemoFeedModelDecoding = NativeDemoFeedJSONDecoder()
    ) -> DSConstructorModel {
        do {
            let payload = constructorPayload(feed: feed)
            let data = try JSONSerialization.data(withJSONObject: payload)
            return try decoder.decode(data)
        } catch {
            return fallbackModel(greeting: feed.greeting)
        }
    }

    private static func constructorPayload(feed: NativeDemoFeed) -> [String: Any] {
        let body: [[String: Any]] = [
            ["sectionTitleAtm": ["label": "Нові повідомлення"]],
            ["smallNotificationCarouselOrg": [
                "dotNavigationAtm": ["count": feed.notifications.count],
                "items": feed.notifications.map(notification)
            ]],
            ["whiteCardMlc": invincibilityCard(feed.invincibilityCard)],
            ["btnIconRoundedGroupOrg": ["items": feed.quickActions.map(quickAction)]],
            ["imageCardMlc": droneLineBanner(feed.droneLineBanner)],
            ["sectionTitleAtm": ["label": "Що нового?"]],
            ["halvedCardCarouselOrg": [
                "dotNavigationAtm": ["count": feed.news.count],
                "items": feed.news.map(newsItem)
            ]],
            ["sectionTitleAtm": ["label": "Популярні послуги"]],
            ["listItemGroupOrg": ["items": feed.popularServices.map(popularService)]]
        ]

        return [
            "topGroup": [["topGroupOrg": ["titleGroupMlc": ["heroText": feed.greeting]]]],
            "body": body
        ]
    }

    private static func fallbackModel(greeting: String) -> DSConstructorModel {
        DSConstructorModel(
            topGroup: [
                AnyCodable.dictionary([
                    "topGroupOrg": AnyCodable.fromEncodable(encodable: DSTopGroupOrg(titleGroupMlc: .init(heroText: greeting)))
                ])
            ],
            body: [
                AnyCodable.dictionary([
                    "sectionTitleAtm": AnyCodable.fromEncodable(encodable: DSTitleLabelMlc(label: "Не вдалося завантажити стрічку", componentId: "nativeDemoFeedFallback"))
                ])
            ],
            bottomGroup: nil,
            ratingForm: nil
        )
    }

    private static func notification(_ item: NativeDemoFeedItem) -> [String: Any] {
        ["smallNotificationMlc": [
            "id": item.id,
            "label": item.label,
            "text": item.title ?? "",
            "accessibilityDescription": item.title ?? ""
        ]]
    }

    private static func invincibilityCard(_ item: NativeDemoFeedItem) -> [String: Any] {
        [
            "doubleIconAtm": ["code": "tripleIcon"],
            "smallIconAtm": ["code": "ellipseArrowRight"],
            "title": item.label,
            "label": item.title ?? "",
            "action": noOpAction
        ]
    }

    private static func quickAction(_ item: NativeDemoFeedItem) -> [String: Any] {
        ["btnIconRoundedMlc": [
            "label": item.label,
            "icon": item.imageName ?? "",
            "action": noOpAction
        ]]
    }

    private static func droneLineBanner(_ item: NativeDemoFeedItem) -> [String: Any] {
        [
            "iconRight": "ellipseWhiteArrowRight",
            "image": localImageURL(named: item.imageName),
            "label": item.label,
            "imageAltText": item.title ?? "",
            "action": noOpAction
        ]
    }

    private static func newsItem(_ item: NativeDemoFeedItem) -> [String: Any] {
        ["halvedCardMlc": [
            "id": item.id,
            "title": item.title ?? "",
            "image": localImageURL(named: item.imageName),
            "label": item.label,
            "accessibilityDescription": item.title ?? ""
        ]]
    }

    private static func popularService(_ item: NativeDemoFeedItem) -> [String: Any] {
        [
            "id": item.id,
            "label": item.label,
            "iconRight": ["code": "ellipseArrowRight"],
            "accessibilityDescription": item.label
        ]
    }

    private static func localImageURL(named imageName: String?) -> String {
        guard let imageName else {
            return URL(fileURLWithPath: "/dev/null").absoluteString
        }
        let name = URL(fileURLWithPath: imageName)
        guard let imageURL = Bundle(for: FeedViewController.self).url(
            forResource: name.deletingPathExtension().lastPathComponent,
            withExtension: name.pathExtension,
            subdirectory: "NativeDemoFeed"
        ) else {
            return URL(fileURLWithPath: "/dev/null").absoluteString
        }
        return imageURL.absoluteString
    }

    // These DiiaUIComponents models require a non-optional action. Repository fixtures remain actionless.
    private static let noOpAction: [String: String] = ["type": "nativeDemoNoOp"]
}
