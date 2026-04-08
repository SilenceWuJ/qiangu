import Foundation
import SwiftData

@Model
final class User {
    var userId: String  // 用户唯一标识（来自Apple ID、微信、手机号等）
    var email: String?
    var displayName: String?
    var phone: String?
    var loginType: String  // apple, wechat, phone, test
    var avatarUrl: String?
    var createdAt: Date
    var lastLoginAt: Date
    var isActive: Bool = true
    var preferences: UserPreferences?
    
    @Relationship(deleteRule: .cascade) var messages: [Message] = []
    
    init(userId: String, email: String? = nil, displayName: String? = nil, phone: String? = nil, loginType: String = "unknown", avatarUrl: String? = nil) {
        self.userId = userId
        self.email = email
        self.displayName = displayName
        self.phone = phone
        self.loginType = loginType
        self.avatarUrl = avatarUrl
        self.createdAt = Date()
        self.lastLoginAt = Date()
    }
    
    func updateLastLogin() {
        self.lastLoginAt = Date()
    }
    
    func updateProfile(email: String? = nil, displayName: String? = nil, phone: String? = nil, avatarUrl: String? = nil) {
        if let email = email { self.email = email }
        if let displayName = displayName { self.displayName = displayName }
        if let phone = phone { self.phone = phone }
        if let avatarUrl = avatarUrl { self.avatarUrl = avatarUrl }
    }
    
    var displayInfo: String {
        if let displayName = displayName, !displayName.isEmpty {
            return displayName
        } else if let email = email, !email.isEmpty {
            return email
        } else if let phone = phone, !phone.isEmpty {
            return phone
        } else {
            return "用户 \(userId.prefix(8))..."
        }
    }
    
    var loginTypeIcon: String {
        switch loginType {
        case "apple": return "apple.logo"
        case "wechat": return "message.fill"
        case "phone": return "phone.fill"
        case "test": return "testtube.2"
        default: return "person.circle"
        }
    }
    
    var loginTypeColor: String {
        switch loginType {
        case "apple": return "#000000"
        case "wechat": return "#07C160"
        case "phone": return "#FFD700"
        case "test": return "#007AFF"
        default: return "#8E8E93"
        }
    }
}

@Model
final class UserPreferences {
    var id: UUID
    var theme: String = "light"
    var notificationEnabled: Bool = true
    var language: String = "zh"
    var autoPlayVoice: Bool = false
    var fontSize: Double = 16.0
    var enableSync: Bool = true
    var dataRetentionDays: Int = 90
    
    @Relationship(inverse: \User.preferences) var user: User?
    
    init() {
        self.id = UUID()
    }
}

struct UserStats {
    let totalMessages: Int
    let totalAgents: Int
    let lastActiveDate: Date
    let favoriteAgent: String?
    
    init(totalMessages: Int = 0, totalAgents: Int = 0, lastActiveDate: Date = Date(), favoriteAgent: String? = nil) {
        self.totalMessages = totalMessages
        self.totalAgents = totalAgents
        self.lastActiveDate = lastActiveDate
        self.favoriteAgent = favoriteAgent
    }
}