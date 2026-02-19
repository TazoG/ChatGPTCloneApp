//
//  ChatViewModel.swift
//  ChatGPTCloneApp
//
//  Created by Tazo Gigitashvili on 19.06.25.
//

import Foundation
import Observation

@MainActor
@Observable
final class ChatViewModel {
    var messages: [Message] = []
    var isLoading: Bool = false
    var error: IdentifiableError?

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

    func sendMessage(_ text: String) async {
        guard !text.isBlank else { return }

        let userMessage = Message(isUser: true, content: text)
        messages.append(userMessage)
        isLoading = true
        error = nil

        do {
            let response = try await networkService.sendMessage(text)
            let geminiMessage = Message(isUser: false, content: response)
            messages.append(geminiMessage)
        } catch {
            self.error = IdentifiableError(message: error.localizedDescription)
        }
        isLoading = false
    }
}
