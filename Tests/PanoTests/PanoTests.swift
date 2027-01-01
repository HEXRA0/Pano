import Foundation
import Testing
@testable import Pano

@MainActor
private func makeStore(file: URL? = nil, defaults: UserDefaults? = nil) -> (ClipboardStore, URL, UserDefaults) {
    let url = file ?? FileManager.default.temporaryDirectory.appendingPathComponent("pano-\(UUID().uuidString).json")
    let settings = defaults ?? UserDefaults(suiteName: "pano-test-\(UUID().uuidString)")!
    return (ClipboardStore(storageURL: url, defaults: settings), url, settings)
}

private func text(_ value: String) -> ClipboardItem {
    ClipboardItem(type: .text, textContent: value, preview: value)
}

@Test func tableTextIsPreferredOverItsPicture() {
    #expect(ClipboardMonitor.prefersText("Ad\tSoyad\n1\t2"))
    #expect(ClipboardMonitor.prefersText("42"))
    #expect(!ClipboardMonitor.prefersText("https://example.com/a.png"))
    #expect(!ClipboardMonitor.prefersText("  "))
    #expect(!ClipboardMonitor.prefersText(nil))
}

@MainActor
@Test func copyingTheSameFileTwiceKeepsOneEntry() {
    let (store, _, _) = makeStore()
    for _ in 0..<2 { store.add(item: ClipboardItem(type: .fileURL, filePaths: ["/tmp/a.pdf"], preview: "a.pdf")) }
    #expect(store.items.count == 1)
}

@MainActor
@Test func historyLimitSurvivesRestart() {
    let (store, url, defaults) = makeStore()
    for i in 0..<5 { store.add(item: text("\(i)")) }
    store.maxHistoryCount = 2
    store.flush()
    let (reopened, _, _) = makeStore(file: url, defaults: defaults)
    #expect(reopened.maxHistoryCount == 2)
    #expect(reopened.items.map(\.preview) == ["4", "3"])
}

@MainActor
@Test func unreadableHistoryIsKeptAside() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("pano-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let url = folder.appendingPathComponent("history.json")
    try Data("{".utf8).write(to: url)
    let (store, _, _) = makeStore(file: url)
    store.add(item: text("yeni"))
    store.flush()
    #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).count == 2)
}
