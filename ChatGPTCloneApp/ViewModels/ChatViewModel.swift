//
//  ChatViewModel.swift
//  ChatGPTCloneApp
//
//  Created by Tazo Gigitashvili on 19.06.25.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class ChatViewModel {
    var messages: [Message] = []
    var isLoading: Bool = false
    var error: IdentifiableError?
    var modelContext: ModelContext?
    var currentSession: ChatSession?
    private var currentTask: Task<Void, Never>?

    private let networkService: NetworkService

    init(networkService: NetworkService) {
        self.networkService = networkService
    }

//    func testModels() async {
//        do {
//            try await (networkService as? GeminiNetworkService)?.fetchAvailableModels()
//        } catch {
//            self.error = IdentifiableError(message: error.localizedDescription)
//        }
//    }

    func startNewSession() {
        guard let ctx = modelContext else { return }
        let session = ChatSession(title: "", timestamp: Date())
        ctx.insert(session)
        do {
            try ctx.save()
        } catch {
            self.error = IdentifiableError(message: "Failed to save session: \(error.localizedDescription)")
            return
        }
        currentSession = session
        messages = []
    }

    func load(session: ChatSession?) {
        currentSession = session
        if let s = session {
            let sorted = s.messages.sorted { $0.timestamp < $1.timestamp }
            messages = sorted.map { Message(isUser: $0.isUser, content: $0.content) }
        } else {
            messages = []
        }
    }

    func sendMessage(_ text: String) async {
        currentTask?.cancel()
        
        guard !text.isBlank else { return }

        let userMessage = Message(isUser: true, content: text)
        messages.append(userMessage)
        isLoading = true
        error = nil
        ensureSessionIfNeeded(firstMessageText: text)
        persistMessage(text: text, isUser: true)

        let task = Task {
            do {
                let response = try await networkService.sendMessage(text)
                guard !Task.isCancelled else { return }
                let geminiMessage = Message(isUser: false, content: response)
                messages.append(geminiMessage)
                persistMessage(text: response, isUser: false)
            } catch {
                guard !Task.isCancelled else { return }
                self.error = IdentifiableError(message: error.localizedDescription)
            }
            isLoading = false
        }
        currentTask = task
        await task.value
    }

    private func ensureSessionIfNeeded(firstMessageText: String) {
        if currentSession == nil {
            startNewSession()
        }
        if let session = currentSession, session.title.isEmpty {
            let trimmed = firstMessageText.trimmingCharacters(in: .whitespacesAndNewlines)
            let prefix = String(trimmed.prefix(30))
            session.title = prefix
            do {
                try modelContext?.save()
            } catch {
                self.error = IdentifiableError(message: "Failed to save title: \(error.localizedDescription)")
            }
        }
    }

    private func persistMessage(text: String, isUser: Bool) {
        guard let ctx = modelContext, let session = currentSession else { return }
        let item = ChatMessage(content: text, isUser: isUser, timestamp: Date(), session: session)
        ctx.insert(item)
        do {
            try ctx.save()
        } catch {
            self.error = IdentifiableError(message: "Failed to save message: \(error.localizedDescription)")
        }
    }
}
