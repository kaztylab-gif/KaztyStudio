import SwiftUI

enum BrandStyle {
    static let background = Color(red: 0.965, green: 0.976, blue: 0.960)
    static let ink = Color(red: 0.020, green: 0.115, blue: 0.230)
    static let muted = Color(red: 0.020, green: 0.115, blue: 0.230).opacity(0.66)
    static let accent = Color(red: 0.820, green: 0.690, blue: 0.220)
    static let warm = Color(red: 0.820, green: 0.690, blue: 0.220)
    static let surface = Color(red: 0.960, green: 0.980, blue: 1.000).opacity(0.46)
    static let surfaceStroke = Color(red: 0.450, green: 0.560, blue: 0.680).opacity(0.24)
    static let cardInk = Color(red: 0.020, green: 0.115, blue: 0.230)
    static let cardMuted = Color(red: 0.020, green: 0.115, blue: 0.230).opacity(0.72)
    static let deepNavy = Color(red: 0.086, green: 0.318, blue: 0.565)
    static let luxuryBlue = Color(red: 0.115, green: 0.420, blue: 0.700)
    static let beige = Color(red: 0.984, green: 0.910, blue: 0.816)
}

struct BrandBackground: View {
    var body: some View {
        ZStack {
            BrandStyle.background

            LinearGradient(
                colors: [
                    Color(red: 1.000, green: 0.902, blue: 0.310).opacity(0.58),
                    .clear,
                    .clear
                ],
                startPoint: .topLeading,
                endPoint: .center
            )

            LinearGradient(
                colors: [
                    Color(red: 0.680, green: 0.920, blue: 0.520).opacity(0.48),
                    .clear,
                    .clear
                ],
                startPoint: .topTrailing,
                endPoint: .center
            )

            LinearGradient(
                colors: [
                    Color(red: 0.610, green: 0.900, blue: 0.940).opacity(0.42),
                    .clear,
                    .clear
                ],
                startPoint: .bottomLeading,
                endPoint: .center
            )

            LinearGradient(
                colors: [
                    Color(red: 1.000, green: 0.520, blue: 0.760).opacity(0.42),
                    Color(red: 1.000, green: 0.720, blue: 0.660).opacity(0.20),
                    .clear
                ],
                startPoint: .bottomTrailing,
                endPoint: .center
            )

            RadialGradient(
                colors: [
                    Color.white.opacity(0.86),
                    Color.white.opacity(0.38),
                    .clear
                ],
                center: .center,
                startRadius: 40,
                endRadius: 340
            )
        }
        .ignoresSafeArea()
    }
}

struct AbstractTreeAccent: View {
    private let accent = Color(red: 0.820, green: 0.690, blue: 0.220)

    var body: some View {
        ZStack {
            TreeCanopyShape()
                .fill(
                    RadialGradient(
                        colors: [
                            accent.opacity(0.20),
                            accent.opacity(0.10),
                            accent.opacity(0.03)
                        ],
                        center: .topTrailing,
                        startRadius: 8,
                        endRadius: 220
                    )
                )
                .blur(radius: 1)

            ForEach(TreeLeaf.allCases) { leaf in
                Ellipse()
                    .fill(accent.opacity(leaf.opacity))
                    .frame(width: leaf.width, height: leaf.height)
                    .rotationEffect(.degrees(leaf.rotation))
                    .position(
                        x: leaf.x,
                        y: leaf.y
                    )
            }

            TreeTrunkShape()
                .fill(accent.opacity(0.16))
                .blur(radius: 0.4)

            TreeBranchShape()
                .stroke(
                    accent.opacity(0.25),
                    style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round)
                )

            TreeBranchShape()
                .stroke(
                    accent.opacity(0.08),
                    style: StrokeStyle(lineWidth: 22, lineCap: .round, lineJoin: .round)
                )
                .blur(radius: 2)
        }
        .blendMode(.screen)
        .allowsHitTesting(false)
    }
}

struct TreeLeaf: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
    let rotation: Double
    let opacity: Double

    static let allCases: [TreeLeaf] = [
        TreeLeaf(id: 1, x: 42, y: 64, width: 62, height: 24, rotation: -18, opacity: 0.13),
        TreeLeaf(id: 2, x: 96, y: 46, width: 78, height: 28, rotation: 8, opacity: 0.17),
        TreeLeaf(id: 3, x: 160, y: 48, width: 88, height: 32, rotation: -6, opacity: 0.18),
        TreeLeaf(id: 4, x: 230, y: 58, width: 94, height: 34, rotation: 14, opacity: 0.16),
        TreeLeaf(id: 5, x: 294, y: 78, width: 76, height: 30, rotation: -12, opacity: 0.11),
        TreeLeaf(id: 6, x: 48, y: 116, width: 82, height: 30, rotation: 12, opacity: 0.14),
        TreeLeaf(id: 7, x: 118, y: 108, width: 104, height: 38, rotation: -14, opacity: 0.20),
        TreeLeaf(id: 8, x: 198, y: 116, width: 112, height: 40, rotation: 6, opacity: 0.18),
        TreeLeaf(id: 9, x: 282, y: 134, width: 96, height: 34, rotation: -10, opacity: 0.13),
        TreeLeaf(id: 10, x: 64, y: 172, width: 96, height: 34, rotation: -8, opacity: 0.12),
        TreeLeaf(id: 11, x: 150, y: 172, width: 122, height: 44, rotation: 9, opacity: 0.18),
        TreeLeaf(id: 12, x: 246, y: 188, width: 118, height: 42, rotation: -5, opacity: 0.15),
        TreeLeaf(id: 13, x: 314, y: 206, width: 76, height: 30, rotation: 16, opacity: 0.09),
        TreeLeaf(id: 14, x: 112, y: 236, width: 92, height: 32, rotation: -18, opacity: 0.10),
        TreeLeaf(id: 15, x: 210, y: 248, width: 104, height: 36, rotation: 12, opacity: 0.11),
        TreeLeaf(id: 16, x: 286, y: 264, width: 80, height: 30, rotation: -8, opacity: 0.08)
    ]
}

