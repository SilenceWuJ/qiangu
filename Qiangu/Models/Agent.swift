import Foundation

struct Agent: Identifiable, Codable {
    let id: String
    let name: String
    let avatar: URL?
    let description: String
    let greeting: String?
    let systemPrompt: String?
    let apiEndpoint: URL?
}
