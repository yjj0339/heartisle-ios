import XCTest
@testable import HeartIsle

@MainActor
final class StoreTests: XCTestCase {
    private func tempRoot() -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("HeartIsleTests-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    func testRoundtripSavesAndReloads() throws {
        let root = tempRoot()
        defer { try? FileManager.default.removeItem(at: root) }

        let store = IslandStore(demo: false, rootDirectory: root)
        XCTAssertEqual(store.status, .ready)
        store.completeOnboarding(name: "阿岸")
        store.addEntry(mood: .joy, intensity: 4, note: "测试记录", tags: ["测试"])
        XCTAssertEqual(store.state.entries.count, 1)

        let reloaded = IslandStore(demo: false, rootDirectory: root)
        XCTAssertEqual(reloaded.status, .ready)
        XCTAssertEqual(reloaded.state.entries.count, 1)
        XCTAssertEqual(reloaded.state.entries.first?.note, "测试记录")
        XCTAssertEqual(reloaded.state.profileName, "阿岸")
        XCTAssertTrue(reloaded.state.settings.onboarded)
    }

    func testCorruptStoreEntersRecoveryAndKeepsBytes() throws {
        let root = tempRoot()
        defer { try? FileManager.default.removeItem(at: root) }

        let storeFile = root.appendingPathComponent("store.json")
        let garbage = Data("这个不是 JSON {{{".utf8)
        try garbage.write(to: storeFile)

        let store = IslandStore(demo: false, rootDirectory: root)
        if case .recoveryNeeded = store.status {
            // 预期：进入恢复模式
        } else {
            XCTFail("损坏文件应当进入恢复模式")
        }

        let onDisk = try Data(contentsOf: storeFile)
        XCTAssertEqual(onDisk, garbage, "损坏的原文件必须原样保留")
    }

    func testRestoreFromBackup() throws {
        let root = tempRoot()
        defer { try? FileManager.default.removeItem(at: root) }

        let store = IslandStore(demo: false, rootDirectory: root)
        store.addEntry(mood: .calm, intensity: 3, note: "要被备份的记录", tags: [])
        store.createBackupNow()
        XCTAssertFalse(store.backups.isEmpty)
        guard let backup = store.backups.first else {
            return XCTFail("没有生成备份")
        }

        store.startEmptyArchive()
        XCTAssertEqual(store.state.entries.count, 0)

        try store.restore(from: backup)
        XCTAssertEqual(store.status, .ready)
        XCTAssertEqual(store.state.entries.count, 1)
        XCTAssertEqual(store.state.entries.first?.note, "要被备份的记录")
    }

    func testUpgradeCreatesPreupgradeBackup() throws {
        let root = tempRoot()
        defer { try? FileManager.default.removeItem(at: root) }

        var old = AppState(lastSavedAppVersion: "0.9.0")
        old.entries = [MoodEntry(mood: .low, intensity: 2, note: "旧版本记录")]
        let data = try AppJSON.encoder.encode(old)
        try data.write(to: root.appendingPathComponent("store.json"))

        let store = IslandStore(demo: false, rootDirectory: root)
        XCTAssertEqual(store.status, .ready)
        XCTAssertEqual(store.state.entries.count, 1)
        XCTAssertTrue(store.backups.contains { $0.kind == .preupgrade }, "升级前应当自动留一份备份")
    }
}
