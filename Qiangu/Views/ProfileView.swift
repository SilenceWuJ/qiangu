import SwiftUI
import SwiftData

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingLogoutAlert = false
    @State private var showingDeleteAlert = false
    @State private var showingStats = false
    @State private var userStats: UserStats?
    @State private var systemStats: SystemStats?
    
    var body: some View {
        NavigationStack {
            List {
                // 用户信息部分
                userInfoSection
                
                // 登录信息部分
                loginInfoSection
                
                // 统计信息部分
                statsSection
                
                // 操作部分
                actionsSection
            }
            .navigationTitle("用户资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
            .alert("确认登出", isPresented: $showingLogoutAlert) {
                Button("取消", role: .cancel) { }
                Button("登出", role: .destructive) {
                    logout()
                }
            } message: {
                Text("确定要退出登录吗？")
            }
            .alert("删除账户", isPresented: $showingDeleteAlert) {
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    deleteAccount()
                }
            } message: {
                Text("确定要删除账户吗？此操作不可撤销，所有数据将被永久删除。")
            }
            .sheet(isPresented: $showingStats) {
                StatsDetailView(stats: userStats, systemStats: systemStats)
            }
            .onAppear {
                loadStats()
            }
        }
    }
    
    private var userInfoSection: some View {
        Section {
            HStack {
                // 用户头像
                Circle()
                    .fill(Color(hex: appState.currentUser?.loginTypeColor ?? "#8E8E93"))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: appState.currentUser?.loginTypeIcon ?? "person.circle")
                            .font(.title)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(appState.currentUser?.displayInfo ?? "未知用户")
                        .font(.headline)
                    
                    if let email = appState.currentUser?.email, !email.isEmpty {
                        Text(email)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if let phone = appState.currentUser?.phone, !phone.isEmpty {
                        Text(phone)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.leading, 8)
                
                Spacer()
            }
            .padding(.vertical, 8)
        } header: {
            Text("基本信息")
        }
    }
    
    private var loginInfoSection: some View {
        Section {
            HStack {
                Label("登录方式", systemImage: appState.currentUser?.loginTypeIcon ?? "person.circle")
                Spacer()
                Text(loginTypeText)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Label("用户ID", systemImage: "number")
                Spacer()
                Text(appState.currentUser?.userId.prefix(12) ?? "未知")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let createdAt = appState.currentUser?.createdAt {
                HStack {
                    Label("注册时间", systemImage: "calendar.badge.plus")
                    Spacer()
                    Text(createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if let lastLoginAt = appState.currentUser?.lastLoginAt {
                HStack {
                    Label("最后登录", systemImage: "clock.arrow.circlepath")
                    Spacer()
                    Text(lastLoginAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        } header: {
            Text("登录信息")
        }
    }
    
    private var statsSection: some View {
        Section {
            if let stats = userStats {
                Button {
                    showingStats = true
                } label: {
                    HStack {
                        Label("使用统计", systemImage: "chart.bar.fill")
                        Spacer()
                        Text("查看详情")
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        StatItemView(
                            icon: "message.fill",
                            title: "消息总数",
                            value: "\(stats.totalMessages)",
                            color: .blue
                        )
                        
                        Spacer()
                        
                        StatItemView(
                            icon: "person.2.fill",
                            title: "使用Agent",
                            value: "\(stats.totalAgents)",
                            color: .green
                        )
                    }
                    
                    if let favoriteAgent = stats.favoriteAgent {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("最常使用: \(favoriteAgent)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        } header: {
            Text("使用统计")
        }
    }
    
    private var actionsSection: some View {
        Section {
            Button(role: .destructive) {
                showingLogoutAlert = true
            } label: {
                Label("退出登录", systemImage: "rectangle.portrait.and.arrow.right")
                    .foregroundColor(.red)
            }
            
            Button(role: .destructive) {
                showingDeleteAlert = true
            } label: {
                Label("删除账户", systemImage: "trash")
                    .foregroundColor(.red)
            }
        }
    }
    
    private var loginTypeText: String {
        switch appState.currentUser?.loginType {
        case "apple": return "Apple 登录"
        case "wechat": return "微信登录"
        case "phone": return "手机号登录"
        case "test": return "测试登录"
        default: return "未知登录方式"
        }
    }
    
    private func loadStats() {
        if let userId = appState.currentUser?.userId {
            let userDataService = UserDataService(modelContext: modelContext)
            userStats = userDataService.getUserStats(userId: userId)
            systemStats = userDataService.getSystemStats()
        }
    }
    
    private func logout() {
        appState.logout()
        dismiss()
    }
    
    private func deleteAccount() {
        if let userId = appState.currentUser?.userId {
            let userDataService = UserDataService(modelContext: modelContext)
            if userDataService.deleteUser(userId: userId) {
                appState.logout()
                dismiss()
            }
        }
    }
}

// MARK: - 统计详情视图

struct StatsDetailView: View {
    let stats: UserStats?
    let systemStats: SystemStats?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                if let stats = stats {
                    userStatsSection(stats)
                }
                
                if let systemStats = systemStats {
                    systemStatsSection(systemStats)
                }
            }
            .navigationTitle("详细统计")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func userStatsSection(_ stats: UserStats) -> some View {
        Section("个人统计") {
            StatRowView(
                icon: "message.fill",
                title: "消息总数",
                value: "\(stats.totalMessages)",
                color: .blue
            )
            
            StatRowView(
                icon: "person.2.fill",
                title: "使用Agent数量",
                value: "\(stats.totalAgents)",
                color: .green
            )
            
            StatRowView(
                icon: "star.fill",
                title: "最常使用的Agent",
                value: stats.favoriteAgent ?? "无",
                color: .yellow
            )
            
            StatRowView(
                icon: "clock.fill",
                title: "最后活跃时间",
                value: stats.lastActiveDate.formatted(date: .abbreviated, time: .shortened),
                color: .purple
            )
        }
    }
    
    private func systemStatsSection(_ stats: SystemStats) -> some View {
        Section("系统统计") {
            StatRowView(
                icon: "person.3.fill",
                title: "总用户数",
                value: "\(stats.totalUsers)",
                color: .orange
            )
            
            StatRowView(
                icon: "person.fill.checkmark",
                title: "活跃用户数",
                value: "\(stats.activeUsers)",
                color: .green
            )
            
            StatRowView(
                icon: "chart.pie.fill",
                title: "活跃率",
                value: "\(String(format: "%.1f", stats.activeRate * 100))%",
                color: .blue
            )
            
            StatRowView(
                icon: "message.badge.fill",
                title: "总消息数",
                value: "\(stats.totalMessages)",
                color: .purple
            )
            
            StatRowView(
                icon: "number",
                title: "平均消息/用户",
                value: String(format: "%.1f", stats.averageMessagesPerUser),
                color: .red
            )
            
            // 登录方式统计
            ForEach(Array(stats.loginTypeStats.keys.sorted()), id: \.self) { loginType in
                StatRowView(
                    icon: loginTypeIcon(for: loginType),
                    title: loginTypeText(for: loginType),
                    value: "\(stats.loginTypeStats[loginType] ?? 0)",
                    color: loginTypeColor(for: loginType)
                )
            }
        }
    }
    
    private func loginTypeIcon(for type: String) -> String {
        switch type {
        case "apple": return "apple.logo"
        case "wechat": return "message.fill"
        case "phone": return "phone.fill"
        case "test": return "testtube.2"
        default: return "person.circle"
        }
    }
    
    private func loginTypeText(for type: String) -> String {
        switch type {
        case "apple": return "Apple 登录"
        case "wechat": return "微信登录"
        case "phone": return "手机号登录"
        case "test": return "测试登录"
        default: return type
        }
    }
    
    private func loginTypeColor(for type: String) -> Color {
        switch type {
        case "apple": return .black
        case "wechat": return Color(hex: "#07C160")
        case "phone": return Color(hex: "#FFD700")
        case "test": return .blue
        default: return .gray
        }
    }
}

// MARK: - 统计行视图

struct StatRowView: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
            
            Spacer()
            
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - 统计项目视图

struct StatItemView: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 预览

#Preview {
    let appState = AppState.shared
    appState.login(userId: "test_user_123", email: "test@example.com", displayName: "测试用户", loginType: "apple")
    
    return ProfileView()
        .environmentObject(appState)
        .modelContainer(for: [User.self, Message.self, Agent.self], inMemory: true)
}