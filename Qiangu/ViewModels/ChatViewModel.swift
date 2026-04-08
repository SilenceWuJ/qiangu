import Foundation
import UIKit
import SwiftData
import Observation

@Observable
final class ChatViewModel {
    private let apiService = APIService()
    private let speechRecognizer = SpeechRecognizer()
    private let authService = AuthService()
    private var userDataService: UserDataService?

    var messages: [Message] = []
    var isRecording = false
    var isTyping = false
    var recognizedText: String = ""
    
    private var currentUserId: String? {
        return authService.getToken()
    }

    func setModelContext(_ context: ModelContext) {
        self.userDataService = UserDataService(modelContext: context)
        loadMessages()
    }

    private func loadMessages() {
        guard let userId = currentUserId,
              let userDataService = userDataService else { return }
        
        messages = userDataService.getUserMessages(userId: userId)
    }

    func sendMessage(_ content: String, to agent: Agent) {
        guard !content.isEmpty,
              let userId = currentUserId,
              let userDataService = userDataService else { return }

        // 保存用户消息
        if let userMessage = userDataService.saveMessage(
            content: content, 
            isUser: true, 
            agentId: agent.id, 
            userId: userId
        ) {
            messages.append(userMessage)
        }

        isTyping = true

        Task {
            do {
                let response = try await apiService.sendMessage(content: content, agentId: agent.id)
                await MainActor.run {
                    // 保存AI回复
                    if let aiMessage = userDataService.saveMessage(
                        content: response, 
                        isUser: false, 
                        agentId: agent.id, 
                        userId: userId
                    ) {
                        messages.append(aiMessage)
                    }
                    isTyping = false
                }
            } catch {
                await MainActor.run {
                    isTyping = false
                    // 保存错误消息
                    if let errorMessage = userDataService.saveMessage(
                        content: "发送消息失败，请稍后重试", 
                        isUser: false, 
                        agentId: agent.id, 
                        userId: userId
                    ) {
                        messages.append(errorMessage)
                    }
                }
            }
        }
    }

    func startRecording() {
        speechRecognizer.requestAuthorization { [weak self] authorized in
            if authorized {
                self?.speechRecognizer.startRecording { result in
                    DispatchQueue.main.async {
                        self?.recognizedText = result
                    }
                }
                DispatchQueue.main.async {
                    self?.isRecording = true
                }
            }
        }
    }

    func stopRecording() {
        speechRecognizer.stopRecording()
        isRecording = false
    }

    func copyMessage(_ message: String) {
        UIPasteboard.general.string = message
    }

    func shareMessage(_ message: String) {
        let activityVC = UIActivityViewController(activityItems: [message], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
}
