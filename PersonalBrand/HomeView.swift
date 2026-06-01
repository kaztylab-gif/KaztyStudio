import MapKit
import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var diaryStore: DiaryStore

    private var contentWidth: CGFloat {
        UIScreen.main.bounds.width
    }

    private var mapPins: [DiaryMapPin] {
        DiaryMapPin.pins(from: diaryStore.entries)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                homeHeader
                    .frame(width: contentWidth, alignment: .leading)
                hero
                    .padding(.bottom, 6)
                travelMap
                    .frame(width: contentWidth, alignment: .leading)
                    .padding(.bottom, 8)
                latestDiary
                    .frame(width: contentWidth, alignment: .leading)
                    .padding(.bottom, 8)
                values
                    .frame(width: contentWidth, alignment: .leading)
            }
            .frame(width: contentWidth, alignment: .leading)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .background(BrandBackground())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var homeHeader: some View {
        HStack {
            Text("Kazty Studio")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(BrandStyle.ink)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 2)
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            Image("FirstView")
                .resizable()
                .scaledToFill()
                .frame(width: contentWidth, height: 300)
                .clipped()

            LinearGradient(
                colors: [
                    .black.opacity(0.05),
                    .black.opacity(0.26),
                    .black.opacity(0.62)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: contentWidth, height: 300)

            VStack(alignment: .leading, spacing: 10) {
                Text("Kazty Studio")
                    .font(.system(size: 38, weight: .bold, design: .serif))
                    .foregroundStyle(.white)

                Text("日々の思考とこれまでの歩みを、静かに積み重ねていく。伝えたいことがここにある。")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.86))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(22)
            .frame(width: contentWidth, alignment: .leading)
        }
        .frame(width: contentWidth, height: 300, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(BrandStyle.surfaceStroke, lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var travelMap: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "一緒に旅をしよう", subtitle: "訪れた場所から、記憶と記事をたどる")
                .padding(.horizontal, 16)

            NavigationLink {
                TravelMapView()
            } label: {
                TravelMapPreviewCard(pins: mapPins)
            }
            .buttonStyle(.plain)
        }
    }

    private var latestDiary: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "最新のトピック", subtitle: "直近に投稿した記事を読む")
                .padding(.horizontal, 16)

            if let entry = diaryStore.featuredTopicEntry {
                NavigationLink {
                    DiaryDetailView(entry: entry)
                } label: {
                    DiaryCard(entry: entry)
                }
                .buttonStyle(.plain)
            } else if let errorMessage = diaryStore.errorMessage {
                MessageCard(title: "読み込みエラー", text: errorMessage)
            } else if diaryStore.isLoading {
                MessageCard(title: "トピックを準備中", text: "記事を読み込んでいます。表示されない場合は、管理画面で公開済みの記事を確認してください。")
            } else {
                MessageCard(title: "ジャーナルがありません", text: "Firestoreの diaryEntries に公開済みのジャーナル記事を追加してください。")
            }
        }
    }

    private var values: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "大切にしていること", subtitle: "このアプリで伝えたい軸")
                .padding(.horizontal, 16)

            VStack(spacing: 8) {
                ValueRow(icon: "sparkles", title: "過程を見せる", text: "結果だけでなく、悩みや学びも言葉にする。")
                ValueRow(icon: "hand.raised.fill", title: "信頼を積み重ねる", text: "発信の一貫性で、人柄と価値観を伝える。")
                ValueRow(icon: "arrow.up.right", title: "未来へつなげる", text: "読んだ人が前向きになれる記録を残す。")
            }
        }
    }
}

struct TravelMapPreviewCard: View {
    let pins: [DiaryMapPin]

    private var cameraPosition: MapCameraPosition {
        MapCameraPosition.region(TravelMapRegionBuilder.region(for: pins))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottomLeading) {
                if pins.isEmpty {
                    MapPlaceholder()
                        .frame(height: 190)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    Map(initialPosition: cameraPosition) {
                        ForEach(pins) { pin in
                            Marker(pin.entry.locationLabel, coordinate: pin.coordinate)
                                .tint(BrandStyle.accent)
                        }
                    }
                    .allowsHitTesting(false)
                    .frame(height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                if pins.isEmpty {
                    Text("訪れた場所を登録すると、ここに旅の地図が表示されます。")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.black.opacity(0.35))
                }
            }

            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "map.fill")
                    .font(.title3)
                    .foregroundStyle(BrandStyle.warm)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 3) {
                    Text(pins.isEmpty ? "旅の記録を準備中" : "\(pins.count)カ所の記録")
                        .font(.headline)
                        .foregroundStyle(BrandStyle.cardInk)
                    Text("タップして地図を開く")
                        .font(.subheadline)
                        .foregroundStyle(BrandStyle.cardMuted)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundStyle(BrandStyle.cardMuted)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brandListItem()
    }
}

