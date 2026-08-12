import Foundation

protocol NativeDemoRepositoryProtocol {
    var documents: [NativeDemoDocument] { get }
    var feed: NativeDemoFeed { get }
    var serviceCategories: [NativeDemoServiceCategory] { get }
    var menuSections: [NativeDemoMenuSection] { get }
    var menuFooter: NativeDemoMenuFooter { get }
    var settingsRows: [NativeDemoSettingsRow] { get }
    var demoVersion: String { get }
}

final class NativeDemoRepository: NativeDemoRepositoryProtocol {
    static let defaultDocumentOrder = [
        "id-card", "foreign-passport", "taxpayer", "e-document", "driver-license"
    ]

    let documents: [NativeDemoDocument] = [
        NativeDemoDocument(
            id: "id-card", documentId: "demo-id-card-1", documentType: "internal-passport",
            title: "Паспорт громадянина\nУкраїни", owner: "Комаровський\nМикита\nОлександрович",
            birthDate: "23.06.2009", number: "20240001", numberLabel: "Номер:",
            visualTemplateKey: "passport_citizen", photoAssetName: "demo_face_id_card.jpg",
            editablePhotoKey: "flip/internal-passport/tmpl/PassportCitizen/photo",
            category: nil, status: nil, stackCount: 1
        ),
        NativeDemoDocument(
            id: "foreign-passport", documentId: "demo-foreign-passport-1", documentType: "foreign-passport",
            title: "Закордонний\nпаспорт", owner: "Комаровський\nМикита\nОлександрович",
            birthDate: "23.06.2008", number: "FH123456", numberLabel: "Номер:",
            visualTemplateKey: "foreign_passport", photoAssetName: "demo_face_foreign_passport.jpg",
            editablePhotoKey: "flip/foreign-passport/tmpl/ForeignPassport/photo",
            category: nil, status: nil, stackCount: 2
        ),
        NativeDemoDocument(
            id: "taxpayer", documentId: "demo-taxpayer-card-1", documentType: "taxpayer-card",
            title: "Картка платника\nподатків", owner: "Тарнавський\nВладислав\nМирославович",
            birthDate: "04.12.2009", number: "4015002570", numberLabel: "РНОКПП",
            visualTemplateKey: "taxpayer_card", photoAssetName: nil, editablePhotoKey: nil,
            category: nil, status: nil, stackCount: 1
        ),
        NativeDemoDocument(
            id: "e-document", documentId: "demo-edocument-1", documentType: "e-document",
            title: "єДокумент", owner: "Комаровський\nМикита\nОлександрович",
            birthDate: "23.06.2008", number: "000000001", numberLabel: "РНОКПП:",
            visualTemplateKey: "edocument", photoAssetName: "demo_face_edocument.jpg",
            editablePhotoKey: "flip/e-document/tmpl/EDocument/photo",
            category: nil, status: "Активний", stackCount: 1
        ),
        NativeDemoDocument(
            id: "driver-license", documentId: "demo-dl-1", documentType: "driver-license",
            title: "Посвідчення водія", owner: "Комаровський\nМикита\nОлександрович",
            birthDate: "23.06.2008", number: "ААА123456", numberLabel: "Номер:",
            visualTemplateKey: "driver_license", photoAssetName: nil, editablePhotoKey: nil,
            category: "B", status: nil, stackCount: 1
        )
    ]

    let feed = NativeDemoFeed(
        greeting: "Привіт, Микита 👋",
        notifications: [
            NativeDemoFeedItem(id: "feed-msg-1", label: "Зверніть увагу", title: "Не завжди носите паспорт чи посвідку із собою? Створіть підпис за допомогою Дія.Підпис — і документи завжди будуть під рукою.", imageName: nil, action: nil),
            NativeDemoFeedItem(id: "feed-msg-2", label: "Дія", title: "Маєте нові повідомлення. Відкрийте розділ повідомлень, щоб переглянути всі.", imageName: nil, action: nil)
        ],
        invincibilityCard: NativeDemoFeedItem(id: "invincibility", label: "Незламність", title: "Мапа укриттів, Пунктів незламності та відділень Power Banking.\nЗаява про відсутній зв'язок.", imageName: nil, action: nil),
        quickActions: [
            NativeDemoFeedItem(id: "scanner", label: "Дія Сканер", title: nil, imageName: "scannerWhite", action: nil),
            NativeDemoFeedItem(id: "military-bonds", label: "Військові облігації", title: nil, imageName: "tridentWhite", action: nil),
            NativeDemoFeedItem(id: "offline", label: "Відсутній зв’язок", title: nil, imageName: "failedConnection", action: nil)
        ],
        droneLineBanner: NativeDemoFeedItem(id: "drone-line", label: "Змінити хід подій", title: "Лінія дронів", imageName: "feed_banner_drone_line.jpg", action: nil),
        news: [
            NativeDemoFeedItem(id: "feed-news-1", label: "23 червня, 16:15", title: "Купуйте військові облігації Алупка — в Дії", imageName: "feed_news_1.jpg", action: nil),
            NativeDemoFeedItem(id: "feed-news-2", label: "22 червня, 12:00", title: "Нові можливості в застосунку Дія", imageName: "feed_news_2.jpg", action: nil),
            NativeDemoFeedItem(id: "feed-news-3", label: "20 червня, 10:30", title: "Оновлення сервісів у Дії", imageName: "feed_news_2.jpg", action: nil),
            NativeDemoFeedItem(id: "feed-news-4", label: "18 червня, 14:45", title: "Дія.Підпис: підписуйте документи онлайн", imageName: "feed_news_2.jpg", action: nil),
            NativeDemoFeedItem(id: "feed-news-5", label: "16 червня, 09:20", title: "єДокумент доступний у застосунку", imageName: "feed_news_2.jpg", action: nil),
            NativeDemoFeedItem(id: "feed-news-6", label: "14 червня, 11:05", title: "Нові послуги для ФОПів у Дії", imageName: "feed_news_2.jpg", action: nil)
        ],
        popularServices: [
            NativeDemoFeedItem(id: "feed-service-1", label: "Опитування", title: nil, imageName: nil, action: nil),
            NativeDemoFeedItem(id: "feed-service-2", label: "Заміна водійського посвідчення", title: nil, imageName: nil, action: nil),
            NativeDemoFeedItem(id: "feed-service-3", label: "Податки ФОП", title: nil, imageName: nil, action: nil)
        ]
    )

