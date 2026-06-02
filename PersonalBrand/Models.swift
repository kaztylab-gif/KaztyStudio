import CoreLocation
import Foundation
import FirebaseFirestore

struct DiaryEntry: Identifiable {
    let id: String
    let date: String
    let title: String
    let themeId: String?
    let themeName: String
    let summary: String
    let body: String
    let coverImageUrl: String?
    let bodyImageUrls: [String]
    let youtubeUrl: String?
    let appleMusicUrl: String?
    let locationName: String?
    let locationAddress: String?
    let latitude: Double?
    let longitude: Double?
    let createdAt: Date?
    let updatedAt: Date?
    let isFeaturedTopic: Bool

    var hasCoverImage: Bool {
        guard let coverImageUrl else {
            return false
        }

        return !coverImageUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var hasYouTubeVideo: Bool {
        guard let youtubeUrl else {
            return false
        }

        return !youtubeUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var hasAppleMusic: Bool {
        guard let appleMusicUrl else {
            return false
        }

        return !appleMusicUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var locationCoordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else {
            return nil
        }

        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var locationLabel: String {
        if let locationName,
           !locationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return locationName
        }

        return title
    }

    init(
        id: String = UUID().uuidString,
        date: String,
        title: String,
        themeId: String? = nil,
        themeName: String,
        summary: String,
        body: String,
        coverImageUrl: String? = nil,
        bodyImageUrls: [String] = [],
        youtubeUrl: String? = nil,
        appleMusicUrl: String? = nil,
        locationName: String? = nil,
        locationAddress: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil,
        isFeaturedTopic: Bool = false
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.themeId = themeId
        self.themeName = themeName
        self.summary = summary
        self.body = body
        self.coverImageUrl = coverImageUrl
        self.bodyImageUrls = bodyImageUrls
        self.youtubeUrl = youtubeUrl
        self.appleMusicUrl = appleMusicUrl
        self.locationName = locationName
        self.locationAddress = locationAddress
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isFeaturedTopic = isFeaturedTopic
    }

    init?(document: QueryDocumentSnapshot) {
        let data = document.data()

        let themeName = Self.readThemeName(from: data)
        let title = Self.readString("title", from: data, fallback: "無題のジャーナル")
        let summary = Self.readString("summary", from: data)
        let body = Self.readString("body", from: data)
        let date = Self.readString("date", from: data, fallback: Self.readDateString(from: data))

        self.id = document.documentID
        self.date = date
        self.title = title
        self.themeId = data["themeId"] as? String
        self.themeName = themeName
        self.summary = summary
        self.body = body
        self.coverImageUrl = Self.readOptionalString("coverImageUrl", from: data)
        self.bodyImageUrls = data["bodyImageUrls"] as? [String] ?? []
        self.youtubeUrl = Self.readOptionalString("youtubeUrl", from: data)
        self.appleMusicUrl = Self.readOptionalString("appleMusicUrl", from: data)
        self.locationName = Self.readOptionalString("locationName", from: data)
        self.locationAddress = Self.readOptionalString("locationAddress", from: data)
        self.latitude = Self.readDouble("latitude", from: data)
        self.longitude = Self.readDouble("longitude", from: data)
        self.createdAt = (data["createdAt"] as? Timestamp)?.dateValue()
        self.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue()
        self.isFeaturedTopic = data["isFeaturedTopic"] as? Bool ?? false
    }

    private static func readString(_ key: String, from data: [String: Any], fallback: String = "") -> String {
        guard let value = data[key] as? String else {
            return fallback
        }

        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedValue.isEmpty ? fallback : value
    }

    private static func readOptionalString(_ key: String, from data: [String: Any]) -> String? {
        guard let value = data[key] as? String else {
            return nil
        }

        return value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : value
    }

    private static func readDouble(_ key: String, from data: [String: Any]) -> Double? {
        if let value = data[key] as? Double {
            return value
        }

        if let value = data[key] as? NSNumber {
            return value.doubleValue
        }

        if let value = data[key] as? String {
            let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmedValue.isEmpty ? nil : Double(trimmedValue)
        }

        return nil
    }

    private static func readDateString(from data: [String: Any]) -> String {
        if let createdAt = (data["createdAt"] as? Timestamp)?.dateValue() {
            return Self.dateFormatter.string(from: createdAt)
        }

        if let updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() {
            return Self.dateFormatter.string(from: updatedAt)
        }

        return ""
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()

    private static func readThemeName(from data: [String: Any]) -> String {
        if let themeName = data["themeName"] as? String,
           !themeName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return themeName
        }

        if let category = data["category"] as? String,
           !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return category
        }

        return "テーマ未設定"
    }
}

struct LifeEvent: Identifiable {
    let id = UUID()
    let year: String
    let title: String
    let description: String
}

struct LoungeProfile {
    let photoUrl: String?
    let headerImageUrl: String?
    let name: String
    let tagline: String
    let introduction: String
    let activityTheme: String

