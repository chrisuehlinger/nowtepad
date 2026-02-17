import SwiftUI

struct NowteFullscreenView: View {
    @EnvironmentObject var store: NowtepadStore
    @Environment(\.dismiss) private var dismiss
    let nowteID: UUID
    let nowtepadID: UUID

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let image = store.loadImage(for: nowteID) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }

            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                    }
                    .accessibilityIdentifier("close-fullscreen")
                    Spacer()
                    Button(role: .destructive) {
                        store.deleteNowte(id: nowteID, from: nowtepadID)
                        dismiss()
                    } label: {
                        Image(systemName: "trash.circle.fill")
                            .font(.title)
                            .foregroundStyle(.red)
                    }
                    .accessibilityIdentifier("delete-nowte")
                }
                .padding()
                Spacer()
            }
        }
    }
}
