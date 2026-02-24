import Foundation
import SwiftData

@Model
final class ChatSession {
    @Relationship(inverse: \ChatMessage.session)
    var messages: [ChatMessage] = []
    var title: String
    var timestamp: Date

    init(title: String = "", timestamp: Date = Date(), messages: [ChatMessage] = []) {
        self.title = title
        self.timestamp = timestamp
        self.messages = messages
    }
}
