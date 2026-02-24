//
//  ChatGPTCloneAppApp.swift
//  ChatGPTCloneApp
//
//  Created by Tazo Gigitashvili on 19.06.25.
//

import SwiftUI
import SwiftData

@main
struct ChatGPTCloneAppApp: App {
    @State private var viewModel: ChatViewModel
    
    @MainActor
    init() {
        _viewModel = State(initialValue: ChatViewModel(networkService: GeminiNetworkService()))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
        .modelContainer(for: [ChatSession.self, ChatMessage.self])
    }
}
