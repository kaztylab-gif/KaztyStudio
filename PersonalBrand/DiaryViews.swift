import SwiftUI
import UIKit
import WebKit

struct DiaryListView: View {
    @EnvironmentObject private var diaryStore: DiaryStore
    @State private var selectedFilter: DiaryFilter = .all

    private var themes: [String] {
        Array(Set(diaryStore.entries.map(\.themeName)))
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .sorted { $0.localizedCompare($1) == .orderedAscending }
    }

    private var archiveMonths: [String] {
        Array(Set(diaryStore.entries.compactMap(\.archiveMonth)))
            .sorted(by: >)
    }

    private var filteredEntries: [DiaryEntry] {
        switch selectedFilter {
        case .all:
            return diaryStore.entries
        case .theme(let themeName):
            return diaryStore.entries.filter { $0.themeName == themeName }
        case .month(let month):
            return diaryStore.entries.filter { $0.archiveMonth == month }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ジャーナル")
                .font(.title2.weight(.semibold))
                .foregroundStyle(BrandStyle.cardInk)
                .padding(.horizontal, 20)
                .padding(.top, 12)

            Group {
                if diaryStore.isLoading {
                    LoadingCard(text: "ジャーナルを読み込み中")
                        .padding(.horizontal, 20)
                        .frame(maxHeight: .infinity, alignment: .top)
                } else if let errorMessage = diaryStore.errorMessage {
                    MessageCard(title: "読み込みエラー", text: errorMessage)
                        .padding(.horizontal, 20)
                        .frame(maxHeight: .infinity, alignment: .top)
                } else if diaryStore.entries.isEmpty {
                    MessageCard(title: "ジャーナルがありません", text: "Firestoreの diaryEntries に公開済みのジャーナル記事を追加してください。")
                        .padding(.horizontal, 20)
                        .frame(maxHeight: .infinity, alignment: .top)
                } else {
                    VStack(spacing: 12) {
                        DiaryFilterHeader(
                            selectedFilter: $selectedFilter,
                            themes: themes,
                            archiveMonths: archiveMonths
                        )
                        .padding(.horizontal, 20)

                        if filteredEntries.isEmpty {
                            MessageCard(title: "記事がありません", text: "選択した条件に合うジャーナルはまだありません。")
                                .padding(.horizontal, 20)
                                .frame(maxHeight: .infinity, alignment: .top)
                        } else {
                            List {
                                ForEach(filteredEntries) { entry in
                                    NavigationLink {
                                        DiaryDetailView(entry: entry)
                                    } label: {
                                        DiaryListRow(entry: entry)
                                    }
                                    .listRowBackground(DiaryListRowBackground())
                                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                                    .listRowSeparator(.hidden)
                                }
                            }
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .listStyle(.plain)
                        }
                    }
                }
            }
        }
        .background(BrandBackground())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: diaryStore.entries.count) { _, _ in
            normalizeFilter()
        }
        .refreshable {
            await diaryStore.fetchEntries()
        }
    }

    private func normalizeFilter() {
        switch selectedFilter {
        case .all:
            break
        case .theme(let themeName):
            if !themes.contains(themeName) {
                selectedFilter = .all
            }
        case .month(let month):
            if !archiveMonths.contains(month) {
                selectedFilter = .all
            }
        }
    }
}

enum DiaryFilter: Hashable {
    case all
    case theme(String)
    case month(String)

    var selectedTopTab: DiaryTopTab {
        switch self {
        case .all:
            return .all
        case .theme:
            return .theme
        case .month:
            return .month
        }
    }
}

enum DiaryTopTab: String, CaseIterable, Identifiable {
    case all = "記事一覧"
    case theme = "テーマ"
    case month = "投稿年月"

    var id: String { rawValue }
}

