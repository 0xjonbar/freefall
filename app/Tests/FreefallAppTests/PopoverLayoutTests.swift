import AppKit
import SwiftUI
import Testing
@testable import FreefallApp

/// 中文版：命令框固定高度。窗口大小不随内容变化（不再乱跳），长任务在中间滚动，
/// 页脚始终可见；屏幕放不下时取屏幕允许的最大高度。
@MainActor
@Test func commandBoxKeepsOneSizeAndScrollsLongTasks() async throws {
    _ = NSApplication.shared
    let suite = "ai.freefall.popover-layout-tests"
    let store = try #require(UserDefaults(suiteName: suite))
    store.removePersistentDomain(forName: suite)
    defer { store.removePersistentDomain(forName: suite) }
    let state = AppState(store: store)
    state.keyIsSaved = { _ in true }
    state.chatgptSignIn = .missing
    state.status = .connected
    state.tasks = []
    let limit: CGFloat = 937  // CommandBox.maxHeight on a 1920x1080 display with the Dock
    let host = PopoverView(state: state, maximumHeight: limit).makeController()
    #expect(host.preferredContentSize == CGSize(width: 360, height: PopoverView.fixedHeight))
    let window = NSWindow(contentViewController: host)
    defer { window.orderOut(nil) }

    var task = TaskRecord(id: "1", title: "Test", state: "active", started: Date(), mode: "background")
    task.steps = (1...60).map { Step(id: String($0), line: "test", text: "Step \($0)", status: .done) }
    state.tasks = [task]
    try await Task.sleep(for: .milliseconds(100))
    host.view.layoutSubtreeIfNeeded()
    #expect(host.sizeThatFits(in: CGSize(width: 360, height: limit)).height == PopoverView.fixedHeight)
    state.tasks = []
    try await Task.sleep(for: .milliseconds(100))
    host.view.layoutSubtreeIfNeeded()
    #expect(host.sizeThatFits(in: CGSize(width: 360, height: limit)).height == PopoverView.fixedHeight)

    // A small screen: the box takes what the screen allows.
    let small = PopoverView(state: state, maximumHeight: 500).makeController()
    #expect(small.preferredContentSize.height == 500)
}
