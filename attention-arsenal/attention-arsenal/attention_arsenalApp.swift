import SwiftUI
import UserNotifications
import AppIntents
import GoogleSignIn

@main
struct attention_arsenalApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var gmailAuthManager = GmailAuthManager.shared
    @Environment(\.scenePhase) private var scenePhase
    /// Prototype welcome screen: shown until any button is tapped (debug builds only).
    @AppStorage("hasSeenWelcomePrototype") private var hasSeenWelcome = false

    init() {
        // Set up notification delegate
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
        
        // Register notification categories
        setupNotificationCategories()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(notificationManager)
                .environmentObject(gmailAuthManager)
                .overlay {
                    #if DEBUG
                    // ponytail: prototype only, compiled out of release builds until accounts are real.
                    if !hasSeenWelcome {
                        WelcomeView {
                            withAnimation(.easeInOut(duration: 0.3)) { hasSeenWelcome = true }
                            // Ask for notifications only after the welcome screen, not on top of it.
                            Task { await requestNotificationPermissionOnStartup() }
                        }
                        .transition(.opacity)
                    }
                    #endif
                }
                .overlay { SplashOverlay() }
                .onOpenURL { url in
                    // Handle OAuth callbacks
                    _ = GIDSignIn.sharedInstance.handle(url)
                }
                .task {
                    // Request notification permission on app startup (after the welcome screen
                    // in debug builds, where the prototype is shown).
                    #if DEBUG
                    if hasSeenWelcome { await requestNotificationPermissionOnStartup() }
                    #else
                    await requestNotificationPermissionOnStartup()
                    #endif

                    // Restore previous sign-ins if available
                    await gmailAuthManager.restorePreviousSignIn()

                    // Refill pre-scheduled notification batches on launch
                    notificationManager.topUpBatchedNotificationsIfNeeded()
                }
                .onChange(of: scenePhase) { _, newPhase in
                    switch newPhase {
                    case .active:
                        notificationManager.topUpBatchedNotificationsIfNeeded()
                    case .background:
                        StatsManager.shared.forceBackupToiCloud()
                    default:
                        break
                    }
                }
        }
    }
    
    private func setupNotificationCategories() {
        // Create notification category for arsenal reminders
        let category = UNNotificationCategory(
            identifier: "ARSENAL_REMINDER",
            actions: [],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        // Register the category
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }
    
    private func requestNotificationPermissionOnStartup() async {
        // Check current authorization status
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        
        // Only request if not determined (first time) or denied (user might want to change)
        if settings.authorizationStatus == .notDetermined {
            _ = await notificationManager.requestNotificationPermission()
        }
    }
}
