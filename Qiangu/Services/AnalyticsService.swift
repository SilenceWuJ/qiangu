import Foundation
import UIKit
import CommonCrypto

class AnalyticsService {
    static let shared = AnalyticsService()
    
    private let apiEndpoint = "https://your-analytics-api.com" // 替换为您的分析API
    private let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    private let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
    
    private init() {}
    
    // MARK: - 事件跟踪
    
    func trackEvent(_ event: AnalyticsEvent, properties: [String: Any]? = nil) {
        let eventData: [String: Any] = [
            "event_name": event.rawValue,
            "timestamp": Date().timeIntervalSince1970,
            "properties": properties ?? [:],
            "device_info": deviceInfo(),
            "app_info": appInfo()
        ]
        
        sendToServer(eventData)
        
        #if DEBUG
        print("📊 分析事件: \(event.rawValue)")
        if let properties = properties {
            print("📊 事件属性: \(properties)")
        }
        #endif
    }
    
    // MARK: - 用户行为跟踪
    
    func trackLogin(method: String, userId: String? = nil) {
        var properties: [String: Any] = ["login_method": method]
        if let userId = userId {
            properties["user_id_hash"] = hashUserId(userId)
        }
        
        trackEvent(.login, properties: properties)
    }
    
    func trackLogout(userId: String? = nil) {
        var properties: [String: Any] = [:]
        if let userId = userId {
            properties["user_id_hash"] = hashUserId(userId)
        }
        
        trackEvent(.logout, properties: properties)
    }
    
    func trackMessageSent(agentId: String, messageLength: Int, userId: String? = nil) {
        var properties: [String: Any] = [
            "agent_id": agentId,
            "message_length": messageLength
        ]
        
        if let userId = userId {
            properties["user_id_hash"] = hashUserId(userId)
        }
        
        trackEvent(.messageSent, properties: properties)
    }
    
    func trackMessageReceived(agentId: String, responseTime: TimeInterval, userId: String? = nil) {
        var properties: [String: Any] = [
            "agent_id": agentId,
            "response_time": responseTime
        ]
        
        if let userId = userId {
            properties["user_id_hash"] = hashUserId(userId)
        }
        
        trackEvent(.messageReceived, properties: properties)
    }
    
    func trackAgentSelected(agentId: String, userId: String? = nil) {
        var properties: [String: Any] = ["agent_id": agentId]
        if let userId = userId {
            properties["user_id_hash"] = hashUserId(userId)
        }
        
        trackEvent(.agentSelected, properties: properties)
    }
    
    func trackError(_ error: Error, context: String, userId: String? = nil) {
        var properties: [String: Any] = [
            "error_description": error.localizedDescription,
            "context": context
        ]
        
        if let userId = userId {
            properties["user_id_hash"] = hashUserId(userId)
        }
        
        trackEvent(.error, properties: properties)
    }
    
    // MARK: - 应用性能监控
    
    func trackAppLaunch() {
        trackEvent(.appLaunch)
    }
    
    func trackAppBackground() {
        trackEvent(.appBackground)
    }
    
    func trackAppForeground() {
        trackEvent(.appForeground)
    }
    
    func trackSessionDuration(duration: TimeInterval) {
        trackEvent(.sessionEnd, properties: ["session_duration": duration])
    }
    
    // MARK: - 私有方法
    
    private func deviceInfo() -> [String: Any] {
        return [
            "device_id": deviceId,
            "device_model": UIDevice.current.model,
            "os_version": UIDevice.current.systemVersion,
            "locale": Locale.current.identifier,
            "timezone": TimeZone.current.identifier
        ]
    }
    
    private func appInfo() -> [String: Any] {
        return [
            "app_version": appVersion,
            "bundle_id": Bundle.main.bundleIdentifier ?? "unknown"
        ]
    }
    
    private func hashUserId(_ userId: String) -> String {
        // 使用SHA256哈希用户ID，保护用户隐私
        let inputData = Data(userId.utf8)
        let hashed = inputData.sha256()
        return hashed.hexEncodedString()
    }
    
    private func sendToServer(_ data: [String: Any]) {
        guard let url = URL(string: "\(apiEndpoint)/events") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: data)
        } catch {
            print("分析数据序列化失败: \(error)")
            return
        }
        
        // 异步发送，不阻塞主线程
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                #if DEBUG
                print("分析数据发送失败: \(error)")
                #endif
            }
        }.resume()
    }
}

// MARK: - 分析事件枚举

enum AnalyticsEvent: String {
    // 用户事件
    case login = "user_login"
    case logout = "user_logout"
    case agentSelected = "agent_selected"
    
    // 消息事件
    case messageSent = "message_sent"
    case messageReceived = "message_received"
    
    // 应用事件
    case appLaunch = "app_launch"
    case appBackground = "app_background"
    case appForeground = "app_foreground"
    case sessionEnd = "session_end"
    
    // 错误事件
    case error = "app_error"
    
    // 功能使用
    case voiceRecordingStarted = "voice_recording_started"
    case voiceRecordingStopped = "voice_recording_stopped"
    case messageCopied = "message_copied"
    case messageShared = "message_shared"
}

// MARK: - 数据扩展

extension Data {
    func sha256() -> Data {
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        self.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(self.count), &hash)
        }
        return Data(hash)
    }
    
    func hexEncodedString() -> String {
        return map { String(format: "%02hhx", $0) }.joined()
    }
}