import Foundation
import Combine
import SwiftData

class SyncManager: ObservableObject {
    static let shared = SyncManager()
    
    @Published var syncStatus: SyncStatus = .idle
    @Published var lastSyncTime: Date?
    @Published var syncProgress: Double = 0
    @Published var errorMessage: String?
    
    private let networkService = NetworkService.shared
    private let authService = AuthService()
    private var modelContext: ModelContext?
    private var userDataService: UserDataService?
    private var cancellables = Set<AnyCancellable>()
    private var syncTimer: Timer?
    
    private let deviceId: String = {
        return UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
    }()
    
    private init() {
        setupDeviceInfo()
        startPeriodicSync()
    }
    
    func setup(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.userDataService = UserDataService(modelContext: modelContext)
    }
    
    // MARK: - 设备注册
    
    private func setupDeviceInfo() {
        let deviceInfo = DeviceInfo(
            deviceId: deviceId,
            deviceType: "ios",
            deviceModel: UIDevice.current.model,
            osVersion: UIDevice.current.systemVersion,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
            pushToken: nil // 实际应用中需要获取APNS token
        )
        
        networkService.registerDevice(deviceInfo: deviceInfo)
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    print("设备注册失败: \(error)")
                }
            }, receiveValue: { _ in
                print("设备注册成功")
            })
            .store(in: &cancellables)
    }
    
    // MARK: - 同步操作
    
    func startSync(forceFullSync: Bool = false) {
        guard let userId = authService.getToken(),
              let userDataService = userDataService else {
            errorMessage = "用户未登录"
            return
        }
        
        syncStatus = .syncing
        errorMessage = nil
        
        // 获取同步状态
        networkService.getSyncStatus()
            .flatMap { syncStatus -> AnyPublisher<SyncResult, Error> in
                self.lastSyncTime = syncStatus.lastSyncAt?.toDate()
                
                if forceFullSync || syncStatus.pendingChanges.messages > 0 {
                    // 需要同步，先上传本地数据
                    return self.uploadLocalData(userId: userId, userDataService: userDataService)
                } else {
                    // 没有待同步数据，直接下载服务器数据
                    return self.downloadServerData(since: self.lastSyncTime)
                }
            }
            .sink(receiveCompletion: { [weak self] completion in
                switch completion {
                case .finished:
                    self?.syncStatus = .completed
                    self?.lastSyncTime = Date()
                    self?.syncProgress = 1.0
                    
                    // 同步完成后延迟重置进度
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        self?.syncProgress = 0
                    }
                    
                case .failure(let error):
                    self?.syncStatus = .failed
                    self?.errorMessage = error.localizedDescription
                    print("同步失败: \(error)")
                }
            }, receiveValue: { [weak self] syncResult in
                print("同步完成: \(syncResult.syncedMessages)条消息, \(syncResult.syncedSessions)个会话")
                self?.processSyncResult(syncResult, userId: userId, userDataService: userDataService)
            })
            .store(in: &cancellables)
    }
    
    private func uploadLocalData(userId: String, userDataService: UserDataService) -> AnyPublisher<SyncResult, Error> {
        // 获取本地未同步的数据
        let localSessions = userDataService.getLocalSessions(userId: userId)
        let localMessages = userDataService.getLocalMessages(userId: userId)
        
        let syncData = SyncData(
            sessions: localSessions.map { session in
                LocalSession(
                    localId: session.id,
                    agentId: session.agentId ?? "",
                    title: session.title,
                    lastMessage: session.lastMessage,
                    messageCount: session.messageCount,
                    lastActivityAt: session.lastActivityAt?.iso8601String ?? Date().iso8601String,
                    createdAt: session.createdAt.iso8601String
                )
            },
            messages: localMessages.map { message in
                LocalMessage(
                    localId: message.id,
                    sessionLocalId: message.sessionId ?? "",
                    content: message.content,
                    isUserMessage: message.isUserMessage,
                    sentAt: message.sentAt.iso8601String
                )
            }
        )
        
        return networkService.uploadLocalData(deviceId: deviceId, data: syncData)
    }
    
    private func downloadServerData(since: Date?) -> AnyPublisher<SyncResult, Error> {
        return networkService.downloadServerData(since: since)
            .tryMap { [weak self] response -> SyncResult in
                guard let self = self,
                      let userDataService = self.userDataService,
                      let userId = self.authService.getToken() else {
                    throw SyncError.userNotLoggedIn
                }
                
                // 处理下载的数据
                let processedCount = self.processDownloadedData(
                    sessions: response.sessions,
                    messages: response.messages,
                    userId: userId,
                    userDataService: userDataService
                )
                
                return SyncResult(
                    syncedSessions: processedCount.sessions,
                    syncedMessages: processedCount.messages,
                    conflicts: 0,
                    syncTimestamp: response.syncTimestamp
                )
            }
            .eraseToAnyPublisher()
    }
    
    private func processDownloadedData(sessions: [ChatSession], messages: [ChatMessage], userId: String, userDataService: UserDataService) -> (sessions: Int, messages: Int) {
        var sessionCount = 0
        var messageCount = 0
        
        // 处理会话
        for session in sessions {
            if userDataService.saveServerSession(session, userId: userId) {
                sessionCount += 1
            }
        }
        
        // 处理消息
        for message in messages {
            if userDataService.saveServerMessage(message, userId: userId) {
                messageCount += 1
            }
        }
        
        return (sessionCount, messageCount)
    }
    
    private func processSyncResult(_ result: SyncResult, userId: String, userDataService: UserDataService) {
        // 标记本地数据为已同步
        userDataService.markLocalDataAsSynced(userId: userId)
        
        // 更新同步时间
        if let syncTime = result.syncTimestamp.toDate() {
            userDataService.updateLastSyncTime(userId: userId, time: syncTime)
        }
    }
    
    // MARK: - 自动同步
    
    private func startPeriodicSync() {
        // 每5分钟检查一次同步
        syncTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            self?.checkAndSync()
        }
        
        // 监听应用状态变化
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
    }
    
    @objc private func appDidBecomeActive() {
        // 应用回到前台时同步
        checkAndSync()
    }
    
    @objc private func appWillResignActive() {
        // 应用进入后台前同步
        startSync()
    }
    
    private func checkAndSync() {
        guard authService.getToken() != nil else { return }
        
        // 检查网络状态
        guard NetworkMonitor.shared.isConnected else {
            print("网络未连接，跳过同步")
            return
        }
        
        // 检查电量
        guard UIDevice.current.batteryLevel > 0.2 || UIDevice.current.batteryState == .charging else {
            print("电量不足，跳过同步")
            return
        }
        
        // 开始同步
        startSync()
    }
    
    // MARK: - 冲突解决
    
    func resolveConflict(localData: Any, serverData: Any, resolution: ConflictResolution) {
        // 实现冲突解决逻辑
        switch resolution {
        case .keepLocal:
            // 保留本地数据
            break
        case .keepServer:
            // 使用服务器数据
            break
        case .merge:
            // 合并数据
            break
        }
    }
    
    // MARK: - 手动操作
    
    func forceFullSync() {
        startSync(forceFullSync: true)
    }
    
    func cancelSync() {
        cancellables.forEach { $0.cancel() }
        cancellables.removeAll()
        syncStatus = .idle
    }
    
    func clearLocalData() {
        guard let userId = authService.getToken(),
              let userDataService = userDataService else {
            return
        }
        
        userDataService.clearUserData(userId: userId)
    }
    
    // MARK: - 状态查询
    
    func getSyncStats() -> SyncStats {
        guard let userId = authService.getToken(),
              let userDataService = userDataService else {
            return SyncStats()
        }
        
        return userDataService.getSyncStats(userId: userId)
    }
    
    func hasPendingChanges() -> Bool {
        guard let userId = authService.getToken(),
              let userDataService = userDataService else {
            return false
        }
        
        return userDataService.hasUnsyncedData(userId: userId)
    }
}

