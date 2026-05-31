import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var loungeStore: LoungeStore
    @State private var selectedTab: ProfileContentTab = .history

    var body: some View {
        GeometryReader { proxy in
            let contentWidth = proxy.size.width

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("ラウンジ")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(BrandStyle.cardInk)
                        .padding(.horizontal, 16)

                    profileOverview
                        .frame(width: contentWidth, alignment: .leading)
                    profileTabs
                        .frame(width: contentWidth, alignment: .leading)
                    profileTabContent(width: contentWidth)
                }
                .frame(width: contentWidth, alignment: .leading)
                .padding(.vertical, 20)
            }
            .scrollIndicators(.hidden)
        }
        .background(BrandBackground())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var profileTabs: some View {
        HStack(spacing: 8) {
            ForEach(ProfileContentTab.allCases) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    Label(tab.title, systemImage: tab.icon)
                        .font(.caption.weight(.semibold))
                        .labelStyle(.titleAndIcon)
                        .foregroundStyle(selectedTab == tab ? BrandStyle.cardInk : BrandStyle.cardMuted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if selectedTab == tab {
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.88),
                                        Color(red: 0.950, green: 0.970, blue: 0.990).opacity(0.68)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            } else {
                                Color.white.opacity(0.22)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background(Color.white.opacity(0.24))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.38), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder
    private func profileTabContent(width: CGFloat) -> some View {
        switch selectedTab {
        case .history:
            profileHistorySection(width: width)
        case .store:
            profileStoreSection(width: width)
        case .team:
            profileTeamSection(width: width)
        case .contact:
            profileContactSection(width: width)
        }
    }

    private var profileOverview: some View {
        let profile = loungeStore.profile

        return VStack(alignment: .leading, spacing: 0) {
            ProfileHeaderImage(urlString: profile.headerImageUrl)
                .aspectRatio(3.0 / 1.0, contentMode: .fit)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 16) {
                    ProfilePhotoView(urlString: profile.photoUrl)
                        .background {
                            Circle()
                                .fill(Color.white.opacity(0.82))
                                .frame(width: 94, height: 94)
                        }
                        .overlay {
                            Circle()
                                .stroke(Color.white.opacity(0.88), lineWidth: 2)
                        }
                        .padding(.top, -30)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(profile.name)
                            .font(.system(size: 30, weight: .bold, design: .serif))
                            .foregroundStyle(BrandStyle.cardInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Text(profile.tagline)
                    .font(.headline)
                    .foregroundStyle(BrandStyle.cardMuted)
                    .fixedSize(horizontal: false, vertical: true)

                Divider()
                    .background(BrandStyle.surfaceStroke)
                    .padding(.vertical, 4)

                profileTextBlock(
                    title: "自己紹介",
                    text: profile.introduction
                )

                profileTextBlock(
                    title: "活動テーマ",
                    text: profile.activityTheme
                )
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 22)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .profileOverviewSurface()
    }

    private func profileTextBlock(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(BrandStyle.cardInk)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(BrandStyle.cardMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func profileSection(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(BrandStyle.cardInk)
            Text(text)
                .font(.body)
                .foregroundStyle(BrandStyle.cardMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brandListItem()
    }

    private func profileStoreSection(width: CGFloat) -> some View {
        let columns = Array(repeating: GridItem(.flexible(minimum: 0), spacing: 8), count: 3)

        return VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "ストア", subtitle: "ストーリーに紐づく作品")
                .padding(.horizontal, 16)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(ProfileStoreItem.samples) { item in
                    StoreGridCard(item: item)
                }
            }
            .padding(.horizontal, 0)
            .frame(width: width, alignment: .leading)
        }
        .frame(width: width, alignment: .leading)
    }

    private func profileTeamSection(width: CGFloat) -> some View {
        let columns = Array(repeating: GridItem(.flexible(minimum: 0), spacing: 8), count: 3)
        let members = loungeStore.teamMembers.isEmpty ? SampleData.teamMembers : loungeStore.teamMembers

        return VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "チーム", subtitle: "仲間たち")
                .padding(.horizontal, 16)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(members) { member in
                    NavigationLink {
                        TeamMemberDetailView(member: member)
                    } label: {
                        TeamGridCard(member: member)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 0)
            .frame(width: width, alignment: .leading)
        }
        .frame(width: width, alignment: .leading)
    }

    private func profileContactSection(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "お問い合わせ", subtitle: "相談や依頼の窓口")
                .padding(.horizontal, 16)

            ContactPanel()
                .padding(.horizontal, 16)
        }
        .frame(width: width, alignment: .leading)
    }

    private func profileHistorySection(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "ヒストリー", subtitle: "これまでの歩み")
                .padding(.horizontal, 16)

            VStack(spacing: 20) {
                ForEach(SampleData.lifeEvents) { event in
                    LifeEventRow(event: event)
                        .padding(.horizontal, 16)
                }
            }
        }
        .frame(width: width, alignment: .leading)
    }
}

