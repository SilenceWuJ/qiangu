import Foundation
import Combine

class NetworkService {
    static let shared = NetworkService()
    
    private let baseURL = "https://api.qiangu.com/v1"
    private let authService = AuthService()
    private var cancellables = Set<AnyCancellable>()
    
    private init() {}
    
    // MARK: - 认证相关
    
    func appleLogin(identityToken: String, authorizationCode: String, userIdentifier: String, email: String?, fullName: String?) -> AnyPublisher<AuthResponse, Error> {
        let request = AppleLoginRequest(
            identityToken: identityToken,
            authorizationCode: authorizationCode,
            userIdentifier: userIdentifier,
            email: email,
            fullName: fullName
        )
        
        return post("/auth/apple", body: request)
            .tryMap { (response: APIResponse<AuthResponse>) in
                // 保存token
                if let token = response.data?.token {
                    self.authService.saveToken(token)
                }
                return response.data ?? AuthResponse(token: "", refreshToken: "", user: nil)
            }
            .eraseToAnyPublisher()
    }
    
    func refreshToken() -> AnyPublisher<String, Error> {
        guard let refreshToken = authService.getRefreshToken() else {
            return Fail(error: NetworkError.noRefreshToken).eraseToAnyPublisher()
        }
        
        let request = RefreshTokenRequest(refreshToken: refreshToken)
        return post("/auth/refresh", body: request)
            .tryMap { (response: APIResponse<AuthResponse>) in
                if let token = response.data?.token {
                    self.authService.saveToken(token)
                    return token
                }
                throw NetworkError.invalidResponse
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - 用户相关
    
    func getUserProfile() -> AnyPublisher<UserProfile, Error> {
        return get("/users/me")
            .tryMap { (response: APIResponse<UserProfile>) in
                guard let profile = response.data else {
                    throw NetworkError.invalidResponse
                }
                return profile
            }
            .eraseToAnyPublisher()
    }
    
    func updateUserProfile(displayName: String?, avatarUrl: String?) -> AnyPublisher<UserProfile, Error> {
        let request = UpdateUserRequest(displayName: displayName, avatarUrl: avatarUrl)
        return put("/users/me", body: request)
            .tryMap { (response: APIResponse<UserProfile>) in
                guard let profile = response.data else {
                    throw NetworkError.invalidResponse
                }
                return profile
            }
            .eraseToAnyPublisher()
    }
    
    func updateUserPreferences(preferences: UserPreferences) -> AnyPublisher<UserPreferences, Error> {
        return put("/users/me/preferences", body: preferences)
            .tryMap { (response: APIResponse<UserPreferences>) in
                guard let prefs = response.data else {
                    throw NetworkError.invalidResponse
                }
                return prefs
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Agent相关
    
    func getAgents(category: String? = nil, featured: Bool? = nil, search: String? = nil) -> AnyPublisher<[Agent], Error> {
        var queryItems: [URLQueryItem] = []
        if let category = category { queryItems.append(URLQueryItem(name: "category", value: category)) }
        if let featured = featured { queryItems.append(URLQueryItem(name: "featured", value: featured ? "true" : "false")) }
        if let search = search { queryItems.append(URLQueryItem(name: "search", value: search)) }
        
        return get("/agents", queryItems: queryItems)
            .tryMap { (response: APIResponse<AgentListResponse>) in
                return response.data?.agents ?? []
            }
            .eraseToAnyPublisher()
    }
    
    func getAgentDetail(agentId: String) -> AnyPublisher<Agent, Error> {
        return get("/agents/\(agentId)")
            .tryMap { (response: APIResponse<Agent>) in
                guard let agent = response.data else {
                    throw NetworkError.resourceNotFound
                }
                return agent
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - 聊天相关
    
    func getChatSessions(agentId: String? = nil, active: Bool? = nil) -> AnyPublisher<[ChatSession], Error> {
        var queryItems: [URLQueryItem] = []
        if let agentId = agentId { queryItems.append(URLQueryItem(name: "agent_id", value: agentId)) }
        if let active = active { queryItems.append(URLQueryItem(name: "active", value: active ? "true" : "false")) }
        
        return get("/chat/sessions", queryItems: queryItems)
            .tryMap { (response: APIResponse<ChatSessionListResponse>) in
                return response.data?.sessions ?? []
            }
            .eraseToAnyPublisher()
    }
    
    func createChatSession(agentId: String, title: String? = nil) -> AnyPublisher<ChatSession, Error> {
        let request = CreateSessionRequest(agentId: agentId, title: title)
        return post("/chat/sessions", body: request)
            .tryMap { (response: APIResponse<CreateSessionResponse>) in
                guard let session = response.data?.session else {
                    throw NetworkError.invalidResponse
                }
                return session
            }
            .eraseToAnyPublisher()
    }
    
    func getSessionMessages(sessionId: String, before: Date? = nil, limit: Int = 50) -> AnyPublisher<[ChatMessage], Error> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        if let before = before {
            let formatter = ISO8601DateFormatter()
            queryItems.append(URLQueryItem(name: "before", value: formatter.string(from: before)))
        }
        
        return get("/chat/sessions/\(sessionId)/messages", queryItems: queryItems)
            .tryMap { (response: APIResponse<MessageListResponse>) in
                return response.data?.messages ?? []
            }
            .eraseToAnyPublisher()
    }
    
    func sendMessage(sessionId: String, content: String, messageType: MessageType = .text) -> AnyPublisher<SendMessageResponse, Error> {
        let request = SendMessageRequest(content: content, messageType: messageType)
        return post("/chat/sessions/\(sessionId)/messages", body: request)
            .tryMap { (response: APIResponse<SendMessageResponse>) in
                guard let data = response.data else {
                    throw NetworkError.invalidResponse
                }
                return data
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - 同步相关
    
    func registerDevice(deviceInfo: DeviceInfo) -> AnyPublisher<DeviceRegistration, Error> {
        return post("/sync/devices", body: deviceInfo)
            .tryMap { (response: APIResponse<DeviceRegistration>) in
                guard let registration = response.data else {
                    throw NetworkError.invalidResponse
                }
                return registration
            }
            .eraseToAnyPublisher()
    }
    
    func getSyncStatus() -> AnyPublisher<SyncStatus, Error> {
        return get("/sync/status")
            .tryMap { (response: APIResponse<SyncStatus>) in
                guard let status = response.data else {
                    throw NetworkError.invalidResponse
                }
                return status
            }
            .eraseToAnyPublisher()
    }
    
    func uploadLocalData(deviceId: String, data: SyncData) -> AnyPublisher<SyncResult, Error> {
        let request = UploadSyncRequest(deviceId: deviceId, syncType: "full", data: data)
        return post("/sync/upload", body: request)
            .tryMap { (response: APIResponse<SyncResult>) in
                guard let result = response.data else {
                    throw NetworkError.invalidResponse
                }
                return result
            }
            .eraseToAnyPublisher()
    }
    
    func downloadServerData(since: Date? = nil) -> AnyPublisher<DownloadSyncResponse, Error> {
        var queryItems: [URLQueryItem] = []
        if let since = since {
            let formatter = ISO8601DateFormatter()
            queryItems.append(URLQueryItem(name: "since", value: formatter.string(from: since)))
        }
        
        return get("/sync/download", queryItems: queryItems)
            .tryMap { (response: APIResponse<DownloadSyncResponse>) in
                guard let data = response.data else {
                    throw NetworkError.invalidResponse
                }
                return data
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - 私有方法
    
    private func get<T: Decodable>(_ path: String, queryItems: [URLQueryItem] = []) -> AnyPublisher<APIResponse<T>, Error> {
        return request(method: "GET", path: path, queryItems: queryItems)
    }
    
    private func post<T: Decodable, U: Encodable>(_ path: String, body: U) -> AnyPublisher<APIResponse<T>, Error> {
        return request(method: "POST", path: path, body: body)
    }
    
    private func put<T: Decodable, U: Encodable>(_ path: String, body: U) -> AnyPublisher<APIResponse<T>, Error> {
        return request(method: "PUT", path: path, body: body)
    }
    
    private func request<T: Decodable>(method: String, path: String, queryItems: [URLQueryItem] = [], body: Encodable? = nil) -> AnyPublisher<APIResponse<T>, Error> {
        guard let url = buildURL(path: path, queryItems: queryItems) else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // 添加认证头
        if let token = authService.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // 添加请求体
        if let body = body {
            do {
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                return Fail(error: error).eraseToAnyPublisher()
            }
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }
                
                // 检查HTTP状态码
                if !(200...299).contains(httpResponse.statusCode) {
                    if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                        throw NetworkError.apiError(errorResponse.error)
                    }
                    throw NetworkError.httpError(statusCode: httpResponse.statusCode)
                }
                
                // 解析响应
                let apiResponse = try JSONDecoder().decode(APIResponse<T>.self, from: data)
                if !apiResponse.success {
                    throw NetworkError.apiError(apiResponse.error ?? APIError(code: "UNKNOWN", message: "未知错误"))
                }
                
                return apiResponse
            }
            .retry(1) // 重试一次
            .eraseToAnyPublisher()
    }
    
    private func buildURL(path: String, queryItems: [URLQueryItem]) -> URL? {
        var components = URLComponents(string: baseURL + path)
        if !queryItems.isEmpty {
            components?.queryItems = queryItems
        }
        return components?.url
    }
}

// MARK: - 数据模型

struct APIResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T?
    let error: NetworkAPIError?
}

struct APIErrorResponse: Decodable {
    let success: Bool
    let error: NetworkAPIError
}

struct NetworkAPIError: Decodable, Error {
    let code: String
    let message: String
    let details: String?
    let timestamp: String?
}

// 认证相关
struct AppleLoginRequest: Encodable {
    let identityToken: String
    let authorizationCode: String
    let userIdentifier: String
    let email: String?
    let fullName: String?
}

struct RefreshTokenRequest: Encodable {
    let refreshToken: String
}

struct AuthResponse: Decodable {
    let token: String
    let refreshToken: String
    let user: UserProfile?
}

// 用户相关
struct UserProfile: Decodable {
    let id: String
    let authProvider: String
    let email: String?
    let phone: String?
    let displayName: String?
    let avatarUrl: String?
    let isVerified: Bool
    let lastLoginAt: String?
    let createdAt: String
    let profile: UserProfileDetail?
    let preferences: UserPreferences?
}

struct UserProfileDetail: Decodable {
    let gender: String?
    let birthDate: String?
    let location: String?
    let bio: String?
    let educationLevel: String?
    let occupation: String?
}

struct UpdateUserRequest: Encodable {
    let displayName: String?
    let avatarUrl: String?
}

// Agent相关
struct AgentListResponse: Decodable {
    let agents: [Agent]
    let pagination: Pagination
}

struct Pagination: Decodable {
    let total: Int
    let page: Int
    let limit: Int
    let totalPages: Int
}

// 聊天相关
struct ChatSession: Decodable, Identifiable {
    let id: String
    let agentId: String
    let agentName: String?
    let title: String?
    let lastMessage: String?
    let messageCount: Int
    let isActive: Bool
    let isPinned: Bool
    let lastActivityAt: String
    let createdAt: String
}

struct ChatSessionListResponse: Decodable {
    let sessions: [ChatSession]
}

struct CreateSessionRequest: Encodable {
    let agentId: String
    let title: String?
}

struct CreateSessionResponse: Decodable {
    let session: ChatSession
    let greeting: String?
}

struct ChatMessage: Decodable, Identifiable {
    let id: String
    let content: String
    let messageType: String
    let isUserMessage: Bool
    let agentId: String?
    let modelUsed: String?
    let tokensUsed: Int?
    let sentAt: String
    let readAt: String?
}

struct MessageListResponse: Decodable {
    let messages: [ChatMessage]
    let hasMore: Bool
    let nextCursor: String?
}

struct SendMessageRequest: Encodable {
    let content: String
    let messageType: String
}

struct SendMessageResponse: Decodable {
    let userMessage: ChatMessage
    let aiResponse: ChatMessage
}

// 同步相关
struct DeviceInfo: Encodable {
    let deviceId: String
    let deviceType: String
    let deviceModel: String?
    let osVersion: String?
    let appVersion: String?
    let pushToken: String?
}

struct DeviceRegistration: Decodable {
    let deviceId: String
    let registeredAt: String
}

struct SyncStatusResponse: Decodable {
    let lastSyncAt: String?
    let devices: [SyncDevice]
    let pendingChanges: PendingChanges
}

struct SyncDevice: Decodable {
    let deviceId: String
    let deviceType: String
    let lastSyncAt: String?
    let syncStatus: String
}

struct PendingChanges: Decodable {
    let messages: Int
    let sessions: Int
}

struct SyncData: Encodable {
    let sessions: [LocalSession]
    let messages: [LocalMessage]
}

struct LocalSession: Encodable {
    let localId: String
    let agentId: String
    let title: String?
    let lastMessage: String?
    let messageCount: Int
    let lastActivityAt: String
    let createdAt: String
}

struct LocalMessage: Encodable {
    let localId: String
    let sessionLocalId: String
    let content: String
    let isUserMessage: Bool
    let sentAt: String
}

struct UploadSyncRequest: Encodable {
    let deviceId: String
    let syncType: String
    let data: SyncData
}

struct SyncResult: Decodable {
    let syncedSessions: Int
    let syncedMessages: Int
    let conflicts: Int
    let syncTimestamp: String
}

struct DownloadSyncResponse: Decodable {
    let sessions: [ChatSession]
    let messages: [ChatMessage]
    let syncTimestamp: String
    let hasMore: Bool
}

// 枚举
enum MessageType: String, Encodable {
    case text = "text"
    case image = "image"
    case audio = "audio"
    case file = "file"
}

enum NetworkError: Error {
    case invalidURL
    case noRefreshToken
    case invalidResponse
    case resourceNotFound
    case httpError(statusCode: Int)
    case apiError(APIError)
    case networkError(Error)
}

// MARK: - 扩展AuthService支持刷新Token

extension AuthService {
    private let refreshTokenKey = "qiangu_refresh_token"
    
    func saveRefreshToken(_ token: String) {
        KeychainHelper.save(key: refreshTokenKey, data: token)
    }
    
    func getRefreshToken() -> String? {
        return KeychainHelper.load(key: refreshTokenKey)
    }
    
    func clearRefreshToken() {
        KeychainHelper.delete(key: refreshTokenKey)
    }
}