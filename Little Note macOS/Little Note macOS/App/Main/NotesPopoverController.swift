//
//  NotesPopoverController.swift
//  Little Note
//
//  Created by Kevin Chromik on 16.02.24.
//

import AppKit
import HotKey
import SwiftData
import SwiftUI

@MainActor
final class NotesPopoverController: NSObject {
    @AppStorage("hotkeyEnabled") private var hotkeyEnabled = true

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let popover = NSPopover()
    private let hotkey = HotKey(key: .l, modifiers: [.control, .option, .command])

    init(modelContainer: ModelContainer) {
        super.init()

        let isMenuPresented = Binding(
            get: { [weak self] in self?.popover.isShown ?? false },
            set: { [weak self] isPresented in
                if !isPresented {
                    self?.popover.performClose(nil)
                }
            }
        )
        let content = NotesPopoverContent(isMenuPresented: isMenuPresented)
            .modelContainer(modelContainer)
        let hostingController = NSHostingController(rootView: content)
        hostingController.sizingOptions = .preferredContentSize
        popover.behavior = .transient
        popover.contentViewController = hostingController

        statusItem.button?.image = NSImage(systemSymbolName: "pencil.line", accessibilityDescription: "Little Note")
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePopover)

        hotkey.keyDownHandler = { [weak self] in
            DispatchQueue.main.async {
                guard let self, self.hotkeyEnabled else { return }
                self.togglePopover()
            }
        }
    }

    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
            return
        }

        guard let button = statusItem.button, button.window != nil else { return }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        guard popover.isShown else { return }

        NSApp.activate()
        popover.contentViewController?.view.window?.makeKey()
    }
}

private struct NotesPopoverContent: View {
    @AppStorage("windowSize") private var windowSizeRawValue = WindowSize.medium.rawValue
    @Binding var isMenuPresented: Bool

    var body: some View {
        let windowSize = WindowSize(rawValue: windowSizeRawValue) ?? .medium
        NotesScreen(isMenuPresented: $isMenuPresented)
            .frame(width: windowSize.dimensions.width, height: windowSize.dimensions.height)
            .animation(.default, value: windowSize)
    }
}
