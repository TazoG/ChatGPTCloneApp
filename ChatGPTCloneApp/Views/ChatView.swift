//
//  ChatView.swift
//  ChatGPTCloneApp
//
//  Created by Tazo Gigitashvili on 19.06.25.
//

import SwiftUI
import Observation
import SwiftData

struct ChatView: View {
    @Bindable var viewModel: ChatViewModel
    var session: ChatSession?
    @State private var userInput: String = ""
    @Namespace private var bottomID
    
    init(viewModel: ChatViewModel, session: ChatSession?) {
        self.viewModel = viewModel
        self.session = session
    }

    var body: some View {
        if session != nil {
            ZStack {

                ChatBackgroundView()

                VStack(spacing: 0) {
                    MessagesListView(
                        messages: viewModel.messages,
                        isLoading: viewModel.isLoading,
                        bottomID: bottomID
                    )

                    Divider()

                    ChatInputBarView(text: $userInput, onSend: send)
                }
                .navigationTitle("Tazo AI Chat")
                .navigationBarTitleDisplayMode(.inline)
                .alert(item: $viewModel.error) { error in
                    Alert(title: Text("Error"), message: Text(error.message), dismissButton: .default(Text("OK")))
                }
            }
        } else {
            VStack(spacing: 16) {
                ChatBackgroundView()
                    .overlay(
                        VStack(spacing: 16) {
                            Text("Welcome")
                                .font(.title)
                                .foregroundColor(.primary)
                            Text("Select a chat or start a new conversation.")
                                .foregroundColor(.secondary)
                            Button {
                                Task { await startNewChat() }
                            } label: {
                                Label("New Chat", systemImage: "square.and.pencil")
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    )
            }
        }
    }

    private func send() {
        guard !userInput.isBlank else { return }
        let text = userInput
        Task {
            await viewModel.sendMessage(text)
        }
        userInput = ""
    }

    @MainActor
    private func startNewChat() async {
        viewModel.startNewSession()
    }
}

#Preview {
    let mockService = MockNetworkService()
    let vm = ChatViewModel(networkService: mockService)
    return ChatView(viewModel: vm, session: nil)
}