struct MapPlaceholder: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.72, green: 0.82, blue: 0.88),
                    Color(red: 0.50, green: 0.64, blue: 0.76)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "map")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.white.opacity(0.72))
        }
    }
}

struct TravelMapView: View {
    @EnvironmentObject private var diaryStore: DiaryStore
    @State private var selectedPinID: String?
    @State private var cameraPosition: MapCameraPosition = .region(TravelMapRegionBuilder.defaultRegion)

    private var pins: [DiaryMapPin] {
        DiaryMapPin.pins(from: diaryStore.entries)
    }

    private var selectedPin: DiaryMapPin? {
        pins.first { $0.id == selectedPinID }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $cameraPosition, selection: $selectedPinID) {
                ForEach(pins) { pin in
                    Marker(pin.entry.locationLabel, coordinate: pin.coordinate)
                        .tint(BrandStyle.accent)
                        .tag(pin.id)
                }
            }
            .mapControls {
                MapCompass()
                MapScaleView()
            }
            .ignoresSafeArea(edges: .bottom)

            if let selectedPin {
                TravelMapArticleCard(pin: selectedPin)
                    .padding(16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if pins.isEmpty {
                MessageCard(title: "旅の記録がありません", text: "管理画面で緯度・経度を入力した記事が、ここにピン表示されます。")
                    .padding(16)
            }
        }
        .navigationTitle("一緒に旅をしよう")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            cameraPosition = .region(TravelMapRegionBuilder.region(for: pins))
        }
    }
}

struct TravelMapArticleCard: View {
    let pin: DiaryMapPin

    var body: some View {
        NavigationLink {
            DiaryDetailView(entry: pin.entry)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.title2)
                        .foregroundStyle(BrandStyle.warm)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(pin.entry.locationLabel)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(BrandStyle.cardMuted)

                        Text(pin.entry.title)
                            .font(.headline)
                            .foregroundStyle(BrandStyle.cardInk)
                            .lineLimit(2)

                        if let address = pin.entry.locationAddress,
                           !address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text(address)
                                .font(.caption)
                                .foregroundStyle(BrandStyle.cardMuted)
                                .lineLimit(1)
                        }
                    }

                    Spacer()
                }

                Text(pin.entry.summary)
                    .font(.subheadline)
                    .foregroundStyle(BrandStyle.cardMuted)
                    .lineLimit(2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .brandCard()
        }
        .buttonStyle(.plain)
    }
}

struct DiaryMapPin: Identifiable {
    let id: String
    let entry: DiaryEntry
    let coordinate: CLLocationCoordinate2D

    static func pins(from entries: [DiaryEntry]) -> [DiaryMapPin] {
        entries.compactMap { entry in
            guard let coordinate = entry.locationCoordinate else {
                return nil
            }

            return DiaryMapPin(id: entry.id, entry: entry, coordinate: coordinate)
        }
    }
}

enum TravelMapRegionBuilder {
    static let defaultRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.6812, longitude: 139.7671),
        span: MKCoordinateSpan(latitudeDelta: 1.4, longitudeDelta: 1.4)
    )

    static func region(for pins: [DiaryMapPin]) -> MKCoordinateRegion {
        guard !pins.isEmpty else {
            return defaultRegion
        }

        guard pins.count > 1 else {
            return MKCoordinateRegion(
                center: pins[0].coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
            )
        }

        let latitudes = pins.map(\.coordinate.latitude)
        let longitudes = pins.map(\.coordinate.longitude)

        guard
            let minLatitude = latitudes.min(),
            let maxLatitude = latitudes.max(),
            let minLongitude = longitudes.min(),
            let maxLongitude = longitudes.max()
        else {
            return defaultRegion
        }

        let latitudeDelta = max((maxLatitude - minLatitude) * 1.7, 0.08)
        let longitudeDelta = max((maxLongitude - minLongitude) * 1.7, 0.08)

        return MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: (minLatitude + maxLatitude) / 2,
                longitude: (minLongitude + maxLongitude) / 2
            ),
            span: MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: longitudeDelta)
        )
    }
}

struct LoadingCard: View {
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(BrandStyle.accent)
            Text(text)
                .font(.body)
                .foregroundStyle(BrandStyle.cardMuted)
            Spacer()
        }
        .padding(18)
        .brandListItem()
    }
}

struct MessageCard: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(BrandStyle.cardInk)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(BrandStyle.cardMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .brandListItem()
    }
}

struct ValueRow: View {
    let icon: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(BrandStyle.warm)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(BrandStyle.cardInk)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(BrandStyle.cardMuted)
            }
            Spacer()
        }
        .padding(16)
        .brandListItem()
    }
}
