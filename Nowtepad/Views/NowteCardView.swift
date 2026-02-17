import SwiftUI

struct NowteCardView: View {
    @EnvironmentObject var store: NowtepadStore
    let nowteID: UUID

    var body: some View {
        Group {
            if let image = store.loadImage(for: nowteID) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.1))
                    .frame(height: 200)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
