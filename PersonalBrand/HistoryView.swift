import SwiftUI

struct HistoryView: View {
    var body: some View {
        ScrollView {
            HistoryTimelineSection()
            .padding(20)
        }
        .background(BrandBackground())
        .navigationTitle("自分史")
    }
}

struct HistoryTimelineSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionTitle(title: "自分史", subtitle: "これまでの歩みを時系列で伝える")

            ForEach(SampleData.lifeEvents) { event in
                LifeEventRow(event: event)
            }
        }
    }
}

struct LifeEventRow: View {
    let event: LifeEvent

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 8) {
                Circle()
                    .fill(BrandStyle.accent)
                    .frame(width: 14, height: 14)
                Rectangle()
                    .fill(BrandStyle.accent.opacity(0.18))
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(event.year)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(BrandStyle.accent)
                Text(event.title)
                    .font(.headline)
                    .foregroundStyle(BrandStyle.cardInk)
                Text(event.description)
                    .font(.subheadline)
                    .foregroundStyle(BrandStyle.cardMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .brandCard()
        }
    }
}