struct TreeCanopyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(in: CGRect(
            x: rect.minX - rect.width * 0.02,
            y: rect.minY + rect.height * 0.00,
            width: rect.width * 1.14,
            height: rect.height * 0.74
        ))
        return path
    }
}

struct TreeTrunkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let baseX = rect.midX + rect.width * 0.17
        path.move(to: CGPoint(x: baseX - rect.width * 0.060, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: baseX - rect.width * 0.04, y: rect.minY + rect.height * 0.20),
            control1: CGPoint(x: baseX - rect.width * 0.07, y: rect.midY + rect.height * 0.18),
            control2: CGPoint(x: baseX - rect.width * 0.15, y: rect.midY - rect.height * 0.08)
        )
        path.addCurve(
            to: CGPoint(x: baseX + rect.width * 0.070, y: rect.maxY),
            control1: CGPoint(x: baseX + rect.width * 0.06, y: rect.midY - rect.height * 0.03),
            control2: CGPoint(x: baseX + rect.width * 0.10, y: rect.midY + rect.height * 0.24)
        )
        path.closeSubpath()
        return path
    }
}

struct TreeBranchShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let trunkX = rect.midX + rect.width * 0.16
        let trunkBottom = rect.maxY
        let trunkTop = rect.minY + rect.height * 0.20

        path.move(to: CGPoint(x: trunkX, y: trunkBottom))
        path.addCurve(
            to: CGPoint(x: trunkX - rect.width * 0.04, y: trunkTop),
            control1: CGPoint(x: trunkX - rect.width * 0.04, y: rect.midY + rect.height * 0.20),
            control2: CGPoint(x: trunkX - rect.width * 0.12, y: rect.midY - rect.height * 0.08)
        )

        addBranch(
            to: &path,
            from: CGPoint(x: trunkX - rect.width * 0.04, y: rect.minY + rect.height * 0.30),
            end: CGPoint(x: rect.minX + rect.width * 0.06, y: rect.minY + rect.height * 0.06),
            control: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.minY + rect.height * 0.20)
        )
        addBranch(
            to: &path,
            from: CGPoint(x: trunkX - rect.width * 0.07, y: rect.minY + rect.height * 0.42),
            end: CGPoint(x: rect.minX - rect.width * 0.02, y: rect.minY + rect.height * 0.26),
            control: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.minY + rect.height * 0.36)
        )
        addBranch(
            to: &path,
            from: CGPoint(x: trunkX - rect.width * 0.06, y: rect.minY + rect.height * 0.50),
            end: CGPoint(x: rect.maxX + rect.width * 0.02, y: rect.minY + rect.height * 0.18),
            control: CGPoint(x: rect.maxX - rect.width * 0.26, y: rect.minY + rect.height * 0.38)
        )
        addBranch(
            to: &path,
            from: CGPoint(x: trunkX - rect.width * 0.02, y: rect.minY + rect.height * 0.64),
            end: CGPoint(x: rect.maxX + rect.width * 0.06, y: rect.minY + rect.height * 0.42),
            control: CGPoint(x: rect.maxX - rect.width * 0.22, y: rect.minY + rect.height * 0.56)
        )
        addBranch(
            to: &path,
            from: CGPoint(x: trunkX - rect.width * 0.03, y: rect.minY + rect.height * 0.58),
            end: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.minY + rect.height * 0.62),
            control: CGPoint(x: rect.minX + rect.width * 0.30, y: rect.minY + rect.height * 0.54)
        )

        return path
    }

    private func addBranch(to path: inout Path, from: CGPoint, end: CGPoint, control: CGPoint) {
        path.move(to: from)
        path.addQuadCurve(to: end, control: control)
    }
}

struct SectionTitle: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(BrandStyle.cardInk)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(BrandStyle.cardMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct TagView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(BrandStyle.accent)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(BrandStyle.accent.opacity(0.16))
            .clipShape(Capsule())
    }
}

struct BrandCardStyle: ViewModifier {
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

struct BrandListItemStyle: ViewModifier {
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

struct BrandSurfaceGradient: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color.white.opacity(0.88),
                Color(red: 0.980, green: 0.988, blue: 1.000).opacity(0.78),
                Color(red: 0.950, green: 0.970, blue: 0.990).opacity(0.58),
                Color(red: 0.930, green: 0.945, blue: 0.965).opacity(0.42)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension View {
    func brandCard() -> some View {
        modifier(BrandCardStyle())
    }

    func brandListItem() -> some View {
        modifier(BrandListItemStyle())
    }
}
