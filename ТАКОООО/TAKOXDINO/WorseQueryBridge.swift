import Foundation

final class WorseQueryBridge {
    static let shared = WorseQueryBridge()

    // Change this if your App Group ID is different
    static let appGroupID = "group.com.takoxdino.panel"

    private var activeExtensions: [Int64] = []

    private init() {}

    // MARK: - Private iOS Container Query Symbols

    @_silgen_name("container_query_create")
    private func container_query_create() -> OpaquePointer?

    @_silgen_name("container_query_free")
    private func container_query_free(_ query: OpaquePointer)

    @_silgen_name("container_query_set_class")
    private func container_query_set_class(_ query: OpaquePointer, _ queryClass: UInt32)

    @_silgen_name("container_query_set_group_identifiers")
    private func container_query_set_group_identifiers(_ query: OpaquePointer, _ groupIdentifiers: UnsafePointer<CChar>)

    @_silgen_name("container_query_set_part")
    private func container_query_set_part(_ query: OpaquePointer, _ part: UInt32)

    @_silgen_name("container_query_get_single_result")
    private func container_query_get_single_result(_ query: OpaquePointer) -> OpaquePointer?

    @_silgen_name("container_copy_sandbox_token")
    private func container_copy_sandbox_token(_ result: OpaquePointer) -> UnsafeMutablePointer<CChar>?

    @_silgen_name("container_free_object")
    private func container_free_object(_ object: OpaquePointer)

    @_silgen_name("sandbox_extension_consume")
    private func sandbox_extension_consume(_ token: UnsafePointer<CChar>) -> Int64

    @_silgen_name("fsgetpath")
    private func fsgetpath(_ buf: UnsafeMutablePointer<CChar>, _ bufsize: Int, _ fsid: UnsafePointer<fsid_t>, _ objid: UInt64) -> Int

    // MARK: - worse_query sandbox escape

    /// Grants this process sandbox read/write access to any target directory path.
    func unlockPath(_ targetPath: String, groupID: String = WorseQueryBridge.appGroupID) -> Bool {
        let fm = FileManager.default
        guard let groupRoot = fm.containerURL(forSecurityApplicationGroupIdentifier: groupID) else {
            return false
        }

        let cachesURL = groupRoot.appendingPathComponent("Library/Caches", isDirectory: true)
        let libraryURL = groupRoot.appendingPathComponent("Library", isDirectory: true)
        try? fm.createDirectory(at: libraryURL, withIntermediateDirectories: true)

        // Remove existing Caches dir or symlink
        try? fm.removeItem(at: cachesURL)

        // Create symlink pointing to target path
        do {
            try fm.createSymbolicLink(atPath: cachesURL.path, withDestinationPath: targetPath)
        } catch {
            try? fm.createDirectory(at: cachesURL, withIntermediateDirectories: true)
            return false
        }

        defer {
            // Always clean up symlink and restore normal Caches folder
            try? fm.removeItem(at: cachesURL)
            try? fm.createDirectory(at: cachesURL, withIntermediateDirectories: true)
        }

        guard let query = container_query_create() else { return false }
        defer { container_query_free(query) }

        // Class 7 = App Group, Part 3 = Library/Caches
        container_query_set_class(query, 7)
        groupID.withCString { ptr in
            container_query_set_group_identifiers(query, ptr)
        }
        container_query_set_part(query, 3)

        guard let result = container_query_get_single_result(query) else { return false }
        defer { container_free_object(result) }

        guard let tokenPtr = container_copy_sandbox_token(result) else { return false }
        defer { free(tokenPtr) }

        let handle = sandbox_extension_consume(tokenPtr)
        if handle >= 0 {
            activeExtensions.append(handle)
            return true
        }
        return false
    }

    // MARK: - Locate Free Fire cache_res

    func findFreeFireCache(fileName: String) -> URL? {
        let fm = FileManager.default

        // 1) Escape sandbox to /var/mobile/Containers/Data/Application
        _ = unlockPath("/var/mobile/Containers/Data/Application")

        let root = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application")
        if let apps = try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: nil) {
            for appDir in apps {
                let meta = appDir.appendingPathComponent(".com.apple.mobile_container_manager.metadata.plist")
                guard let metaData = try? Data(contentsOf: meta),
                      let plist = try? PropertyListSerialization.propertyList(from: metaData, format: nil) as? [String: Any],
                      let bundleID = plist["MCMMetadataIdentifier"] as? String else {
                    continue
                }

                let lower = bundleID.lowercased()
                guard lower.contains("freefire") || lower.contains("garena") || lower.contains("dts.freefire") else {
                    continue
                }

                let searchDirs = [
                    appDir.appendingPathComponent("Documents", isDirectory: true),
                    appDir.appendingPathComponent("Library/Caches", isDirectory: true),
                    appDir.appendingPathComponent("Library/Application Support", isDirectory: true)
                ]

                for dir in searchDirs {
                    if let found = searchCache(in: dir, fileName: fileName) {
                        // Ensure direct access to this specific app container
                        _ = unlockPath(appDir.path)
                        return found
                    }
                }
            }
        }

        // 2) Fallback: App Group container
        if let groupRoot = fm.containerURL(forSecurityApplicationGroupIdentifier: WorseQueryBridge.appGroupID) {
            for sub in ["Documents", "Library/Caches", ""] {
                let dir = sub.isEmpty ? groupRoot : groupRoot.appendingPathComponent(sub, isDirectory: true)
                if let found = searchCache(in: dir, fileName: fileName) {
                    return found
                }
            }
        }

        return nil
    }

    private func searchCache(in dir: URL, fileName: String) -> URL? {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else {
            return nil
        }

        // Exact match first
        let exact = dir.appendingPathComponent(fileName)
        if fm.fileExists(atPath: exact.path) {
            return exact
        }

        // Prefix match cache_res*
        for item in items {
            let name = item.lastPathComponent
            if name.hasPrefix("cache_res") {
                return item
            }
        }

        // Recursive scan up to 2 levels
        for item in items {
            var isDir: ObjCBool = false
            if fm.fileExists(atPath: item.path, isDirectory: &isDir), isDir.boolValue {
                if let deeper = try? fm.contentsOfDirectory(at: item, includingPropertiesForKeys: nil) {
                    for sub in deeper where sub.lastPathComponent.hasPrefix("cache_res") {
                        return sub
                    }
                }
            }
        }
        return nil
    }
}
