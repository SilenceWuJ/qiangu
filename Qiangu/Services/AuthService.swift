import Foundation
import AuthenticationServices

class AuthService: NSObject {
    private let tokenKey = "qiangu_auth_token"
    private let refreshTokenKey = "qiangu_refresh_token"
    private let userInfoKey = "qiangu_user_info"
    
    // 检查是否在模拟器上运行
    private var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    // MARK: - Token Management
    
    func saveToken(_ token: String) {
        KeychainHelper.save(key: tokenKey, data: token)
    }

    func getToken() -> String? {
        return KeychainHelper.load(key: tokenKey)
    }
    
    func saveRefreshToken(_ token: String) {
        KeychainHelper.save(key: refreshTokenKey, data: token)
    }
    
    func getRefreshToken() -> String? {
        return KeychainHelper.load(key: refreshTokenKey)
    }
    
    func saveUserInfo(_ userInfo: [String: Any]) {
        if let data = try? JSONSerialization.data(withJSONObject: userInfo) {
            KeychainHelper.save(key: userInfoKey, data: String(data: data, encoding: .utf8) ?? "")
        }
    }
    
    func getUserInfo() -> [String: Any]? {
        guard let jsonString = KeychainHelper.load(key: userInfoKey),
              let data = jsonString.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return dict
    }

    func clearTokens() {
        KeychainHelper.delete(key: tokenKey)
        KeychainHelper.delete(key: refreshTokenKey)
        KeychainHelper.delete(key: userInfoKey)
    }

    // MARK: - Apple Login
    
    func signInWithApple(completion: @escaping (Result<AuthResult, Error>) -> Void) {
        // 在模拟器上使用测试登录
        if isSimulator {
            print("⚠️  在模拟器上运行，使用测试登录")
            simulateAppleSignIn(completion: completion)
            return
        }
        
        // 真实设备上的Apple登录
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]

        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = AppleSignInDelegate(completion: completion)
        authorizationController.performRequests()
    }
    
    // 模拟器上的测试登录
    private func simulateAppleSignIn(completion: @escaping (Result<AuthResult, Error>) -> Void) {
        // 模拟网络延迟
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // 生成测试用户ID
            let testUserId = "simulator_test_user_\(UUID().uuidString.prefix(8))"
            let testEmail = "test@example.com"
            let testDisplayName = "测试用户"
            
            let authResult = AuthResult(
                token: "test_token_\(UUID().uuidString.prefix(8))",
                refreshToken: "test_refresh_\(UUID().uuidString.prefix(8))",
                userId: testUserId,
                email: testEmail,
                displayName: testDisplayName
            )
            
            self.saveToken(authResult.token)
            self.saveRefreshToken(authResult.refreshToken)
            self.saveUserInfo([
                "userId": testUserId,
                "email": testEmail,
                "displayName": testDisplayName
            ])
            
            completion(.success(authResult))
        }
    }

    // MARK: - WeChat Login
    
    func signInWithWeChat(completion: @escaping (Result<AuthResult, Error>) -> Void) {
        // 检查是否在模拟器上
        if isSimulator {
            print("⚠️  在模拟器上运行，使用测试微信登录")
            simulateWeChatSignIn(completion: completion)
            return
        }
        
        // 真实设备上的微信登录
        // 注意：这里需要集成微信SDK
        // 由于没有实际的微信SDK，我们提供一个模拟实现
        print("📱 微信登录：需要集成微信SDK")
        print("📱 微信登录流程：")
        print("1. 调用微信SDK的登录API")
        print("2. 获取微信授权码")
        print("3. 将授权码发送到后端服务器")
        print("4. 后端验证并返回用户token")
        
        // 模拟微信登录流程
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            let wechatUserId = "wechat_user_\(UUID().uuidString.prefix(8))"
            let wechatNickname = "微信用户"
            
            let authResult = AuthResult(
                token: "wechat_token_\(UUID().uuidString.prefix(8))",
                refreshToken: "wechat_refresh_\(UUID().uuidString.prefix(8))",
                userId: wechatUserId,
                email: nil,
                displayName: wechatNickname
            )
            
            self.saveToken(authResult.token)
            self.saveRefreshToken(authResult.refreshToken)
            self.saveUserInfo([
                "userId": wechatUserId,
                "displayName": wechatNickname,
                "loginType": "wechat"
            ])
            
            completion(.success(authResult))
        }
    }
    
    private func simulateWeChatSignIn(completion: @escaping (Result<AuthResult, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let wechatUserId = "wechat_simulator_\(UUID().uuidString.prefix(8))"
            let wechatNickname = "模拟微信用户"
            
            let authResult = AuthResult(
                token: "wechat_sim_token_\(UUID().uuidString.prefix(8))",
                refreshToken: "wechat_sim_refresh_\(UUID().uuidString.prefix(8))",
                userId: wechatUserId,
                email: nil,
                displayName: wechatNickname
            )
            
            self.saveToken(authResult.token)
            self.saveRefreshToken(authResult.refreshToken)
            self.saveUserInfo([
                "userId": wechatUserId,
                "displayName": wechatNickname,
                "loginType": "wechat"
            ])
            
            completion(.success(authResult))
        }
    }

    // MARK: - Phone Login
    
    func signInWithPhone(phone: String, verificationCode: String, completion: @escaping (Result<AuthResult, Error>) -> Void) {
        // 检查验证码格式
        guard verificationCode.count == 6, verificationCode.allSatisfy({ $0.isNumber }) else {
            completion(.failure(AuthError.invalidVerificationCode))
            return
        }
        
        // 检查手机号格式
        guard isValidPhoneNumber(phone) else {
            completion(.failure(AuthError.invalidPhoneNumber))
            return
        }
        
        // 模拟手机号登录流程
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let phoneUserId = "phone_user_\(UUID().uuidString.prefix(8))"
            
            let authResult = AuthResult(
                token: "phone_token_\(UUID().uuidString.prefix(8))",
                refreshToken: "phone_refresh_\(UUID().uuidString.prefix(8))",
                userId: phoneUserId,
                email: nil,
                displayName: "手机用户"
            )
            
            self.saveToken(authResult.token)
            self.saveRefreshToken(authResult.refreshToken)
            self.saveUserInfo([
                "userId": phoneUserId,
                "phone": phone,
                "displayName": "手机用户",
                "loginType": "phone"
            ])
            
            completion(.success(authResult))
        }
    }
    
    func sendVerificationCode(phone: String, completion: @escaping (Result<Void, Error>) -> Void) {
        // 检查手机号格式
        guard isValidPhoneNumber(phone) else {
            completion(.failure(AuthError.invalidPhoneNumber))
            return
        }
        
        // 模拟发送验证码
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            print("📱 已向 \(phone) 发送验证码：123456")
            completion(.success(()))
        }
    }
    
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        // 简单的手机号验证（中国手机号）
        let phoneRegex = "^1[3-9]\\d{9}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: phone)
    }
    
    // MARK: - Test Login
    
    func testLogin(completion: @escaping (Result<AuthResult, Error>) -> Void) {
        let testUserId = "test_user_\(UUID().uuidString.prefix(8))"
        let testEmail = "test@example.com"
        let testDisplayName = "测试用户"
        
        let authResult = AuthResult(
            token: "test_token_\(UUID().uuidString.prefix(8))",
            refreshToken: "test_refresh_\(UUID().uuidString.prefix(8))",
            userId: testUserId,
            email: testEmail,
            displayName: testDisplayName
        )
        
        self.saveToken(authResult.token)
        self.saveRefreshToken(authResult.refreshToken)
        self.saveUserInfo([
            "userId": testUserId,
            "email": testEmail,
            "displayName": testDisplayName,
            "loginType": "test"
        ])
        
        completion(.success(authResult))
    }
}

