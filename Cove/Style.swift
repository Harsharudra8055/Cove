import SwiftUI

extension Color {
    static let ocean = Color(red: 0.03, green: 0.18, blue: 0.22)
    static let lagoon = Color(red: 0.01, green: 0.42, blue: 0.38)
    static let seafoam = Color(red: 0.58, green: 0.94, blue: 0.83)
}

struct Tide: View {
    var body: some View {
        LinearGradient(colors: [.ocean, Color(red: 0, green: 0.34, blue: 0.35)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay {
                Canvas { context, size in
                    let w = size.width, h = size.height
                    for index in 0..<18 {
                        let offset = CGFloat(index) * 6
                        var wave = Path()
                        wave.move(to: CGPoint(x: 0, y: h + offset))
                        wave.addCurve(to: CGPoint(x: w, y: h * 0.25 + offset),
                                      control1: CGPoint(x: w * 0.56, y: h * 0.52 + offset),
                                      control2: CGPoint(x: w * 0.74, y: h * 1.12 - offset))
                        context.stroke(wave, with: .color(.seafoam.opacity(0.34)), lineWidth: 1)
                    }
                }
            }
            .accessibilityHidden(true)
    }
}

struct Wordmark: View {
    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "water.waves").accessibilityHidden(true)
            Text("Cove").fontDesign(.rounded).bold()
        }
    }
}

extension View {
    func panel() -> some View {
        background(Color(.secondarySystemGroupedBackground),
                   in: RoundedRectangle(cornerRadius: 24))
            .shadow(color: .ocean.opacity(0.055), radius: 12, y: 5)
    }
}
