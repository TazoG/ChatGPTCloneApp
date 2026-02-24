import SwiftUI
import SwiftData
import Observation

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\ChatSession.timestamp, order: .reverse)])
    private var sessions: [ChatSession]
    @State private var selectedSessionID: PersistentIdentifier?
    @State private var renamingSession: ChatSession?
    @State private var renameTitle: String = ""
    @Bindable var viewModel: ChatViewModel

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedSessionID) {
                ForEach(sessions, id: \.persistentModelID) { session in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(session.title.isEmpty ? "Untitled" : session.title)
                                    .font(.headline)
                                    .lineLimit(1)
                                if viewModel.currentSession === session {
                                    Text("Active")
                                        .font(.caption2)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.accentColor.opacity(0.15))
                                        .foregroundColor(.accentColor)
                                        .clipShape(Capsule())
                                }
                            }
                            Text(session.timestamp, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("\(session.messages.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(6)
                            .background(Color.secondary.opacity(0.1))
                            .clipShape(Capsule())
                    }
                    .tag(session.persistentModelID)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            delete(session: session)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        Button {
                            beginRename(session: session)
                        } label: {
                            Label("Rename", systemImage: "pencil")
                        }
                    }
                }
            }
            .toolbar {
                Button {
                    viewModel.modelContext = modelContext
                    viewModel.startNewSession()
                    selectedSessionID = viewModel.currentSession?.persistentModelID
                } label: {
                    Label("New Chat", systemImage: "square.and.pencil")
                }
            }
        } detail: {
            if let session = selectedSession {
                ChatView(viewModel: viewModel, session: session)
                    .onAppear {
                        viewModel.modelContext = modelContext
                        viewModel.load(session: session)
                    }
            } else {
                ChatView(viewModel: viewModel, session: nil)
                    .onAppear {
                        viewModel.modelContext = modelContext
                    }
            }
        }
        .sheet(item: $renamingSession) { session in
            NavigationStack {
                Form {
                    TextField("Title", text: $renameTitle)
                }
                .navigationTitle("Rename Chat")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            renamingSession = nil
                            renameTitle = ""
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            applyRename(session: session)
                            renamingSession = nil
                            renameTitle = ""
                        }
                    }
                }
            }
        }
    }
}

private extension ContentView {
    var selectedSession: ChatSession? {
        sessions.first(where: { $0.persistentModelID == selectedSessionID })
    }
}

@MainActor
private extension ContentView {
    func delete(session: ChatSession) {
        if viewModel.currentSession === session {
            viewModel.load(session: nil)
        }
        if selectedSession === session {
            selectedSessionID = nil
        }
        withAnimation {
            modelContext.delete(session)
            try? modelContext.save()
        }
    }

    func beginRename(session: ChatSession) {
        renamingSession = session
        renameTitle = session.title
    }

    func applyRename(session: ChatSession) {
        session.title = renameTitle
        try? modelContext.save()
    }
}
