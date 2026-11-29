//
//  Little_NoteApp.swift
//  Little Note
//
//  Created by Kevin Chromik on 01.08.23.
//

import AppKit
import LittleBase
import SwiftData
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var notesPopover: NotesPopoverController?
    private var syncMonitor: CloudKitSyncMonitor?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let schema = Schema([Note.self])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            syncMonitor = CloudKitSyncMonitor(modelContainer: container)
            notesPopover = NotesPopoverController(modelContainer: container)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }

        // Required for CloudKit push notifications that trigger iCloud sync
        NSApplication.shared.registerForRemoteNotifications()
    }

    func application(_ application: NSApplication,
                     didReceiveRemoteNotification userInfo: [String: Any]) {
        // NSPersistentCloudKitContainer processes the notification internally
    }
}

enum WindowSize: String, CaseIterable, Codable {
    case small
    case medium
    case large

    var dimensions: (width: CGFloat, height: CGFloat) {
        switch self {
        case .small:
            return (400, 300)
        case .medium:
            return (520, 400)
        case .large:
            return (700, 550)
        }
    }
}

@main
struct Little_NoteApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        Settings {
            SettingsView()
        }
    }
}