struct DiaryFilterHeader: View {
    @Binding var selectedFilter: DiaryFilter
    let themes: [String]
    let archiveMonths: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach(DiaryTopTab.allCases) { tab in
                    Button {
                        select(tab)
                    } label: {
                        Text(tab.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selectedFilter.selectedTopTab == tab ? BrandStyle.cardInk : BrandStyle.cardMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.86)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background {
                                Capsule()
                                    .fill(selectedFilter.selectedTopTab == tab ? BrandStyle.accent.opacity(0.64) : .white.opacity(0.34))
                            }
                            .overlay {
                                Capsule()
                                    .stroke(BrandStyle.surfaceStroke.opacity(selectedFilter.selectedTopTab == tab ? 0.0 : 0.60), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }

            switch selectedFilter.selectedTopTab {
            case .all:
                EmptyView()
            case .theme:
                DiaryFilterChipScroller(
                    options: themes,
                    emptyText: "テーマがまだありません",
                    selectedOption: selectedTheme,
                    onSelect: { selectedFilter = .theme($0) }
                )
            case .month:
                DiaryFilterChipScroller(
                    options: archiveMonths,
                    emptyText: "投稿年月がまだありません",
                    selectedOption: selectedMonth,
                    onSelect: { selectedFilter = .month($0) }
                )
            }
        }
    }

    private var selectedTheme: String? {
        if case .theme(let themeName) = selectedFilter {
            return themeName
        }
        return themes.first
    }

    private var selectedMonth: String? {
        if case .month(let month) = selectedFilter {
            return month
        }
        return archiveMonths.first
    }

    private func select(_ tab: DiaryTopTab) {
        switch tab {
        case .all:
            selectedFilter = .all
        case .theme:
            if case .theme = selectedFilter {
                return
            }
            if let firstTheme = themes.first {
                selectedFilter = .theme(firstTheme)
            }
        case .month:
            if case .month = selectedFilter {
                return
            }
            if let firstMonth = archiveMonths.first {
                selectedFilter = .month(firstMonth)
            }
        }
    }
}

struct DiaryFilterChipScroller: View {
    let options: [String]
    let emptyText: String
    let selectedOption: String?
    let onSelect: (String) -> Void

    var body: some View {
        if options.isEmpty {
            Text(emptyText)
                .font(.caption.weight(.medium))
                .foregroundStyle(BrandStyle.cardMuted)
                .padding(.vertical, 4)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(options, id: \.self) { option in
                        Button {
                            onSelect(option)
                        } label: {
                            Text(option)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(selectedOption == option ? BrandStyle.cardInk : BrandStyle.cardMuted)
                                .lineLimit(1)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background {
                                    Capsule()
                                        .fill(selectedOption == option ? .white.opacity(0.74) : .white.opacity(0.30))
                                }
                                .overlay {
                                    Capsule()
                                        .stroke(BrandStyle.surfaceStroke.opacity(0.58), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

struct DiaryListRowBackground: View {
    var body: some View {
        BrandSurfaceGradient()
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(BrandStyle.surfaceStroke.opacity(0.20))
                .frame(height: 0.6)
        }
    }
}

struct DiaryListRow: View {
    let entry: DiaryEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if entry.hasCoverImage {
                DiaryCoverImage(urlString: entry.coverImageUrl, cornerRadius: 12)
                    .frame(width: 96)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(entry.date)
                        .font(.caption)
                        .foregroundStyle(BrandStyle.cardMuted)
                    Spacer()
                    TagView(text: entry.themeName)
                }

                Text(entry.title)
                    .font(.headline)
                    .foregroundStyle(BrandStyle.cardInk)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(entry.summary)
                    .font(.subheadline)
                    .foregroundStyle(BrandStyle.cardMuted)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

struct DiaryCard: View {
    let entry: DiaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DiaryCoverImage(urlString: entry.coverImageUrl, cornerRadius: 14)

            HStack {
                Text(entry.date)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(BrandStyle.cardMuted)
                Spacer()
                TagView(text: entry.themeName)
            }

            Text(entry.title)
                .font(.title3.weight(.bold))
                .foregroundStyle(BrandStyle.cardInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(entry.summary)
                .font(.body)
                .foregroundStyle(BrandStyle.cardMuted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brandListItem()
    }
}

struct DiaryDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let entry: DiaryEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                TagView(text: entry.themeName)

                DiaryCoverImage(urlString: entry.coverImageUrl, cornerRadius: 14)

                Text(entry.title)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(BrandStyle.cardInk)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(entry.date)
                    .font(.subheadline)
                    .foregroundStyle(BrandStyle.cardMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)

                YouTubeEmbedView(urlString: entry.youtubeUrl)

                AppleMusicEmbedView(urlString: entry.appleMusicUrl)

                DiaryBodyContentView(textBody: entry.body, imageUrls: entry.bodyImageUrls)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(BrandBackground())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundStyle(BrandStyle.accent)
                }
                .accessibilityLabel("戻る")
            }
        }
        .enableSwipeBack()
    }
}

private extension View {
    func enableSwipeBack() -> some View {
        background(SwipeBackGestureEnabler())
    }
}

private struct SwipeBackGestureEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        SwipeBackGestureViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

private final class SwipeBackGestureViewController: UIViewController, UIGestureRecognizerDelegate {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        navigationController?.viewControllers.count ?? 0 > 1
    }
}

struct AppleMusicEmbedView: View {
    let urlString: String?

    var body: some View {
        if let embedURL = AppleMusicEmbedURLBuilder.embedURL(from: urlString) {
            AppleMusicWebView(embedURL: embedURL)
                .frame(maxWidth: .infinity)
                .frame(height: 175)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(BrandStyle.accent.opacity(0.10), lineWidth: 1)
                }
        }
    }
}

struct AppleMusicWebView: UIViewRepresentable {
    let embedURL: URL

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .clear
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.loadedURL != embedURL else {
            return
        }

