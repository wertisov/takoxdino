import Foundation
import XPC

final class WorseQueryBridge {
    static let shared = WorseQueryBridge()
    static let appGroupID = "group.com.takoxdino.panel"
    static let ownBundleID = "com.takoxdino.panel"

    private var activeExtensions: [Int64] = []
    var lastError: String = ""

    private init() {}

    private typealias QueryCreateFn = @convention(c) () -> UnsafeMutableRawPointer?
    private typealias QuerySetClassFn = @convention(c) (UnsafeMutableRawPointer, UInt64) -> Void
    private typealias QuerySetIdentifierFn = @convention(c) (UnsafeMutableRawPointer, UnsafePointer<CChar>) -> Void
    private typealias QuerySetGroupFn = @convention(c) (UnsafeMutableRawPointer, UnsafePointer<CChar>) -> Void
    private typealias QuerySetFlagsFn = @convention(c) (UnsafeMutableRawPointer, UInt64) -> Void
    private typealias QuerySetPartFn = @convention(c) (UnsafeMutableRawPointer, UInt64) -> Void
    private typealias QueryGetSingleResultFn = @convention(c) (UnsafeMutableRawPointer) -> UnsafeMutableRawPointer?
    private typealias QueryFreeFn = @convention(c) (UnsafeMutableRawPointer) -> Void
    private typealias CopySandboxTokenFn = @convention(c) (UnsafeMutableRawPointer) -> UnsafeMutablePointer<CChar>?
    private typealias ConsumeExtensionFn = @convention(c) (UnsafePointer<CChar>) -> Int64

    func unlockPath(_ targetPath: String, groupID: String = WorseQueryBridge.appGroupID) -> Bool {
        lastError = ""
        let fm = FileManager.default

        guard let mgr = dlopen("/usr/lib/system/libsystem_containermanager.dylib", RTLD_NOW | RTLD_LOCAL) else {
            lastError = "dlopen containermanager failed"
            return false
        }
        defer { dlclose(mgr) }

        func sym<T>(_ name: String, _ type: T.Type) -> T? {
            guard let ptr = dlsym(mgr, name) else { return nil }
            return unsafeBitCast(ptr, to: T.self)
        }

        guard let queryCreate = sym("container_query_create", QueryCreateFn.self),
              let querySetClass = sym("container_query_set_class", QuerySetClassFn.self),
              let querySetGroup = sym("container_query_set_group_identifiers", QuerySetGroupFn.self),
              let querySetFlags = sym("container_query_operation_set_flags", QuerySetFlagsFn.self),
              let querySetPart = sym("container_query_operation_set_part", QuerySetPartFn.self),
              let queryGetResult = sym("container_query_get_single_result", QueryGetSingleResultFn.self),
              let queryFree = sym("container_query_free", QueryFreeFn.self),
              let copyToken = sym("container_copy_sandbox_token", CopySandboxTokenFn.self),
              let consumeExt = sym("sandbox_extension_consume", ConsumeExtensionFn.self)
        else {
            lastError = "dlsym missing symbol"
            return false
        }

        // 1) Try App Group if available
        if let groupRoot = fm.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            if tryQuery(
                cachesURL: groupRoot.appendingPathComponent("Library/Caches", isDirectory: true),
                targetPath: targetPath,
                queryClass: 7,
                identifier: groupID,
                isGroup: true,
                queryCreate: queryCreate,
                querySetClass: querySetClass,
                querySetIdentifier: nil,
                querySetGroup: querySetGroup,
                querySetFlags: querySetFlags,
                querySetPart: querySetPart,
                queryGetResult: queryGetResult,
                queryFree: queryFree,
                copyToken: copyToken,
                consumeExt: consumeExt
            ) {
                return true
            }
        }

        // 2) Fallback: own Data container Library/Caches (works without App Group)
        let ownCaches = fm.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory

        if tryQuery(
            cachesURL: ownCaches,
            targetPath: targetPath,
            queryClass: 2, // App Data Container
            identifier: Self.ownBundleID,
            isGroup: false,
            queryCreate: queryCreate,
            querySetClass: querySetClass,
            querySetIdentifier: sym("container_query_set_identifier", QuerySetIdentifierFn.self),
            querySetGroup: querySetGroup,
            querySetFlags: querySetFlags,
            querySetPart: querySetPart,
            queryGetResult: queryGetResult,
            queryFree: queryFree,
            copyToken: copyToken,
            consumeExt: consumeExt
        ) {
            return true
        }

