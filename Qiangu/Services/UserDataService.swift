import Foundation
import SwiftData

class UserDataService {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - 用户管理
    
    func getOrCreateUser(userId: String, email: String? = nil, displayName: String? = nil, phone: String? = nil, loginType: String = "unknown", avatarUrl: String? = nil) -> User {
        // 首先尝试查找现有用户
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.userId == userId }
        )
        
        do {
            let existingUsers = try modelContext.fetch(descriptor)
            if let existingUser = existingUsers.first {
                // 更新用户信息
                existingUser.updateLastLogin()
                existingUser.updateProfile(email: email, displayName: displayName, phone: phone, avatarUrl: avatarUrl)
                
                // 如果登录方式不同，更新登录方式
                if existingUser.loginType != loginType && loginType != "unknown" {
                    existingUser.loginType = loginType
                }
                
                try? modelContext.save()
                
                #if DEBUG
                print("✅ UserDataService: 找到现有用户")
                print("   用户ID: \(existingUser.userId)")
                print("   登录方式: \(existingUser.loginType)")
                print("   显示名称: \(existingUser.displayName ?? "无")")
                #endif
                
                return existingUser
            }
        } catch {
            print("❌ UserDataService: 查找用户失败: \(error)")
        }
        
        // 创建新用户
        let newUser = User(
            userId: userId,
            email: email,
            displayName: displayName,
            phone: phone,
            loginType: loginType,
            avatarUrl: avatarUrl
        )
        modelContext.insert(newUser)
        
        // 创建默认偏好设置
        let preferences = UserPreferences()
        modelContext.insert(preferences)
        newUser.preferences = preferences
        
        do {
            try modelContext.save()
            
            #if DEBUG
            print("✅ UserDataService: 创建新用户成功")
            print("   用户ID: \(newUser.userId)")
            print("   登录方式: \(newUser.loginType)")
            print("   显示名称: \(newUser.displayName ?? "无")")
            #endif
        } catch {
            print("❌ UserDataService: 保存用户失败: \(error)")
        }
        
        return newUser
    }
    
    func getCurrentUser(userId: String) -> User? {
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.userId == userId }
        )
        
        do {
            let users = try modelContext.fetch(descriptor)
            
            #if DEBUG
            if let user = users.first {
                print("✅ UserDataService: 获取当前用户成功")
                print("   用户ID: \(user.userId)")
                print("   登录方式: \(user.loginType)")
            } else {
                print("⚠️ UserDataService: 未找到用户: \(userId)")
            }
            #endif
            
            return users.first
        } catch {
            print("❌ UserDataService: 获取当前用户失败: \(error)")
            return nil
        }
    }
    
    func updateUserProfile(userId: String, email: String? = nil, displayName: String? = nil, phone: String? = nil, avatarUrl: String? = nil) -> Bool {
        guard let user = getCurrentUser(userId: userId) else {
            print("❌ UserDataService: 更新用户资料失败 - 用户不存在: \(userId)")
            return false
        }
        
        user.updateProfile(email: email, displayName: displayName, phone: phone, avatarUrl: avatarUrl)
        
        do {
            try modelContext.save()
            
            #if DEBUG
            print("✅ UserDataService: 更新用户资料成功")
            print("   用户ID: \(user.userId)")
            if let email = email { print("   邮箱: \(email)") }
            if let displayName = displayName { print("   显示名称: \(displayName)") }
            if let phone = phone { print("   手机号: \(phone)") }
            #endif
            
            return true
        } catch {
            print("❌ UserDataService: 更新用户资料失败: \(error)")
            return false
        }
    }
    
    func getUserByLoginType(loginType: String) -> [User] {
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.loginType == loginType }
        )
        
        do {
            let users = try modelContext.fetch(descriptor)
            
            #if DEBUG
            print("✅ UserDataService: 获取登录方式为 \(loginType) 的用户: \(users.count) 个")
            #endif
            
            return users
        } catch {
            print("❌ UserDataService: 获取用户失败: \(error)")
            return []
        }
    }
    
    func getAllUsers() -> [User] {
        let descriptor = FetchDescriptor<User>(
            sortBy: [SortDescriptor(\.lastLoginAt, order: .reverse)]
        )
        
        do {
            let users = try modelContext.fetch(descriptor)
            
            #if DEBUG
            print("✅ UserDataService: 获取所有用户: \(users.count) 个")
            #endif
            
            return users
        } catch {
            print("❌ UserDataService: 获取所有用户失败: \(error)")
            return []
        }
    }
    
    func deleteUser(userId: String) -> Bool {
        guard let user = getCurrentUser(userId: userId) else {
            return false
        }
        
        modelContext.delete(user)
        
        do {
            try modelContext.save()
            
            #if DEBUG
            print("✅ UserDataService: 删除用户成功: \(userId)")
            #endif
            
            return true
        } catch {
            print("❌ UserDataService: 删除用户失败: \(error)")
            return false
        }
    }
    
    // MARK: - 用户统计
    
    func getUserStats(userId: String) -> UserStats {
        guard let user = getCurrentUser(userId: userId) else {
            return UserStats()
        }
        
        // 计算消息总数
        let totalMessages = user.messages.count
        
        // 计算使用的Agent数量
        let agentIds = Set(user.messages.compactMap { $0.agentId })
        let totalAgents = agentIds.count
        
        // 获取最常使用的Agent
        let agentMessageCounts = Dictionary(grouping: user.messages, by: { $0.agentId ?? "unknown" })
        let favoriteAgent = agentMessageCounts.max(by: { $0.value.count < $1.value.count })?.key
        
        return UserStats(
            totalMessages: totalMessages,
            totalAgents: totalAgents,
            lastActiveDate: user.lastLoginAt,
            favoriteAgent: favoriteAgent
        )
    }
    
    func getSystemStats() -> SystemStats {
        let allUsers = getAllUsers()
        let activeUsers = allUsers.filter { $0.isActive }
        
        let totalMessages = allUsers.reduce(0) { $0 + $1.messages.count }
        
        // 按登录方式统计
        var loginTypeStats: [String: Int] = [:]
        for user in allUsers {
            loginTypeStats[user.loginType, default: 0] += 1
        }
        
        return SystemStats(
            totalUsers: allUsers.count,
            activeUsers: activeUsers.count,
            totalMessages: totalMessages,
            loginTypeStats: loginTypeStats
        )
    }
    
    // MARK: - 消息管理
    
    func saveMessage(content: String, isUser: Bool, agentId: String?, userId: String) -> Message? {
        guard let user = getCurrentUser(userId: userId) else {
            print("❌ UserDataService: 保存消息失败 - 用户不存在: \(userId)")
            return nil
        }
        
        let message = Message(content: content, isUser: isUser, agentId: agentId, user: user)
        modelContext.insert(message)
        
        do {
            try modelContext.save()
            
            #if DEBUG
            print("✅ UserDataService: 保存消息成功")
            print("   用户: \(user.userId)")
            print("   内容: \(content.prefix(50))...")
            print("   是否用户: \(isUser)")
            if let agentId = agentId { print("   Agent: \(agentId)") }
            #endif
            
            return message
        } catch {
            print("❌ UserDataService: 保存消息失败: \(error)")
            return nil
        }
    }
    
    func getMessages(userId: String, agentId: String? = nil, limit: Int = 100) -> [Message] {
        guard let user = getCurrentUser(userId: userId) else {
            return []
        }
        
        var messages = user.messages
        
        // 按Agent筛选
        if let agentId = agentId {
            messages = messages.filter { $0.agentId == agentId }
        }
        
        // 按时间排序（最新的在前）
        messages.sort { $0.timestamp > $1.timestamp }
        
        // 限制数量
        if messages.count > limit {
            messages = Array(messages.prefix(limit))
        }
        
        #if DEBUG
        print("✅ UserDataService: 获取消息成功")
        print("   用户: \(userId)")
        print("   Agent: \(agentId ?? "所有")")
        print("   消息数量: \(messages.count)")
        #endif
        
        return messages
    }
    
    func deleteMessages(userId: String, agentId: String? = nil) -> Bool {
        guard let user = getCurrentUser(userId: userId) else {
            return false
        }
        
        let messagesToDelete: [Message]
        if let agentId = agentId {
            messagesToDelete = user.messages.filter { $0.agentId == agentId }
        } else {
            messagesToDelete = user.messages
        }
        
        for message in messagesToDelete {
            modelContext.delete(message)
        }
        
        do {
            try modelContext.save()
            
            #if DEBUG
            print("✅ UserDataService: 删除消息成功")
            print("   用户: \(userId)")
            print("   Agent: \(agentId ?? "所有")")
            print("   删除数量: \(messagesToDelete.count)")
            #endif
            
            return true
        } catch {
            print("❌ UserDataService: 删除消息失败: \(error)")
            return false
        }
    }
}

// MARK: - 系统统计

struct SystemStats {
    let totalUsers: Int
    let activeUsers: Int
    let totalMessages: Int
    let loginTypeStats: [String: Int]
    
    var activeRate: Double {
        guard totalUsers > 0 else { return 0 }
        return Double(activeUsers) / Double(totalUsers)
    }
    
    var averageMessagesPerUser: Double {
        guard totalUsers > 0 else { return 0 }
        return Double(totalMessages) / Double(totalUsers)
    }
    
    func formattedStats() -> String {
        var result = "系统统计:\n"
        result += "总用户数: \(totalUsers)\n"
        result += "活跃用户: \(activeUsers) (\(String(format: "%.1f", activeRate * 100))%)\n"
        result += "总消息数: \(totalMessages)\n"
        result += "平均消息/用户: \(String(format: "%.1f", averageMessagesPerUser))\n"
        result += "登录方式统计:\n"
        for (type, count) in loginTypeStats {
            result += "  \(type): \(count)\n"
        }
        return result
    }
}