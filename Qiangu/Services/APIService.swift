import Foundation

class APIService {
    private let baseURL = "https://api.qiangu.app" // Replace with actual backend URL
    private let session = URLSession.shared

    func fetchAgents() async throws -> [Agent] {
        let url = URL(string: "\(baseURL)/api/agents")!
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode([Agent].self, from: data)
    }

    func fetchAgent(id: String) async throws -> Agent {
        let url = URL(string: "\(baseURL)/api/agents/\(id)")!
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode(Agent.self, from: data)
    }

    func sendMessage(content: String, agentId: String) async throws -> String {
        let url = URL(string: "\(baseURL)/api/chat")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "message": content,
            "agentId": agentId
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }

        let result = try JSONDecoder().decode(ChatResponse.self, from: data)
        return result.reply
    }
}

struct ChatResponse: Codable {
    let reply: String
}

enum APIError: Error, LocalizedError {
    case invalidResponse
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "服务器响应无效"
        case .networkError:
            return "网络连接失败"
        }
    }
}