        // 3) Fallback: query class 7 using own Caches path with group identifier
        if tryQuery(
            cachesURL: ownCaches,
            targetPath: targetPath,
            queryClass: 7,
            identifier: groupID,
            isGroup: true,
            queryCreate: queryCreate,
            querySetClass: querySetClass,
            querySetIdentifier: nil,
            querySetGroup: querySetGroup,
            querySetFlags: querySetFlags,
            querySetPart: querySetPart,
            queryGetResult: queryGetResult,
            queryFree: queryFree,
            copyToken: copyToken,
            consumeExt: consumeExt
        ) {
            return true
        }

        if lastError.isEmpty {
            lastError = "App Group nil and own-container query failed"
        }
        return false
    }

    private func tryQuery(
        cachesURL: URL,
        targetPath: String,
        queryClass: UInt64,
        identifier: String,
        isGroup: Bool,
        queryCreate: QueryCreateFn,
        querySetClass: QuerySetClassFn,
        querySetIdentifier: QuerySetIdentifierFn?,
        querySetGroup: QuerySetGroupFn,
        querySetFlags: QuerySetFlagsFn,
        querySetPart: QuerySetPartFn,
        queryGetResult: QueryGetSingleResultFn,
        queryFree: QueryFreeFn,
        copyToken: CopySandboxTokenFn,
        consumeExt: ConsumeExtensionFn
    ) -> Bool {
        let fm = FileManager.default
        let libraryDir = cachesURL.deletingLastPathComponent()
        try? fm.createDirectory(at: libraryDir, withIntermediateDirectories: true)
        try? fm.removeItem(at: cachesURL)

        do {
            try fm.createSymbolicLink(atPath: cachesURL.path, withDestinationPath: targetPath)
        } catch {
            lastError = "symlink failed: \(error.localizedDescription)"
            try? fm.createDirectory(at: cachesURL, withIntermediateDirectories: true)
            return false
        }

        defer {
            try? fm.removeItem(at: cachesURL)
            try? fm.createDirectory(at: cachesURL, withIntermediateDirectories: true)
        }

        guard let query = queryCreate() else {
            lastError = "queryCreate nil"
            return false
        }
        defer { queryFree(query) }

        querySetClass(query, queryClass)

        if isGroup {
            identifier.withCString { ptr in
                querySetGroup(query, ptr)
            }
        } else if let setID = querySetIdentifier {
            identifier.withCString { ptr in
                setID(query, ptr)
            }
        } else {
            lastError = "container_query_set_identifier symbol missing"
            return false
        }

        querySetFlags(query, 0x0000008000000000)
        querySetPart(query, 3) // Library/Caches

        guard let result = queryGetResult(query) else {
            lastError = "get_single_result nil (class \(queryClass))"
            return false
        }

        guard let token = copyToken(result) else {
            lastError = "copy_sandbox_token nil (class \(queryClass))"
            return false
        }
        defer { free(token) }

        let handle = consumeExt(token)
        if handle >= 0 {
            activeExtensions.append(handle)
            return true
        } else {
            lastError = "consume failed (\(handle)) class \(queryClass)"
            return false
        }
    }

    func findFreeFireCache(fileName: String) -> URL? {
        let fm = FileManager.default

        let unlocked = unlockPath("/var/mobile/Containers/Data/Application")
        if !unlocked {
            return nil
        }

        let root = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application")
        guard let apps = try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: nil) else {
            lastError = "cannot list Application containers after unlock"
            return nil
        }

        var seen = 0

        for appDir in apps {
            let meta = appDir.appendingPathComponent(".com.apple.mobile_container_manager.metadata.plist")
            guard let metaData = try? Data(contentsOf: meta),
                  let plist = try? PropertyListSerialization.propertyList(from: metaData, format: nil) as? [String: Any],
                  let bundleID = plist["MCMMetadataIdentifier"] as? String else {
                continue
            }
            seen += 1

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
                    return found
                }
            }
        }

        lastError = "unlocked, scanned \(seen) containers, Free Fire not found"
        return nil
    }

    private func searchCache(in dir: URL, fileName: String) -> URL? {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else {
            return nil
        }

        let exact = dir.appendingPathComponent(fileName)
        if fm.fileExists(atPath: exact.path) {
            return exact
        }

        for item in items {
            if item.lastPathComponent.hasPrefix("cache_res") {
                return item
            }
        }
        return nil
    }
}