        context.coordinator.loadedURL = embedURL
        let urlString = embedURL.absoluteString

        let html = """
        <!doctype html>
        <html>
          <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
              html, body {
                background: transparent;
                height: 100%;
                margin: 0;
                overflow: hidden;
                padding: 0;
                width: 100%;
              }

              iframe {
                background: transparent;
                border: 0;
                display: block;
                height: 100%;
                overflow: hidden;
                width: 100%;
              }
            </style>
          </head>
          <body>
            <iframe
              src="\(urlString)"
              allow="autoplay *; encrypted-media *;"
              sandbox="allow-forms allow-popups allow-same-origin allow-scripts allow-storage-access-by-user-activation allow-top-navigation-by-user-activation">
            </iframe>
          </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: URL(string: "https://embed.music.apple.com"))
    }

    final class Coordinator {
        var loadedURL: URL?
    }
}

enum AppleMusicEmbedURLBuilder {
    static func embedURL(from urlString: String?) -> URL? {
        guard
            let rawValue = urlString?.trimmingCharacters(in: .whitespacesAndNewlines),
            !rawValue.isEmpty
        else {
            return nil
        }

        let iframeSource = extractIframeSource(from: rawValue)
        let candidate = iframeSource ?? rawValue

        guard var components = URLComponents(string: candidate),
              let host = components.host?.lowercased()
        else {
            return nil
        }

        if host == "embed.music.apple.com" {
            return components.url
        }

        if host == "music.apple.com" || host.hasSuffix(".music.apple.com") {
            components.scheme = "https"
            components.host = "embed.music.apple.com"
            return components.url
        }

        return nil
    }

    private static func extractIframeSource(from value: String) -> String? {
        guard let range = value.range(of: #"src=["']([^"']+)["']"#, options: .regularExpression) else {
            return nil
        }

        let matched = String(value[range])
        return matched
            .replacingOccurrences(of: #"src=""#, with: "")
            .replacingOccurrences(of: #"src='"#, with: "")
            .dropLast()
            .description
    }
}

struct YouTubeEmbedView: View {
    let urlString: String?

    var body: some View {
        if let videoID = YouTubeVideoIDParser.videoID(from: urlString) {
            YouTubeWebView(videoID: videoID)
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(BrandStyle.accent.opacity(0.10), lineWidth: 1)
                }
        }
    }
}

struct YouTubeWebView: UIViewRepresentable {
    let videoID: String
    private let embedOrigin = "https://myapp-project-68f32.firebaseapp.com"

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .clear
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.loadedVideoID != videoID else {
            return
        }

        context.coordinator.loadedVideoID = videoID
        let encodedOrigin = embedOrigin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? embedOrigin

        let html = """
        <!doctype html>
        <html>
          <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <meta name="referrer" content="strict-origin-when-cross-origin">
            <style>
              html, body {
                background: transparent;
                height: 100%;
                margin: 0;
                overflow: hidden;
                padding: 0;
                width: 100%;
              }

              iframe {
                border: 0;
                display: block;
                height: 100%;
                width: 100%;
              }
            </style>
          </head>
          <body>
            <iframe
              src="https://www.youtube.com/embed/\(videoID)?playsinline=1&amp;rel=0&amp;modestbranding=1&amp;origin=\(encodedOrigin)"
              title="YouTube video player"
              allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
              allowfullscreen
              referrerpolicy="strict-origin-when-cross-origin">
            </iframe>
          </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: URL(string: embedOrigin))
    }

    final class Coordinator {
        var loadedVideoID: String?
    }
}

