import SwiftUI

extension Color {
    static let page = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.035, green: 0.076, blue: 0.092, alpha: 1)
            : UIColor(red: 0.95, green: 0.968, blue: 0.966, alpha: 1)
    })
    static let ocean = Color(red: 0.03, green: 0.18, blue: 0.22)
    static let lagoon = Color(red: 0.01, green: 0.42, blue: 0.38)
    static let seafoam = Color(red: 0.58, green: 0.94, blue: 0.83)
}

struct Wordmark: View {
    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "water.waves")
                .fontWeight(.semibold).accessibilityHidden(true)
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
