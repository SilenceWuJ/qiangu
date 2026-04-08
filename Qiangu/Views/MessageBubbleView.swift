import SwiftUI

struct MessageBubbleView: View {
    let message: Message
    let onCopy: () -> Void
    let onShare: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
                bubble
                    .background(Color(userBubbleColor))
                    .contextMenu {
                        Button("复制", systemImage: "doc.on.doc") {
                            onCopy()
                        }
                        Button("分享", systemImage: "square.and.arrow.up") {
                            onShare()
                        }
                    }
            } else {
                bubble
                    .background(Color(aiBubbleColor))
                    .contextMenu {
                        Button("复制", systemImage: "doc.on.doc") {
                            onCopy()
                        }
                        Button("分享", systemImage: "square.and.arrow.up") {
                            onShare()
                        }
                    }
                Spacer()
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }

    private var bubble: some View {
        VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
            Text(message.content)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .foregroundColor(message.isUser ? .black : .primary)
                .frame(maxWidth: 280, alignment: message.isUser ? .trailing : .leading)

            Text(message.timestamp, style: .time)
                .font(.caption2)
                .foregroundColor(.secondary)
                .padding(.horizontal, 4)
        }
    }

    private var userBubbleColor: Color {
        colorScheme == .dark ? Color(hex: "#FF8F00") : Color(hex: "#FFC107")
    }

    private var aiBubbleColor: Color {
        colorScheme == .dark ? Color(hex: "#2C2C2E") : Color(hex: "#F5F5F5")
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b: UInt64
        switch hex.count {
        case 6: // RGB (24-bit)
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        MessageBubbleView(
            message: Message(content: "你好，请问有什么可以帮助你的？", isUser: false),
            onCopy: {},
            onShare: {}
        )
        MessageBubbleView(
            message: Message(content: "我想了解一下关于考研的信息", isUser: true),
            onCopy: {},
            onShare: {}
        )
    }
    .padding()
}
