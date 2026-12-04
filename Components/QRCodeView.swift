import SwiftUI

struct QRCodeView: View {
    let payload: String
    var size: CGFloat = 150

    var body: some View {
        Group {
            if let image = QRCodeGenerator.image(for: payload) {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "qrcode")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.gray)
            }
        }
        .frame(width: size, height: size)
        .padding(10)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityLabel("QR code for \(payload)")
    }
}
