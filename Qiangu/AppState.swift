import Foundation
import SwiftUI
import SwiftData

class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var selectedAgent: Agent?
    @Published var currentUser: User?
    @Published var loginType: String = "unknown" // apple, wechat, phone, test
    
    static let shared = AppState()
    
    private let authService = AuthService()
    private var modelContext: ModelContext?
    private var userDataService: UserDataService?
    
    private init() {
        // 检查是否有保存的token
        if let token = authService.getToken() {
            isLoggedIn = true
            
            // 从Keychain加载用户信息
            if let userInfo = authService.getUserInfo() {
                loginType = userInfo["loginType"] as? String ?? "unknown"
                
                // 如果有保存的用户信息，创建临时用户对象
                if let userId = userInfo["userId"] as? String {
                    let email = userInfo["email"] as? String
                    let displayName = userInfo["displayName"] as? String
                    let phone = userInfo["phone"] as? String
                    
                    currentUser = User(
                        userId: userId,
                        email: email,
                        displayName: displayName,
                        phone: phone,
                        loginType: loginType,
                        createdAt: Date(),
                        lastLoginAt: Date()
                    )
                }
            }
        }
    }
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        self.userDataService = UserDataService(modelContext: context)
        
        // 如果已登录，加载用户数据
        if isLoggedIn, let userId = authService.getToken() {
            loadCurrentUser(userId: userId)
        }
    }
    
    func login(userId: String, email: String? = nil, displayName: String? = nil, phone: String? = nil, loginType: String = "unknown") {
        guard let userDataService = userDataService else { return }
        
        // 获取或创建用户
        currentUser = userDataService.getOrCreateUser(
            userId: userId, 
            email: email, 
            displayName: displayName,
            phone: phone,
            loginType: loginType
        )
        
        self.loginType = loginType
        isLoggedIn = true
        authService.saveToken(userId)
        
        #if DEBUG
        print("✅ AppState: 用户登录成功")
        print("   用户ID: \(userId)")
        print("   登录方式: \(loginType)")
        if let email = email { print("   邮箱: \(email)") }
        if let displayName = displayName { print("   姓名: \(displayName)") }
        if let phone = phone { print("   手机号: \(phone)") }
        #endif
    }
    
    func logout() {
        authService.clearTokens()
        isLoggedIn = false
        selectedAgent = nil
        currentUser = nil
        loginType = "unknown"
        
        #if DEBUG
        print("✅ AppState: 用户已登出")
        #endif
    }
    
    func selectAgent(_ agent: Agent) {
        selectedAgent = agent
        
        #if DEBUG
        print("✅ AppState: 选择Agent: \(agent.name)")
        #endif
    }
    
    private func loadCurrentUser(userId: String) {
        guard let userDataService = userDataService else { return }
        currentUser = userDataService.getCurrentUser(userId: userId)
        
        #if DEBUG
        if let user = currentUser {
            print("✅ AppState: 加载用户数据成功")
            print("   用户ID: \(user.userId)")
            print("   登录方式: \(user.loginType)")
        } else {
            print("⚠️ AppState: 未找到用户数据")
        }
        #endif
    }
    
    // 用户数据操作
    func updateUserProfile(email: String? = nil, displayName: String? = nil, phone: String? = nil) -> Bool {
        guard let userId = authService.getToken(),
              let userDataService = userDataService else {
            return false
        }
        
        let success = userDataService.updateUserProfile(
            userId: userId, 
            email: email, 
            displayName: displayName,
            phone: phone
        )
        
        if success {
            // 更新当前用户对象
            if let user = currentUser {
                if let email = email { user.email = email }
                if let displayName = displayName { user.displayName = displayName }
                if let phone = phone { user.phone = phone }
            }
        }
        
        return success
    }
    
    func getUserStats() -> UserStats? {
        guard let userId = authService.getToken(),
              let userDataService = userDataService else {
            return nil
        }
        
        return userDataService.getUserStats(userId: userId)
    }
    
    // 获取当前登录状态信息
    func getLoginInfo() -> String {
        if !isLoggedIn {
            return "未登录"
        }
        
        var info = "已登录 (\(loginType))"
        if let user = currentUser {
            if let displayName = user.displayName, !displayName.isEmpty {
                info += " - \(displayName)"
            } else if let email = user.email, !email.isEmpty {
                info += " - \(email)"
            } else if let phone = user.phone, !phone.isEmpty {
                info += " - \(phone)"
            } else {
                info += " - 用户ID: \(user.userId.prefix(8))..."
            }
        }
        
        return info
    }
}