// MARK: - Data Models

struct AuthResult {
    let token: String
    let refreshToken: String
    let userId: String
    let email: String?
    let displayName: String?
}

// MARK: - Apple Sign In Delegate

class AppleSignInDelegate: NSObject, ASAuthorizationControllerDelegate {
    private let completion: (Result<AuthResult, Error>) -> Void

    init(completion: @escaping (Result<AuthResult, Error>) -> Void) {
        self.completion = completion
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userIdentifier = appleIDCredential.user
            let email = appleIDCredential.email
            var displayName: String?
            
            if let fullName = appleIDCredential.fullName {
                let givenName = fullName.givenName ?? ""
                let familyName = fullName.familyName ?? ""
                displayName = "\(givenName) \(familyName)".trimmingCharacters(in: .whitespaces)
                if displayName?.isEmpty == true {
                    displayName = nil
                }
            }
            
            #if DEBUG
            print("✅ Apple登录成功")
            print("  用户ID: \(userIdentifier)")
            if let email = email { print("  邮箱: \(email)") }
            if let displayName = displayName { print("  姓名: \(displayName)") }
            #endif
            
            // 生成token（实际应用中应该调用后端API）
            let authResult = AuthResult(
                token: "apple_token_\(UUID().uuidString.prefix(8))",
                refreshToken: "apple_refresh_\(UUID().uuidString.prefix(8))",
                userId: userIdentifier,
                email: email,
                displayName: displayName
            )
            
            completion(.success(authResult))
        } else {
            completion(.failure(AuthError.invalidResponse))
        }
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        let nsError = error as NSError
        
        // 检查是否是用户取消
        if nsError.domain == ASAuthorizationError.errorDomain {
            switch nsError.code {
            case ASAuthorizationError.canceled.rawValue:
                completion(.failure(AuthError.userCancelled))
                return
            default:
                break
            }
        }
        
        completion(.failure(error))
    }
}

// MARK: - Keychain Helper

class KeychainHelper {
    static func save(key: String, data: String) {
        let data = data.data(using: .utf8)!

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)

        if status == errSecSuccess, let data = dataTypeRef as? Data {
            return String(data: data, encoding: .utf8)
        }

        return nil
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]

        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Error Types

enum AuthError: Error, LocalizedError {
    case notImplemented
    case simulatorNotSupported
    case userCancelled
    case networkError
    case invalidResponse
    case invalidPhoneNumber
    case invalidVerificationCode
    case verificationCodeExpired
    case wechatNotInstalled
    case wechatLoginFailed

    var errorDescription: String? {
        switch self {
        case .notImplemented:
            return "该登录方式暂未实现"
        case .simulatorNotSupported:
            return "模拟器不支持此登录方式，请使用测试登录"
        case .userCancelled:
            return "用户取消了登录"
        case .networkError:
            return "网络连接失败，请检查网络设置"
        case .invalidResponse:
            return "服务器响应无效"
        case .invalidPhoneNumber:
            return "手机号格式不正确"
        case .invalidVerificationCode:
            return "验证码格式不正确"
        case .verificationCodeExpired:
            return "验证码已过期，请重新获取"
        case .wechatNotInstalled:
            return "未安装微信，请先安装微信"
        case .wechatLoginFailed:
            return "微信登录失败，请重试"
        }
    }
}