enum YouTubeVideoIDParser {
    static func videoID(from urlString: String?) -> String? {
        guard
            let rawValue = urlString?.trimmingCharacters(in: .whitespacesAndNewlines),
            !rawValue.isEmpty
        else {
            return nil
        }

        if rawValue.count == 11, rawValue.range(of: #"^[A-Za-z0-9_-]{11}$"#, options: .regularExpression) != nil {
            return rawValue
        }

        guard let components = URLComponents(string: rawValue),
              let host = components.host?.lowercased()
        else {
            return nil
        }

        if host.contains("youtu.be") {
            return components.path
                .split(separator: "/")
                .first
                .map(String.init)
        }

        if let videoID = components.queryItems?.first(where: { $0.name == "v" })?.value {
            return videoID
        }

        let pathParts = components.path.split(separator: "/").map(String.init)
        if let embedIndex = pathParts.firstIndex(where: { $0 == "embed" || $0 == "shorts" }),
           pathParts.indices.contains(embedIndex + 1) {
            return pathParts[embedIndex + 1]
        }

        return nil
    }
}

struct DiaryCoverImage: View {
    let urlString: String?
    let cornerRadius: CGFloat

    var body: some View {
        if let urlString,
           let url = URL(string: urlString),
           !urlString.isEmpty {
            ZStack {
                Color.clear

                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        placeholder
                            .overlay {
                                ProgressView()
                                    .tint(BrandStyle.accent)
                            }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    case .failure:
                        placeholder
                            .overlay {
                                Image(systemName: "photo")
                                    .font(.title2)
                                    .foregroundStyle(BrandStyle.muted)
                            }
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(16.0 / 9.0, contentMode: .fit)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(BrandStyle.accent.opacity(0.10))
    }
}

struct DiaryBodyContentView: View {
    let textBody: String
    let imageUrls: [String]

    private var contentBlocks: [DiaryContentBlock] {
        DiaryContentParser.blocks(from: textBody, imageUrls: imageUrls)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(contentBlocks) { block in
                switch block.kind {
                case .text(let text):
                    Text(text)
                        .font(.body)
                        .lineSpacing(7)
                        .foregroundStyle(BrandStyle.cardInk)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                case .image(let urlString):
                    DiaryBodyImage(urlString: urlString)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DiaryBodyImage: View {
    let urlString: String

    var body: some View {
        if let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    placeholder
                        .overlay {
                            ProgressView()
                                .tint(BrandStyle.accent)
                        }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                case .failure:
                    placeholder
                        .overlay {
                            Image(systemName: "photo")
                                .font(.title2)
                                .foregroundStyle(BrandStyle.muted)
                        }
                @unknown default:
                    EmptyView()
                }
            }
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(BrandStyle.accent.opacity(0.10))
            .frame(height: 220)
    }
}

struct DiaryContentBlock: Identifiable {
    let id = UUID()
    let kind: Kind

    enum Kind {
        case text(String)
        case image(String)
    }
}

enum DiaryContentParser {
    static func blocks(from body: String, imageUrls: [String]) -> [DiaryContentBlock] {
        var blocks: [DiaryContentBlock] = []
        var usedImageIndexes = Set<Int>()
        var pendingText: [String] = []

        func flushText() {
            let text = pendingText.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty {
                blocks.append(DiaryContentBlock(kind: .text(text)))
            }
            pendingText.removeAll()
        }

        for line in body.components(separatedBy: .newlines) {
            if let imageIndex = imagePlaceholderIndex(from: line),
               imageUrls.indices.contains(imageIndex) {
                flushText()
                blocks.append(DiaryContentBlock(kind: .image(imageUrls[imageIndex])))
                usedImageIndexes.insert(imageIndex)
            } else {
                pendingText.append(line)
            }
        }

        flushText()

        for (index, imageUrl) in imageUrls.enumerated() where !usedImageIndexes.contains(index) {
            blocks.append(DiaryContentBlock(kind: .image(imageUrl)))
        }

        return blocks
    }

    private static func imagePlaceholderIndex(from line: String) -> Int? {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        let patterns = [
            #"^\{\{image([0-9]+)\}\}$"#,
            #"^\[image:([0-9]+)\]$"#
        ]

        for pattern in patterns {
            guard let range = trimmed.range(of: pattern, options: .regularExpression) else {
                continue
            }

            let matched = String(trimmed[range])
            let digits = matched.filter(\.isNumber)
            if let number = Int(digits), number > 0 {
                return number - 1
            }
        }

        return nil
    }
}

private extension DiaryEntry {
    var archiveMonth: String? {
        let trimmedDate = date.trimmingCharacters(in: .whitespacesAndNewlines)
        let separators = CharacterSet(charactersIn: ".-/年")
        let parts = trimmedDate
            .components(separatedBy: separators)
            .filter { !$0.isEmpty }

        guard parts.count >= 2 else {
            return nil
        }

        let year = parts[0]
        let month = parts[1].count == 1 ? "0\(parts[1])" : parts[1]

        guard year.count == 4, month.count == 2 else {
            return nil
        }

        return "\(year).\(month)"
    }
}