private struct ProfileStoreItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String

    static let samples = [
        ProfileStoreItem(title: "Note", subtitle: "記事", icon: "doc.text.fill"),
        ProfileStoreItem(title: "Book", subtitle: "読み物", icon: "book.closed.fill"),
        ProfileStoreItem(title: "Goods", subtitle: "グッズ", icon: "sparkles"),
        ProfileStoreItem(title: "Service", subtitle: "相談", icon: "handshake.fill"),
        ProfileStoreItem(title: "Music", subtitle: "選曲", icon: "music.note"),
        ProfileStoreItem(title: "Travel", subtitle: "旅", icon: "map.fill")
    ]
}

private struct StoreGridCard: View {
    let item: ProfileStoreItem

    var body: some View {
        VStack(spacing: 9) {
            Image(systemName: item.icon)
                .font(.system(size: 23, weight: .semibold))
                .foregroundStyle(BrandStyle.accent)
                .frame(height: 38)
                .frame(maxWidth: .infinity)
                .background(BrandStyle.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(spacing: 3) {
                Text(item.title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(BrandStyle.cardInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(item.subtitle)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(BrandStyle.cardMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .frame(height: 112)
        .brandListItem()
    }
}

private struct TeamMemberDetailView: View {
    @EnvironmentObject private var diaryStore: DiaryStore
    let member: TeamMember

    private var relatedEntries: [DiaryEntry] {
        if member.relatedPostIds.isEmpty {
            return Array(diaryStore.entries.prefix(3))
        }

        return member.relatedPostIds.compactMap { id in
            diaryStore.entries.first { $0.id == id }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 18) {
                    TeamDetailPhoto(url: member.photoURL)
                        .frame(maxWidth: .infinity, alignment: .center)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(member.name)
                            .font(.system(size: 30, weight: .bold, design: .serif))
                            .foregroundStyle(BrandStyle.cardInk)
                        Text(member.role)
                            .font(.headline)
                            .foregroundStyle(BrandStyle.cardMuted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Divider()
                        .background(BrandStyle.surfaceStroke)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("プロフィール")
                            .font(.headline)
                            .foregroundStyle(BrandStyle.cardInk)
                        Text(member.displayProfileText)
                            .font(.subheadline)
                            .foregroundStyle(BrandStyle.cardMuted)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .brandListItem()

                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(title: "関連投稿", subtitle: "このメンバーに紐づくジャーナル")

                    if relatedEntries.isEmpty {
                        MessageCard(title: "関連投稿はまだありません", text: "管理画面で関連する投稿を設定すると、ここに表示できます。")
                    } else {
                        VStack(spacing: 8) {
                            ForEach(relatedEntries) { entry in
                                NavigationLink {
                                    DiaryDetailView(entry: entry)
                                } label: {
                                    DiaryListRow(entry: entry)
                                }
                                .buttonStyle(.plain)
                                .background(DiaryListRowBackground())
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 20)
        }
        .background(BrandBackground())
        .navigationTitle(member.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct TeamDetailPhoto: View {
    let url: URL?

    var body: some View {
        ZStack {
            Circle()
                .fill(BrandStyle.accent.opacity(0.13))
                .frame(width: 132, height: 132)

            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        fallbackIcon
                    case .empty:
                        ProgressView()
                            .tint(BrandStyle.accent)
                    @unknown default:
                        fallbackIcon
                    }
                }
                .frame(width: 132, height: 132)
                .clipShape(Circle())
            } else {
                fallbackIcon
            }
        }
        .overlay {
            Circle()
                .stroke(Color.white.opacity(0.75), lineWidth: 2)
        }
    }

    private var fallbackIcon: some View {
        Image(systemName: "person.fill")
            .font(.system(size: 52, weight: .semibold))
            .foregroundStyle(BrandStyle.accent)
    }
}

private struct ProfilePhotoView: View {
    let urlString: String?

    var body: some View {
        ZStack {
            Circle()
                .fill(BrandStyle.accent.opacity(0.16))
                .frame(width: 86, height: 86)

            if let url = imageUrl {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        fallbackIcon
                    case .empty:
                        ProgressView()
                            .tint(BrandStyle.accent)
                    @unknown default:
                        fallbackIcon
                    }
                }
                .frame(width: 86, height: 86)
                .clipShape(Circle())
            } else {
                fallbackIcon
            }
        }
    }

    private var imageUrl: URL? {
        guard let urlString,
              !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            return nil
        }

        return URL(string: urlString)
    }

    private var fallbackIcon: some View {
        Image(systemName: "person.crop.circle.fill")
            .font(.system(size: 62))
            .foregroundStyle(BrandStyle.accent)
    }
}

private struct ProfileHeaderImage: View {
    let urlString: String?

    var body: some View {
        ZStack {
            fallbackGradient

            if let url = imageUrl {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .opacity(0.86)
                    case .failure:
                        fallbackGradient
                    case .empty:
                        fallbackGradient
                            .overlay {
                                ProgressView()
                                    .scaleEffect(0.72)
                                    .tint(BrandStyle.accent)
                            }
                    @unknown default:
                        fallbackGradient
                    }
                }
            }

            LinearGradient(
                colors: [
                    Color.white.opacity(0.08),
                    Color.white.opacity(0.34)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .clipped()
    }

    private var imageUrl: URL? {
        guard let urlString,
              !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            return nil
        }

        return URL(string: urlString)
    }

    private var fallbackGradient: some View {
        LinearGradient(
            colors: [
                Color.white.opacity(0.72),
                Color(red: 0.900, green: 0.950, blue: 1.000).opacity(0.52),
                Color(red: 1.000, green: 0.925, blue: 0.780).opacity(0.28)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct TeamGridCard: View {
    let member: TeamMember

    var body: some View {
        VStack(spacing: 9) {
            ZStack {
                Circle()
                    .fill(BrandStyle.accent.opacity(0.13))
                    .frame(width: 48, height: 48)

                if let url = member.photoURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            teamFallbackIcon
                        case .empty:
                            ProgressView()
                                .scaleEffect(0.72)
                                .tint(BrandStyle.accent)
                        @unknown default:
                            teamFallbackIcon
                        }
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                } else {
                    teamFallbackIcon
                }
            }

            VStack(spacing: 3) {
                Text(member.name)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(BrandStyle.cardInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(member.role)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(BrandStyle.cardMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .frame(height: 112)
        .brandListItem()
    }

    private var teamFallbackIcon: some View {
        Image(systemName: "person.fill")
            .font(.system(size: 21, weight: .semibold))
            .foregroundStyle(BrandStyle.accent)
    }
}

private struct ContactPanel: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(BrandStyle.accent.opacity(0.14))
                        .frame(width: 52, height: 52)
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(BrandStyle.accent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("お問い合わせ")
                        .font(.headline)
                        .foregroundStyle(BrandStyle.cardInk)
                    Text("仕事のご相談、アプリに関する連絡はこちら")
                        .font(.caption)
                        .foregroundStyle(BrandStyle.cardMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            HStack(spacing: 8) {
                ContactChip(title: "仕事の相談", icon: "briefcase.fill")
                ContactChip(title: "アプリ", icon: "iphone")
                ContactChip(title: "その他", icon: "message.fill")
            }

            HStack(spacing: 8) {
                LegalDocumentRow(document: .terms)
                LegalDocumentRow(document: .privacy)
            }
            .padding(.top, 2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brandListItem()
    }
}

private struct ContactChip: View {
    let title: String
    let icon: String

    var body: some View {
        Label(title, systemImage: icon)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(BrandStyle.cardInk)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(BrandStyle.accent.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct LegalDocumentRow: View {
    let document: LegalDocument

    var body: some View {
        NavigationLink {
            LegalDocumentView(document: document)
        } label: {
            HStack(spacing: 7) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(BrandStyle.accent.opacity(0.08))
                        .frame(width: 24, height: 24)
                    Image(systemName: document.icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(BrandStyle.accent)
                }

                Text(document.title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(BrandStyle.cardMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Spacer(minLength: 2)

                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(BrandStyle.cardMuted.opacity(0.55))
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

private struct LegalDocumentView: View {
    let document: LegalDocument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(document.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(BrandStyle.cardInk)
                    Text("最終更新日: 2026年5月30日")
                        .font(.caption)
                        .foregroundStyle(BrandStyle.cardMuted)
                }

                ForEach(document.sections) { section in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(section.title)
                            .font(.headline)
                            .foregroundStyle(BrandStyle.cardInk)
                        Text(section.body)
                            .font(.subheadline)
                            .foregroundStyle(BrandStyle.cardMuted)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .brandListItem()
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .background(BrandBackground())
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private enum LegalDocument {
    case terms
    case privacy

    var title: String {
        switch self {
        case .terms:
            "利用規約"
        case .privacy:
            "プライバシーポリシー"
        }
    }

    var summary: String {
        switch self {
        case .terms:
            "アプリ利用時の基本ルール"
        case .privacy:
            "個人情報とデータの取り扱い"
        }
    }

    var icon: String {
        switch self {
        case .terms:
            "doc.text.fill"
        case .privacy:
            "lock.shield.fill"
        }
    }

    var sections: [LegalSection] {
        switch self {
        case .terms:
            [
                LegalSection(title: "第1条 適用", body: "本規約は、本アプリの利用条件を定めるものです。利用者は、本アプリを利用することで本規約に同意したものとみなされます。"),
                LegalSection(title: "第2条 コンテンツ", body: "本アプリに掲載される文章、画像、動画、音楽埋め込み等のコンテンツは、運営者または正当な権利者に帰属します。無断転載、複製、再配布はお控えください。"),
                LegalSection(title: "第3条 禁止事項", body: "法令または公序良俗に反する行為、本アプリの運営を妨げる行為、第三者の権利を侵害する行為、その他運営者が不適切と判断する行為を禁止します。"),
                LegalSection(title: "第4条 免責事項", body: "本アプリの内容は可能な限り正確な情報提供に努めますが、完全性や有用性を保証するものではありません。利用により生じた損害について、運営者は法令上必要な範囲を除き責任を負いません。"),
                LegalSection(title: "第5条 変更", body: "運営者は、必要に応じて本規約を変更できるものとします。変更後の内容は、本アプリ内で表示した時点から効力を生じます。")
            ]
        case .privacy:
            [
                LegalSection(title: "1. 取得する情報", body: "本アプリでは、利用状況の改善やお問い合わせ対応のため、必要な範囲で端末情報、閲覧情報、お問い合わせ内容などを取得する場合があります。"),
                LegalSection(title: "2. 利用目的", body: "取得した情報は、本アプリの提供、品質改善、不具合対応、お問い合わせへの返信、重要なお知らせの表示のために利用します。"),
                LegalSection(title: "3. 第三者提供", body: "法令に基づく場合を除き、利用者本人の同意なく個人情報を第三者へ提供することはありません。"),
                LegalSection(title: "4. 外部サービス", body: "本アプリでは、Firebase、YouTube、Apple Musicなどの外部サービスを利用する場合があります。各サービスにおける情報の取り扱いは、それぞれのプライバシーポリシーをご確認ください。"),
                LegalSection(title: "5. お問い合わせ", body: "個人情報の取り扱いに関するご相談やご質問は、アプリ内のお問い合わせ窓口からご連絡ください。")
            ]
        }
    }
}

private struct LegalSection: Identifiable {
    let id = UUID()
    let title: String
    let body: String
}

private enum ProfileContentTab: CaseIterable, Identifiable {
    case history
    case store
    case team
    case contact

    var id: Self { self }

    var title: String {
        switch self {
        case .history:
            "ヒストリー"
        case .store:
            "ストア"
        case .team:
            "チーム"
        case .contact:
            "お問い合わせ"
        }
    }

    var icon: String {
        switch self {
        case .history:
            "clock.arrow.circlepath"
        case .store:
            "bag.fill"
        case .team:
            "person.3.fill"
        case .contact:
            "envelope.fill"
        }
    }
}

private extension TeamMember {
    var photoURL: URL? {
        guard let photoUrl,
              !photoUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            return nil
        }

        return URL(string: photoUrl)
    }

    var displayProfileText: String {
        let trimmedText = profileText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedText.isEmpty {
            return trimmedText
        }

        return "\(name)は、\(role)としてこのラウンジに関わっています。日々の活動や発信を支えながら、アプリを訪れた人にとって心地よく、信頼できる場所づくりを担うメンバーです。"
    }
}

private struct ProfileOverviewSurfaceStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background { BrandSurfaceGradient() }
            .foregroundStyle(BrandStyle.cardInk)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.72), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private extension View {
    func profileOverviewSurface() -> some View {
        modifier(ProfileOverviewSurfaceStyle())
    }
}
