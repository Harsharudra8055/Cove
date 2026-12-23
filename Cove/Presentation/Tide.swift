import SwiftUI

/// A decorative coastline anchored to the lower right, away from balance text.
struct Tide: View {
    var body: some View {
        LinearGradient(colors: [.ocean, Color(red: 0, green: 0.39, blue: 0.39)],
                       startPoint: .leading, endPoint: .trailing)
            .overlay(alignment: .bottomTrailing) {
                Canvas { context, size in
                    let w = size.width
                    let h = size.height
                    let sun = CGRect(x: w - 93, y: h - 104, width: 50, height: 50)
                    for radius in [24.0, 12.0] {
                        context.fill(Path(ellipseIn: sun.insetBy(dx: -radius, dy: -radius)),
                                     with: .color(.seafoam.opacity(0.08)))
                    }
                    context.fill(Path(ellipseIn: sun), with: .color(Color(red: 1, green: 0.84, blue: 0.58)))

                    // Each pair of curves draws a separate headland.
                    func coast(_ start: CGFloat, _ end: CGFloat, _ peak: CGFloat, _ color: Color) {
                        var path = Path()
                        path.move(to: CGPoint(x: 0, y: h - start))
                        path.addCurve(to: CGPoint(x: w, y: h - end),
                                      control1: CGPoint(x: w * 0.52, y: h + 26),
                                      control2: CGPoint(x: w * 0.72, y: h - peak))
                        path.addLine(to: CGPoint(x: w, y: h))
                        path.addLine(to: CGPoint(x: 0, y: h))
                        path.closeSubpath()
                        context.fill(path, with: .color(color))
                    }
                    coast(8, 56, 102, Color(red: 0.31, green: 0.72, blue: 0.64))
                    coast(21, 81, 29, Color(red: 0.055, green: 0.51, blue: 0.49))
                    coast(39, 35, 52, Color(red: 0.02, green: 0.34, blue: 0.36))
                    coast(12, 51, 4, Color(red: 0.02, green: 0.23, blue: 0.27))
                }
                .frame(maxHeight: 135)
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0),
                                              .init(color: .black, location: 0.78)],
                                     startPoint: .leading, endPoint: .trailing))
            }
            .clipped().accessibilityHidden(true)
    }
}