    init(
        photoUrl: String? = nil,
        headerImageUrl: String? = nil,
        name: String = "Kazty Studio",
        tagline: String = "自分の言葉で、経験と思考を届ける。",
        introduction: String = "ここにあなたの自己紹介を書きます。どんな人で、何を大切にしていて、なぜこのアプリを作ったのかを伝える場所です。",
        activityTheme: String = "日々の学び、仕事での挑戦、人生の転機、これから目指している未来を発信していきます。"
    ) {
        self.photoUrl = photoUrl
        self.headerImageUrl = headerImageUrl
        self.name = name
        self.tagline = tagline
        self.introduction = introduction
        self.activityTheme = activityTheme
    }

    init(document: DocumentSnapshot) {
        let data = document.data() ?? [:]
        self.photoUrl = data["photoUrl"] as? String
        self.headerImageUrl = data["headerImageUrl"] as? String
        self.name = data["name"] as? String ?? "Kazty Studio"
        self.tagline = data["tagline"] as? String ?? "自分の言葉で、経験と思考を届ける。"
        self.introduction = data["introduction"] as? String ?? "ここにあなたの自己紹介を書きます。どんな人で、何を大切にしていて、なぜこのアプリを作ったのかを伝える場所です。"
        self.activityTheme = data["activityTheme"] as? String ?? "日々の学び、仕事での挑戦、人生の転機、これから目指している未来を発信していきます。"
    }
}

struct TeamMember: Identifiable {
    let id: String
    let name: String
    let role: String
    let photoUrl: String?
    let profileText: String
    let relatedPostIds: [String]
    let sortOrder: Int
    let isPublished: Bool

    init(
        id: String = UUID().uuidString,
        name: String,
        role: String,
        photoUrl: String? = nil,
        profileText: String = "",
        relatedPostIds: [String] = [],
        sortOrder: Int = 1,
        isPublished: Bool = true
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.photoUrl = photoUrl
        self.profileText = profileText
        self.relatedPostIds = relatedPostIds
        self.sortOrder = sortOrder
        self.isPublished = isPublished
    }

    init?(document: QueryDocumentSnapshot) {
        let data = document.data()

        guard
            let name = data["name"] as? String,
            let role = data["role"] as? String
        else {
            return nil
        }

        self.id = document.documentID
        self.name = name
        self.role = role
        self.photoUrl = data["photoUrl"] as? String
        self.profileText = data["profileText"] as? String ?? data["bio"] as? String ?? ""
        self.relatedPostIds = data["relatedPostIds"] as? [String] ?? []
        self.sortOrder = data["sortOrder"] as? Int ?? (data["sortOrder"] as? NSNumber)?.intValue ?? 1
        self.isPublished = data["isPublished"] as? Bool ?? true
    }
}

@MainActor
final class DiaryStore: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let database = Firestore.firestore()
    private var activeFetchID: UUID?

    var latestUploadedEntry: DiaryEntry? {
        entries.max { first, second in
            first.isOlderThan(second)
        }
    }

    var featuredTopicEntry: DiaryEntry? {
        let featuredEntries = entries.filter(\.isFeaturedTopic)
        return featuredEntries.max { first, second in
            first.isOlderThan(second)
        } ?? latestUploadedEntry
    }

    func fetchEntries() async {
        guard !isLoading else {
            return
        }

        let fetchID = UUID()
        activeFetchID = fetchID
        isLoading = true
        errorMessage = nil
        startLoadingTimeout(for: fetchID)

        do {
            let snapshot = try await database
                .collection("diaryEntries")
                .whereField("isPublished", isEqualTo: true)
                .getDocuments()

            entries = snapshot.documents
                .compactMap(DiaryEntry.init(document:))
                .sorted { first, second in
                    second.isOlderThan(first)
                }
        } catch {
            errorMessage = "ジャーナルを読み込めませんでした。Firestoreのデータとルールを確認してください。"
        }

        if activeFetchID == fetchID {
            isLoading = false
        }
    }

    private func startLoadingTimeout(for fetchID: UUID) {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(8))
            guard activeFetchID == fetchID, isLoading else {
                return
            }

