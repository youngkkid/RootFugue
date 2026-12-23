import SwiftUI

enum Theme {
    static let paper = Color(red: 244/255, green: 237/255, blue: 217/255)
    static let forest = Color(red: 23/255, green: 72/255, blue: 56/255)
    static let ink = Color(red: 24/255, green: 45/255, blue: 36/255)
    static let rust = Color(red: 155/255, green: 56/255, blue: 42/255)
    static let olive = Color(red: 220/255, green: 226/255, blue: 189/255)
    static let card = Color(red: 250/255, green: 246/255, blue: 232/255)
    static let line = forest.opacity(0.23)
}
struct EditorialHeading: View {
    let eyebrow: String
    let title: String
    var summary: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eyebrow.uppercased()).font(.caption.weight(.semibold)).tracking(2.3).foregroundStyle(Theme.rust)
            Text(title).font(.system(.largeTitle, design: .serif, weight: .semibold)).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            if let summary { Text(summary).font(.subheadline).foregroundStyle(Theme.forest) }
            Rectangle().fill(Theme.line).frame(height: 1).accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
struct FieldLabel: View {
    let title: String
    var body: some View { Text(title.uppercased()).font(.caption.weight(.semibold)).tracking(1.6).foregroundStyle(Theme.forest).accessibilityAddTraits(.isHeader) }
}
struct PrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 12)
            .background(Theme.forest.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 12))
            .foregroundStyle(Theme.paper)
    }
}
struct PaperBox<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.line, lineWidth: 1) }
    }
}
struct FieldPage<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) { content }
                .padding(.horizontal, 18).padding(.top, 12).padding(.bottom, 30)
                .frame(maxWidth: 650)
                .frame(maxWidth: .infinity)
        }
        .background(Theme.paper.ignoresSafeArea())
        .foregroundStyle(Theme.ink)
    }
}
struct StageBadge: View {
    let stage: Stage
    var body: some View {
        Label(stage.rawValue, systemImage: stage.icon).font(.caption.weight(.semibold))
            .padding(.vertical, 6).padding(.horizontal, 9)
            .foregroundStyle(stage == .lost ? Theme.rust : Theme.forest)
            .background(stage == .lost ? Theme.rust.opacity(0.09) : Theme.olive, in: Capsule())
            .accessibilityLabel("Stage: " + stage.rawValue)
    }
}
struct FieldEmpty: View {
    let icon: String
    let title: String
    let message: String
    var body: some View {
        PaperBox {
            Image(systemName: icon).font(.largeTitle).foregroundStyle(Theme.forest).accessibilityHidden(true)
            Text(title).font(.system(.title2, design: .serif, weight: .semibold)).foregroundStyle(Theme.ink)
            Text(message).font(.subheadline).foregroundStyle(Theme.forest)
        }
    }
}
struct BotanicalMark: View {
    var tint: Color = Theme.forest
    var body: some View {
        Canvas { context, size in
            let s = min(size.width, size.height)
            let c = CGPoint(x: size.width/2, y: size.height/2)
            func point(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: c.x + x*s, y: c.y + y*s) }
            var stem = Path()
            stem.move(to: point(0.02, 0.23))
            stem.addQuadCurve(to: point(-0.04, -0.33), control: point(0.12, -0.10))
            context.stroke(stem, with: .color(tint), style: StrokeStyle(lineWidth: max(2, s*0.026), lineCap: .round))
            for (x,y,dir) in [(-0.03,-0.11,-1.0),(0.03,-0.20,1.0),(0.02,0.02,1.0)] {
                var leaf = Path()
                leaf.move(to: point(x,y))
                leaf.addQuadCurve(to: point(x+dir*0.26,y-0.14), control: point(x+dir*0.18,y+0.05))
                leaf.addQuadCurve(to: point(x,y), control: point(x+dir*0.22,y-0.24))
                context.fill(leaf, with: .color(tint))
            }
            for offset in [-0.12,-0.06,0.04,0.12] {
                var root = Path()
                root.move(to: point(0.02,0.18))
                root.addQuadCurve(to: point(offset,0.40), control: point(offset*0.5,0.29))
                context.stroke(root, with: .color(tint), style: StrokeStyle(lineWidth: max(1,s*0.01), lineCap: .round))
            }
            var jar = Path()
            jar.move(to: point(-0.20,0.10)); jar.addLine(to: point(-0.15,0.40)); jar.addQuadCurve(to: point(0.17,0.40), control: point(0.01,0.45)); jar.addLine(to: point(0.22,0.10))
            context.stroke(jar, with: .color(tint.opacity(0.65)), style: StrokeStyle(lineWidth: max(1, s*0.012), lineCap: .round))
        }.accessibilityHidden(true)
    }
}
struct TrialRow: View {
    let trial: Trial
    var body: some View {
        PaperBox {
            HStack(alignment: .top) {
                Image(systemName: trial.medium.icon).font(.title2).foregroundStyle(Theme.forest).frame(width: 38).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    Text(trial.name).font(.headline).foregroundStyle(Theme.ink)
                    Text(trial.species + " · " + trial.medium.rawValue).font(.subheadline).foregroundStyle(Theme.forest)
                    Text(Rules.dateLabel(trial.started)).font(.caption).foregroundStyle(Theme.forest)
                    StageBadge(stage: trial.stage)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(Theme.forest).accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
#Preview { TrialRow(trial: Trial(name: "Window cutting", species: "Pothos", medium: .water, started: .now)).padding() }
