import SwiftUI
import UIKit

/// Convert stored Data into UIImage.
func uiImage(from data: Data) -> UIImage? {
    UIImage(data: data)
}

/// Convert Data -> SwiftUI Image (nil if failed).
func imageFromData(_ data: Data) -> Image? {
    guard let img = uiImage(from: data) else { return nil }
    return Image(uiImage: img)
}

struct InstaxCard: View {
    let imageData: Data
    let caption: String
    var imageHeight: CGFloat = 180

    // small random-ish tilt based on caption hash (stable)
    private var tiltAngle: Double {
        let h = abs(caption.hashValue) % 7   // 0...6
        return Double(h) - 3.0              // -3...3 degrees
    }

    var body: some View {
        VStack(spacing: 0) {

            if let image = imageFromData(imageData) {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(height: imageHeight)
                    .clipped()
                    // subtle film vibe
                    .saturation(1.05)
                    .contrast(1.05)
            } else {
                Image(systemName: "photo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: imageHeight)
                    .foregroundStyle(.secondary)
                    .padding(24)
                    .background(Color.gray.opacity(0.12))
            }

            HStack {
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.top, 10)
            .padding(.horizontal, 12)
            .padding(.bottom, 14)
            .background(Color.white)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(radius: 8, y: 5)
        .rotationEffect(.degrees(tiltAngle))
        .padding(.vertical, 6)
    }
}
