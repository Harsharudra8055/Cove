import CoveDomain
import SwiftUI

struct ProfileView: View {
    let model: SessionViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    CustomerPanel(model: model, profile: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(22).panel()
                    Button(role: .destructive, action: model.logout) {
                        Label("Log out", systemImage: "rectangle.portrait.and.arrow.right")
                            .font(.headline).frame(maxWidth: .infinity, minHeight: 54).panel()
                    }
                }.padding(20)
            }
            .background(Color.page)
            .navigationTitle("Profile")
        }
    }
}