// MARK: - 枚举和结构体

enum SyncStatus {
    case idle
    case syncing
    case completed
    case failed
}

enum ConflictResolution {
    case keepLocal
    case keepServer
    case merge
}

enum SyncError: Error {
    case userNotLoggedIn
    case networkUnavailable
    case insufficientBattery
    case syncInProgress
    case dataConflict
}

struct SyncStats {
    var totalMessages: Int = 0
    var syncedMessages: Int = 0
    var totalSessions: Int = 0
    var syncedSessions: Int = 0
    var lastSyncTime: Date?
    var syncSuccessRate: Double = 0
}

// MARK: - 网络监控

class NetworkMonitor {
    static let shared = NetworkMonitor()
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    @Published var isConnected = false
    @Published var connectionType: ConnectionType = .unknown
    
    enum ConnectionType {
        case wifi
        case cellular
        case ethernet
        case unknown
    }
    
    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                self?.updateConnectionType(path)
            }
        }
        monitor.start(queue: queue)
    }
    
    private func updateConnectionType(_ path: NWPath) {
        if path.usesInterfaceType(.wifi) {
            connectionType = .wifi
        } else if path.usesInterfaceType(.cellular) {
            connectionType = .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            connectionType = .ethernet
        } else {
            connectionType = .unknown
        }
    }
}

// MARK: - 扩展UserDataService支持同步

extension UserDataService {
    func getLocalSessions(userId: String) -> [LocalSessionData] {
        // 实现获取本地未同步会话的逻辑
        return []
    }
    
    func getLocalMessages(userId: String) -> [LocalMessageData] {
        // 实现获取本地未同步消息的逻辑
        return []
    }
    
    func saveServerSession(_ session: ChatSession, userId: String) -> Bool {
        // 实现保存服务器会话到本地的逻辑
        return true
    }
    
    func saveServerMessage(_ message: ChatMessage, userId: String) -> Bool {
        // 实现保存服务器消息到本地的逻辑
        return true
    }
    
    func markLocalDataAsSynced(userId: String) {
        // 实现标记本地数据为已同步的逻辑
    }
    
    func updateLastSyncTime(userId: String, time: Date) {
        // 实现更新最后同步时间的逻辑
    }
    
    func clearUserData(userId: String) {
        // 实现清除用户数据的逻辑
    }
    
    func getSyncStats(userId: String) -> SyncStats {
        // 实现获取同步统计的逻辑
        return SyncStats()
    }
    
    func hasUnsyncedData(userId: String) -> Bool {
        // 实现检查是否有未同步数据的逻辑
        return false
    }
}

// MARK: - 数据模型

struct LocalSessionData {
    let id: String
    let agentId: String?
    let title: String?
    let lastMessage: String?
    let messageCount: Int
    let lastActivityAt: Date?
    let createdAt: Date
}

struct LocalMessageData {
    let id: String
    let sessionId: String?
    let content: String
    let isUserMessage: Bool
    let sentAt: Date
}

// MARK: - 日期扩展

extension Date {
    var iso8601String: String {
        let formatter = ISO8601DateFormatter()
        return formatter.string(from: self)
    }
}

extension String {
    func toDate() -> Date? {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: self)
    }
}