    let serviceCategories: [NativeDemoServiceCategory] = [
        ("armyHelp", "Допомога армії"), ("invincibility", "Незламність"), ("diiaCard", "Дія.Картка"),
        ("militaryBonds", "Військові облігації"), ("droneLine", "Лінія дронів"), ("nationalCashback", "Національний кешбек"),
        ("enemyBot", "Чатбот єВорог"), ("restoration", "єВідновлення"), ("damageRegistry", "Міжнародний Реєстр збитків"),
        ("veteranSport", "Ветеранський спорт"), ("driver", "Водієві"), ("residence", "Місце проживання"),
        ("survey", "Опитування"), ("stateHelp", "Допомога від держави"), ("marriage", "Шлюб онлайн"),
        ("idpServices", "Послуги для ВПО"), ("business", "Підприємцю"), ("unemployment", "Допомога по безробіттю"),
        ("courtServices", "Судові послуги"), ("eHouse", "єОселя"), ("enforcement", "Виконавчі провадження"),
        ("certificates", "Довідки та витяги"), ("entertainment", "Розваги"), ("depositRefund", "Повернення вкладів"),
        ("veteranRegistry", "Дані з реєстру ветеранів"), ("housingVoucher", "Заява на житловий ваучер"),
        ("carInsuranceCompensation", "Компенсація автоцивілки")
    ].enumerated().map { index, entry in
        NativeDemoServiceCategory(
            id: entry.0,
            title: entry.1,
            sortOrder: index,
            services: [NativeDemoService(id: entry.0, title: entry.1, action: nil)]
        )
    }

    let menuSections: [NativeDemoMenuSection] = [
        NativeDemoMenuSection(id: "personal", items: [
            NativeDemoMenuItem(id: "notifications", title: "Повідомлення", route: "notifications")
        ]),
        NativeDemoMenuSection(id: "signing", items: [
            NativeDemoMenuItem(id: "diia-sign", title: "Дія.Підпис", route: "diia-sign"),
            NativeDemoMenuItem(id: "signing-history", title: "Історія підписань", route: "signing-history")
        ]),
        NativeDemoMenuSection(id: "settings", items: [
            NativeDemoMenuItem(id: "settings", title: "Налаштування", route: "settings"),
            NativeDemoMenuItem(id: "update", title: "Оновити застосунок", route: "update"),
            NativeDemoMenuItem(id: "devices", title: "Підключені пристрої", route: "devices"),
            NativeDemoMenuItem(id: "secret-mode", title: "Секретний режим", route: "secret-mode")
        ]),
        NativeDemoMenuSection(id: "support", items: [
            NativeDemoMenuItem(id: "support", title: "Служба підтримки", route: "support"),
            NativeDemoMenuItem(id: "copy-device-id", title: "Копіювати номер пристрою", route: "copy-device-id"),
            NativeDemoMenuItem(id: "faq", title: "Питання та відповіді", route: "faq")
        ])
    ]

    let menuFooter = NativeDemoMenuFooter(
        logout: NativeDemoMenuItem(id: "logout", title: "Вийти", route: "logout"),
        policy: NativeDemoMenuPolicy(
            id: "app-policy",
            title: "Повідомлення про обробку персональних даних",
            resource: "https://diia.gov.ua/app_policy"
        )
    )

    let settingsRows: [NativeDemoSettingsRow] = [
        .init(kind: .documentOrder, title: "Змінити порядок документів"),
        .init(kind: .pin, title: "Змінити код для входу"),
        .init(kind: .notifications, title: "Налаштувати сповіщення"),
        .init(kind: .biometric, title: "Біометрична авторизація")
    ]

    let demoVersion = "4.25.4.3"
}
