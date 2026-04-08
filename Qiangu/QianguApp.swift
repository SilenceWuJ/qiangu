import SwiftUI
import SwiftData

@main
struct QianguApp: App {
    @StateObject private var appState = AppState.shared
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Message.self, User.self, UserPreferences.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
        .modelContainer(sharedModelContainer)
    }
}

// Root view for navigation
struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        #if DEBUG
        let _ = print("🔍 ContentView状态: isLoggedIn=\(appState.isLoggedIn), selectedAgent=\(appState.selectedAgent != nil ? "已选择" : "未选择")")
        #endif
        
        NavigationStack {
            Group {
                if !appState.isLoggedIn {
                    LoginView()
                        .onChange(of: appState.isLoggedIn) { newValue in
                            #if DEBUG
                            print("🔍 ContentView: appState.isLoggedIn changed to \(newValue)")
                            #endif
                        }
                } else {
                    AgentsListView()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            #if DEBUG
            print("🔍 ContentView appeared")
            #endif
            // 设置modelContext到AppState
            appState.setModelContext(modelContext)
        }
    }
}
