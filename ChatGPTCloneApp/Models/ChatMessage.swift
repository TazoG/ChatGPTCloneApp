import Foundation
import SwiftData

@Model
final class ChatMessage {
    var content: String
    var isUser: Bool
    var timestamp: Date
    var session: ChatSession?

    init(content: String, isUser: Bool, timestamp: Date = Date(), session: ChatSession? = nil) {
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
        self.session = session
    }
}
