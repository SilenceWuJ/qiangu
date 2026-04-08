import SwiftUI
import SwiftData

struct ChatView: View {
    let agent: Agent
    @State private var viewModel = ChatViewModel()
    @State private var messageText = ""
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationView {
            ZStack {
                // Golden background
                Color(hex: "#FFF8DC")
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Message list
                    ScrollViewReader { proxy in
                        ScrollView {
                            VStack(spacing: 8) {
                                if let greeting = agent.greeting {
                                    welcomeMessage(greeting)
                                }

                                ForEach(viewModel.messages) { message in
                                    MessageBubbleView(
                                        message: message,
                                        onCopy: {
                                            viewModel.copyMessage(message.content)
                                        },
                                        onShare: {
                                            viewModel.shareMessage(message.content)
                                        }
                                    )
                                    .id(message.id)
                                }

                                if viewModel.isTyping {
                                    typingIndicator
                                }
                            }
                            .padding(.bottom, 8)
                        }
                        .onChange(of: viewModel.messages.count) { _ in
                            scrollToBottom(proxy: proxy)
                        }
                    }

                    // Input bar
                    inputBar
                }
                .navigationTitle(agent.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: logout) {
                            Image(systemName: "arrow.left")
                                .foregroundColor(.primary)
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: logoutFull) {
                            Image(systemName: "arrow.right.squarepath")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
    }

    private func welcomeMessage(_ greeting: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Circle()
                        .fill(Color(hex: "#FFD700"))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Text(String(agent.name.prefix(1)))
                                .font(.title2)
                                .fontWeight(.bold)
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(agent.name)
                            .font(.headline)
                        Text(greeting)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(12)
                .background(Color.white.opacity(0.8))
                .cornerRadius(16)
            }
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var typingIndicator: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.gray)
                        .frame(width: 8, height: 8)
                        .opacity(typingAnimation(for: index))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#F5F5F5"))
            .cornerRadius(16)
            Spacer()
        }
        .padding(.horizontal)
    }

    private func typingAnimation(for index: Int) -> Double {
        let seconds = Date().timeIntervalSince1970
        let phase = (seconds * 2).truncatingRemainder(dividingBy: 3)
        return index == Int(phase) ? 1 : 0.3
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            // Voice input button
            Button {
                if viewModel.isRecording {
                    viewModel.stopRecording()
                    messageText = viewModel.recognizedText
                } else {
                    viewModel.startRecording()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(viewModel.isRecording ? Color.red : Color(hex: "#FFD700"))
                        .frame(width: 44, height: 44)

                    Image(systemName: viewModel.isRecording ? "stop.circle.fill" : "mic.fill")
                        .font(.title2)
                        .foregroundStyle(viewModel.isRecording ? .white : .black)
                }
            }

            // Text input
            TextField("输入消息...", text: $messageText)
                .textFieldStyle(.roundedBorder)
                .focused($isInputFocused)

            // Send button
            Button {
                sendMessage()
            } label: {
                Text("发送")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(messageText.isEmpty ? Color.gray : Color(hex: "#FFD700"))
                    .cornerRadius(20)
            }
            .disabled(messageText.isEmpty)
        }
        .padding()
        .background(Color.white)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color.gray.opacity(0.2)),
            alignment: .top
        )
    }

    private func sendMessage() {
        guard !messageText.isEmpty else { return }

        viewModel.sendMessage(messageText, to: agent)
        messageText = ""
        isInputFocused = false
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        guard let lastMessage = viewModel.messages.last else { return }
        withAnimation {
            proxy.scrollTo(lastMessage.id, anchor: .bottom)
        }
    }

    private func logout() {
        // 返回到代理列表
        appState.selectedAgent = nil
    }

    private func logoutFull() {
        // 完全退出登录
        appState.logout()
    }
}

#Preview {
    ChatView(agent: Agent(
        id: "zhangxuefeng",
        name: "张雪峰",
        avatar: nil,
        description: "考研指导专家",
        greeting: "你好！我是张雪峰，关于考研、专业选择、职业规划的问题都可以问我。",
        systemPrompt: nil,
        apiEndpoint: nil
    ))
    .environmentObject(AppState.shared)
}
