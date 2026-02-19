//
//  ChatGPTCloneAppApp.swift
//  ChatGPTCloneApp
//
//  Created by Tazo Gigitashvili on 19.06.25.
//

import SwiftUI

@main
struct ChatGPTCloneAppApp: App {
    @State private var viewModel: ChatViewModel
    
    @MainActor
    init() {
        _viewModel = State(initialValue: ChatViewModel(networkService: GeminiNetworkService()))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ChatView(viewModel: viewModel)
            }
        }
    }
}
