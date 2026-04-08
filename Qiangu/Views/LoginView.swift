import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var authService = AuthService()
    @State private var isLoading = false
    @State private var showPhoneLogin = false
    @State private var phoneNumber = ""
    @State private var verificationCode = ""
    @State private var isSendingCode = false
    @State private var countdown = 0
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var selectedLoginType: LoginType? = nil

    enum LoginType {
        case apple, wechat, phone
    }

    var body: some View {
        ZStack {
            // Golden gradient background
            LinearGradient(
                colors: [Color(hex: "#FFF8DC"), Color(hex: "#FFE4B5")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                // Logo and title
                logoSection

                // Login options
                if !showPhoneLogin {
                    loginButtonsSection
                } else {
                    phoneLoginSection
                }

                Spacer()

                // Terms text
                termsText
                    .padding(.bottom, 30)
            }
            .padding(.horizontal, 40)
        }
        .overlay {
            if isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.opacity(0.2))
            }
        }
        .alert("登录错误", isPresented: $showError) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    private var logoSection: some View {
        VStack(spacing: 16) {
            // Logo circle
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#FFD700"), Color(hex: "#FF8F00")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)

                Text("千")
                    .font(.system(size: 50, weight: .bold))
                    .foregroundStyle(.white)
            }

            // App name
            Text("千古")
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#DAA520"), Color(hex: "#B8860B")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            // Tagline
            Text("与AI对话，探索无限可能")
                .font(.title3)
                .foregroundColor(.secondary)
        }
    }

    private var loginButtonsSection: some View {
        VStack(spacing: 16) {
            appleSignInButton

            weChatLoginButton

            phoneLoginButton
            
            // 开发环境测试登录按钮
            #if DEBUG
            testLoginButton
            #endif
        }
    }

    private var appleSignInButton: some View {
        Button {
            selectedLoginType = .apple
            signInWithApple()
        } label: {
            HStack {
                Image(systemName: "apple.logo")
                    .font(.title3)

                Text("使用 Apple 登录")
                    .fontWeight(.medium)
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }

    private var weChatLoginButton: some View {
        Button {
            selectedLoginType = .wechat
            signInWithWeChat()
        } label: {
            HStack {
                Image(systemName: "message.fill")
                    .font(.title3)
                    .foregroundStyle(Color(hex: "#07C160"))

                Text("使用微信登录")
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                Spacer()

                Text("已实现")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(hex: "#07C160").opacity(0.1))
                    .foregroundStyle(Color(hex: "#07C160"))
                    .cornerRadius(8)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }

    private var phoneLoginButton: some View {
        Button {
            showPhoneLogin = true
        } label: {
            HStack {
                Image(systemName: "phone.fill")
                    .font(.title3)
                    .foregroundStyle(Color(hex: "#FFD700"))

                Text("使用手机号登录")
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                Spacer()

                Text("已实现")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(hex: "#FFD700").opacity(0.1))
                    .foregroundStyle(Color(hex: "#B8860B"))
                    .cornerRadius(8)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }
    
    private var phoneLoginSection: some View {
        VStack(spacing: 20) {
            // 返回按钮
            HStack {
                Button {
                    showPhoneLogin = false
                    phoneNumber = ""
                    verificationCode = ""
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title3)
                    Text("返回")
                }
                .foregroundColor(.secondary)
                
                Spacer()
            }
            
            // 标题
            Text("手机号登录")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .center)
            
            // 手机号输入
            VStack(alignment: .leading, spacing: 8) {
                Text("手机号")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text("+86")
                        .foregroundColor(.secondary)
                        .padding(.trailing, 8)
                    
                    TextField("请输入手机号", text: $phoneNumber)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(8)
                }
            }
            
            // 验证码输入
            VStack(alignment: .leading, spacing: 8) {
                Text("验证码")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack {
                    TextField("请输入验证码", text: $verificationCode)
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(8)
                    
                    Button {
                        sendVerificationCode()
                    } label: {
                        if countdown > 0 {
                            Text("\(countdown)s")
                                .foregroundColor(.secondary)
                        } else {
                            Text(isSendingCode ? "发送中..." : "获取验证码")
                                .foregroundColor(Color(hex: "#FFD700"))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .disabled(countdown > 0 || isSendingCode || phoneNumber.isEmpty)
                }
            }
            
            // 登录按钮
            Button {
                selectedLoginType = .phone
                signInWithPhone()
            } label: {
                if isLoading && selectedLoginType == .phone {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#FFD700"))
                        .cornerRadius(12)
                } else {
                    Text("登录")
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#FFD700"))
                        .cornerRadius(12)
                }
            }
            .disabled(isLoading || phoneNumber.isEmpty || verificationCode.isEmpty)
            
            // 测试验证码提示
            #if DEBUG
            Text("测试验证码：123456")
                .font(.caption)
                .foregroundColor(.secondary)
            #endif
        }
        .padding()
        .background(Color.white.opacity(0.9))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    #if DEBUG
    private var testLoginButton: some View {
        Button {
            selectedLoginType = nil
            testLogin()
        } label: {
            HStack {
                Image(systemName: "testtube.2")
                    .font(.title3)
                    .foregroundStyle(Color.blue)

                Text("测试登录（开发模式）")
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                Spacer()

                Text("模拟器专用")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .foregroundStyle(Color.blue)
                    .cornerRadius(8)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }
    #endif

    private var termsText: some View {
        Text("登录即表示同意《用户协议》和《隐私政策》")
            .font(.caption)
            .foregroundColor(.secondary)
    }

    // MARK: - Login Methods
    
    private func signInWithApple() {
        isLoading = true
        
        #if DEBUG
        print("🔍 LoginView: 开始Apple登录...")
        print("🔍 LoginView: 当前appState.isLoggedIn = \(appState.isLoggedIn)")
        #endif

        authService.signInWithApple { result in
            DispatchQueue.main.async {
                isLoading = false
                handleAuthResult(result, loginType: .apple)
            }
        }
    }
    
    private func signInWithWeChat() {
        isLoading = true
        
        #if DEBUG
        print("🔍 LoginView: 开始微信登录...")
        print("🔍 LoginView: 当前appState.isLoggedIn = \(appState.isLoggedIn)")
        #endif

        authService.signInWithWeChat { result in
            DispatchQueue.main.async {
                isLoading = false
                handleAuthResult(result, loginType: .wechat)
            }
        }
    }
    
    private func signInWithPhone() {
        isLoading = true
        
        #if DEBUG
        print("🔍 LoginView: 开始手机号登录...")
        print("🔍 LoginView: 手机号: \(phoneNumber), 验证码: \(verificationCode)")
        #endif

        authService.signInWithPhone(phone: phoneNumber, verificationCode: verificationCode) { result in
            DispatchQueue.main.async {
                isLoading = false
                handleAuthResult(result, loginType: .phone)
            }
        }
    }
    
    private func sendVerificationCode() {
        isSendingCode = true
        
        authService.sendVerificationCode(phone: phoneNumber) { result in
            DispatchQueue.main.async {
                isSendingCode = false
                
                switch result {
                case .success:
                    #if DEBUG
                    print("✅ 验证码发送成功")
                    #endif
                    // 开始倒计时
                    countdown = 60
                    startCountdown()
                    
                case .failure(let error):
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
    
    private func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if countdown > 0 {
                countdown -= 1
            } else {
                timer.invalidate()
            }
        }
    }
    
    #if DEBUG
    private func testLogin() {
        isLoading = true
        print("🔍 LoginView: 开始测试登录...")
        print("🔍 LoginView: 当前appState.isLoggedIn = \(appState.isLoggedIn)")
        
        authService.testLogin { result in
            DispatchQueue.main.async {
                isLoading = false
                handleAuthResult(result, loginType: nil)
            }
        }
    }
    #endif
    
    private func handleAuthResult(_ result: Result<AuthResult, Error>, loginType: LoginType?) {
        switch result {
        case .success(let authResult):
            #if DEBUG
            print("✅ LoginView: \(loginTypeDescription(loginType))登录成功")
            print("   用户ID: \(authResult.userId)")
            print("   Token: \(authResult.token)")
            if let email = authResult.email { print("   邮箱: \(email)") }
            if let displayName = authResult.displayName { print("   姓名: \(displayName)") }
            #endif
            
            // 保存token并标记为已登录
            authService.saveToken(authResult.token)
            authService.saveRefreshToken(authResult.refreshToken)
            
            // 登录成功，显示Agent列表
            appState.login(
                userId: authResult.userId,
                email: authResult.email,
                displayName: authResult.displayName
            )
            
            // 重置手机登录表单
            if loginType == .phone {
                showPhoneLogin = false
                phoneNumber = ""
                verificationCode = ""
            }
            
        case .failure(let error):
            #if DEBUG
            print("❌ LoginView: \(loginTypeDescription(loginType))登录失败: \(error.localizedDescription)")
            #endif
            
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    private func loginTypeDescription(_ loginType: LoginType?) -> String {
        switch loginType {
        case .apple: return "Apple"
        case .wechat: return "微信"
        case .phone: return "手机号"
        case nil: return "测试"
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    LoginView()
        .environmentObject(AppState.shared)
}