            isLoading = false
            errorMessage = "ジャーナルの読み込みに時間がかかっています。通信環境やFirestore設定を確認してください。"
        }
    }
}

@MainActor
final class LoungeStore: ObservableObject {
    @Published var profile = LoungeProfile()
    @Published var teamMembers: [TeamMember] = []
    @Published var errorMessage: String?

    private let database = Firestore.firestore()

    func fetchContent() async {
        errorMessage = nil

        do {
            async let profileSnapshot = database
                .collection("appContent")
                .document("profile")
                .getDocument()

            async let teamSnapshot = database
                .collection("teamMembers")
                .order(by: "sortOrder")
                .getDocuments()

            profile = LoungeProfile(document: try await profileSnapshot)
            teamMembers = try await teamSnapshot.documents
                .compactMap(TeamMember.init(document:))
                .filter(\.isPublished)
        } catch {
            errorMessage = "ラウンジ情報を読み込めませんでした。Firestoreのデータとルールを確認してください。"
        }
    }
}

private extension DiaryEntry {
    var publishedSortDate: Date {
        createdAt
            ?? updatedAt
            ?? Self.sortDateFormatter.date(from: date)
            ?? .distantPast
    }

    func isOlderThan(_ other: DiaryEntry) -> Bool {
        if publishedSortDate != other.publishedSortDate {
            return publishedSortDate < other.publishedSortDate
        }

        return id < other.id
    }

    static let sortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()
}

enum SampleData {
    static let teamMembers: [TeamMember] = [
        TeamMember(name: "Kazuto", role: "Owner", sortOrder: 1),
        TeamMember(name: "Partner", role: "Creative", sortOrder: 2),
        TeamMember(name: "Support", role: "Operation", sortOrder: 3),
        TeamMember(name: "Member", role: "Planning", sortOrder: 4),
        TeamMember(name: "Member", role: "Design", sortOrder: 5),
        TeamMember(name: "Member", role: "Media", sortOrder: 6)
    ]

    static let diaryEntries: [DiaryEntry] = [
        DiaryEntry(
            date: "2026.05.16",
            title: "ブランドアプリを作り始めた日",
            themeName: "挑戦",
            summary: "自分の考え、日々の記録、これまでの歩みを届ける場所を作ることにした。",
            body: """
            今日、自分のブランディング用のiPhoneアプリを作り始めた。

            SNSは流れが早いけれど、アプリは自分の世界観を落ち着いて見てもらえる場所にできる。日記、自分史、価値観、これからの目標を少しずつ積み重ねていきたい。

            最初から完璧を目指すのではなく、まずは小さく公開できる形を作る。読んでくれた人が、自分の考え方や歩んできた道に触れられるようにしたい。
            """
        ),
        DiaryEntry(
            date: "2026.05.15",
            title: "言葉を残すことの意味",
            themeName: "思考",
            summary: "過去の自分の考えを残すことは、未来の信頼にもつながる。",
            body: """
            日記を書くことは、単に毎日を記録することではないと思う。

            その時の迷い、決断、学びを残すことで、自分がどう変わってきたのかが見える。読む人にとっても、結果だけではなく過程が伝わる。

            これからは、自分の言葉を少しずつ積み上げていく。
            """
        ),
        DiaryEntry(
            date: "2026.05.14",
            title: "プロフィールの先にあるもの",
            themeName: "ブランディング",
            summary: "肩書きだけではなく、価値観や背景まで伝える場所を作りたい。",
            body: """
            プロフィールは名前や経歴だけでは足りない。

            どんな経験をして、何を大事にして、どこへ向かっているのか。そこまで伝わって初めて、人となりが見えてくる。

            このアプリは、自分の背景や思想を深く知ってもらうための場所にしたい。
            """
        )
    ]

    static let lifeEvents: [LifeEvent] = [
        LifeEvent(year: "学生時代", title: "好奇心の原点", description: "興味を持ったことを調べ、試し、形にする楽しさを知った時期。"),
        LifeEvent(year: "社会人初期", title: "仕事を通じた成長", description: "人との関わり、責任、継続する力の大切さを学んだ。"),
        LifeEvent(year: "転機", title: "自分の発信を考え始める", description: "経験や考えを言葉にして届けることが、自分の価値につながると感じた。"),
        LifeEvent(year: "現在", title: "ブランドアプリへの挑戦", description: "日記と自分史を通じて、信頼される個人ブランドを作り始めた。"),
        LifeEvent(year: "未来", title: "応援される存在へ", description: "読んでくれた人が前向きになれる発信を続けていきたい。")
    ]
}
