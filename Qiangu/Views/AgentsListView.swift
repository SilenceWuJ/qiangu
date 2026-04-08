import SwiftUI

struct AgentsListView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingProfile = false
    @State private var showingLogoutAlert = false

    @State private var agents: [Agent] = [
        Agent(
            id: "zhangxuefeng",
            name: "张雪峰",
            avatar: nil,
            description: "考研指导专家，帮你规划学业和职业发展",
            greeting: "你好！我是张雪峰，关于考研、专业选择、职业规划的问题都可以问我。",
            systemPrompt: nil,
            apiEndpoint: nil
        ),
        Agent(
            id: "career-advisor",
            name: "职业规划师",
            avatar: nil,
            description: "专业职业发展建议，帮你找到理想工作",
            greeting: "你好！我可以帮你分析职业发展方向，提供求职建议。",
            systemPrompt: nil,
            apiEndpoint: nil
        ),
        Agent(
            id: "study-coach",
            name: "学习教练",
            avatar: nil,
            description: "高效学习方法指导，提升学习效率",
            greeting: "你好！我可以教你高效的学习方法，帮你提升学习效率。",
            systemPrompt: nil,
            apiEndpoint: nil
        )
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                // Golden background
                Color(hex: "#FFF8DC")
                    .ignoresSafeArea()

                VStack {
                    // Header
                    header

                    // Agents list
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(agents) { agent in
                                AgentCard(agent: agent)
                            }
                            
                            // 退出登录卡片
                            logoutCard
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("选择助手")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    userProfileButton
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    quickLogoutButton
                }
            }
            .sheet(isPresented: $showingProfile) {
                ProfileView()
            }
            .alert("确认退出登录", isPresented: $showingLogoutAlert) {
                Button("取消", role: .cancel) { }
                Button("退出", role: .destructive) {
                    logout()
                }
            } message: {
                Text("确定要退出登录吗？退出后需要重新登录才能使用应用。")
            }
        }
    }

    private var userProfileButton: some View {
        Button {
            showingProfile = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: appState.currentUser?.loginTypeIcon ?? "person.circle")
                    .foregroundColor(Color(hex: appState.currentUser?.loginTypeColor ?? "#8E8E93"))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(appState.currentUser?.displayInfo ?? "用户")
                        .font(.caption)
                        .foregroundColor(.primary)
                    
                    Text(loginTypeText)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.white.opacity(0.8))
            .cornerRadius(12)
        }
    }

    private var quickLogoutButton: some View {
        Button {
            showingLogoutAlert = true
        } label: {
            Image(systemName: "rectangle.portrait.and.arrow.right")
                .foregroundColor(.red)
                .font(.title3)
        }
    }
    
    private var logoutCard: some View {
        Button {
            showingLogoutAlert = true
        } label: {
            HStack(spacing: 16) {
                // 退出图标
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.title2)
                        .foregroundColor(.red)
                }
                
                // 退出信息
                VStack(alignment: .leading, spacing: 4) {
                    Text("退出登录")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Text("退出当前账户，需要重新登录")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // 箭头
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private func logout() {
        appState.logout()
    }

    private var header: some View {
        VStack(spacing: 12) {
            Text("千古")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#FFD700"), Color(hex: "#FF8F00")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("与AI助手对话，探索无限可能")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 20)
        .padding(.bottom, 10)
    }
    
    private var loginTypeText: String {
        switch appState.currentUser?.loginType {
        case "apple": return "Apple登录"
        case "wechat": return "微信登录"
        case "phone": return "手机登录"
        case "test": return "测试登录"
        default: return "未知"
        }
    }
}

struct AgentCard: View {
    let agent: Agent

    var body: some View {
        NavigationLink(destination: ChatView(agent: agent)) {
            HStack(spacing: 16) {
                // Agent avatar
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#FFD700"), Color(hex: "#FF8F00")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)

                    if let avatar = agent.avatar {
                        Image(avatar)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(Circle())
                    } else {
                        Text(String(agent.name.prefix(1)))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                }

                // Agent info
                VStack(alignment: .leading, spacing: 4) {
                    Text(agent.name)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(agent.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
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
    let appState = AppState.shared
    appState.login(userId: "test_user_123", email: "test@example.com", displayName: "测试用户", loginType: "apple")
    
    return AgentsListView()
        .environmentObject(appState)
}