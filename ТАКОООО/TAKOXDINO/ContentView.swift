import SwiftUI
import Security
import UIKit
import AVFoundation
import PhotosUI
import UniformTypeIdentifiers
import Compression

// MARK: - Main

struct ContentView: View {
    @State private var isLoggedIn = false
    @State private var accessKey = ""

    var body: some View {
        Group {
            if isLoggedIn {
                DashboardView(accessKey: accessKey)
            } else {
                LoginView { key in
                    accessKey = key
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isLoggedIn = true
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Login

private struct LoginView: View {
    let onLaunch: (String) -> Void

    @State private var key = KeyStore.load()
    @State private var remember = true
    @State private var showKey = false
    @State private var errorMessage = ""

    private let red = Color(red: 1, green: 0.025, blue: 0.035)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RedBackground()

            VStack(spacing: 0) {
                Spacer()

                Image(systemName: "bolt.fill")
                    .font(.system(size: 38, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 76, height: 76)
                    .background(red, in: RoundedRectangle(cornerRadius: 22))

                Text("TAKO X DINO")
                    .font(.system(size: 27, weight: .black))
                    .tracking(1.5)
                    .padding(.top, 18)

                Text("IOS • EXTERNAL")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(4)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.top, 7)

                Spacer().frame(height: 55)

                Text("Sign In")
                    .font(.system(size: 36, weight: .bold))

                Text("TAKO X DINO ACCESS")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(3)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.top, 10)

                HStack {
                    Image(systemName: "lock")
                        .foregroundStyle(.white.opacity(0.7))

                    Group {
                        if showKey {
                            TextField("Enter your key", text: $key)
                        } else {
                            SecureField("Enter your key", text: $key)
                        }
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                    Button {
                        showKey.toggle()
                    } label: {
                        Image(systemName: showKey ? "eye" : "eye.slash")
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                .padding(.horizontal, 18)
                .frame(height: 60)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.15)))

                HStack {
                    Button {
                        remember.toggle()
                    } label: {
                        Label("Remember", systemImage: remember ? "checkmark.square.fill" : "square")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white.opacity(0.7))
                    }

                    Spacer()

                    Button("Paste Key") {
                        if let pasted = UIPasteboard.general.string {
                            key = pasted.trimmingCharacters(in: .whitespacesAndNewlines)
                        }
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                }
                .padding(.top, 17)

                Button {
                    let cleaned = key.trimmingCharacters(in: .whitespacesAndNewlines)

                    guard !cleaned.isEmpty else {
                        errorMessage = "Please enter your access key."
                        return
                    }

                    if remember {
                        KeyStore.save(cleaned)
                    } else {
                        KeyStore.delete()
                    }

                    errorMessage = ""
                    onLaunch(cleaned)
                } label: {
                    HStack {
                        Spacer()
                        Text("Launch")
                            .font(.system(size: 18, weight: .bold))
                        Image(systemName: "arrow.right")
                        Spacer()
                    }
                    .foregroundStyle(.black)
                    .frame(height: 62)
                    .background(.white, in: RoundedRectangle(cornerRadius: 18))
                }
                .buttonStyle(.plain)
                .padding(.top, 30)

                Text(errorMessage.isEmpty ? "Enter your key to open the panel." : errorMessage)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(errorMessage.isEmpty ? .white.opacity(0.45) : .red)
                    .padding(.top, 18)

                Spacer()

                Text("TAKO X DINO • iOS")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.3))
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: 500)
        }
    }
}

// MARK: - Key Store

private enum KeyStore {
    private static let service = "com.takoxdino.panel"
    private static let account = "access-key"

    static func load() -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: CFTypeRef?

        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return ""
        }

        return value
    }

    static func save(_ value: String) {
        delete()
        guard let data = value.data(using: .utf8) else { return }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]

        SecItemAdd(query as CFDictionary, nil)
    }

    static func delete() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Theme

private let defaultRed = Color(red: 1, green: 0.025, blue: 0.035)

private struct RedBackground: View {
    var tint: Color = defaultRed

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black

                Circle()
                    .fill(tint.opacity(0.45))
                    .frame(width: 240, height: 240)
                    .blur(radius: 90)
                    .position(x: proxy.size.width * 0.05, y: proxy.size.height * 0.18)

                Circle()
                    .fill(tint.opacity(0.35))
                    .frame(width: 270, height: 270)
                    .blur(radius: 100)
                    .position(x: proxy.size.width * 0.95, y: proxy.size.height * 0.55)

                Circle()
                    .fill(tint.opacity(0.25))
                    .frame(width: 220, height: 220)
                    .blur(radius: 90)
                    .position(x: proxy.size.width * 0.25, y: proxy.size.height * 0.9)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Transitions

private struct BlurFadeModifier: ViewModifier {
    var blur: CGFloat
    var opacity: Double

    func body(content: Content) -> some View {
        content.blur(radius: blur).opacity(opacity)
    }
}

private extension AnyTransition {
    static var softBlur: AnyTransition {
        .modifier(
            active: BlurFadeModifier(blur: 7, opacity: 0),
            identity: BlurFadeModifier(blur: 0, opacity: 1)
        )
    }
}

// MARK: - Patch Engine (wired to WorseQueryBridge)

final class PatchManager: ObservableObject {
    private static let targetCachePrefix = "cache_res"
    private static let defaultCacheName = "cache_res.GkLIYqzsX4AtTdE55sDMRh9sJOI~3D"

    struct ActivePatch: Codable {
        let targetPath: String
        let backupPath: String
        let payloadName: String
        let originalSize: Int
        let patchedSize: Int
    }

    @Published var isActive = false
    @Published var statusMessage = "Not imported"
    @Published var selectedFileName = "No file selected"
    @Published var importedPackageData: Data?

    private let fm = FileManager.default
    private let stateFile: URL
    private let backupDir: URL

    init() {
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory
        let root = base.appendingPathComponent("TakoxDinoPatch", isDirectory: true)
        try? fm.createDirectory(at: root, withIntermediateDirectories: true)
        self.stateFile = root.appendingPathComponent("active_patch.json")
        self.backupDir = root.appendingPathComponent("Backups", isDirectory: true)
        try? fm.createDirectory(at: backupDir, withIntermediateDirectories: true)
        loadState()
    }

    private func loadState() {
        guard let data = try? Data(contentsOf: stateFile),
              let active = try? JSONDecoder().decode(ActivePatch.self, from: data),
              fm.fileExists(atPath: active.targetPath) else {
            isActive = false
            return
        }
        isActive = true
        statusMessage = "Patch active — restore or close target app"
    }

    private func saveState(_ active: ActivePatch) {
        if let data = try? JSONEncoder().encode(active) {
            try? data.write(to: stateFile, options: .atomic)
        }
        isActive = true
    }

    private func clearState() {
        try? fm.removeItem(at: stateFile)
        isActive = false
    }

    func importPackage(from url: URL) {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }

        do {
            let raw = try Data(contentsOf: url)
            guard raw.count <= 25 * 1024 * 1024 else {
                statusMessage = "File is too large"
                return
            }
            importedPackageData = raw
            selectedFileName = url.lastPathComponent
            statusMessage = "Loaded · \(raw.count) bytes · tap Apply Patch"
        } catch {
            statusMessage = "Import failed"
        }
    }

    private func extractUnityFSPayload(from raw: Data) -> (fileName: String, payload: Data)? {
        let magicUnity = Data("UnityFS".utf8)

        if raw.starts(with: magicUnity) {
            return (Self.defaultCacheName, raw)
        }

        if raw.count > 30, raw[0] == 0x50, raw[1] == 0x4B, raw[2] == 0x03, raw[3] == 0x04 {
            if let entries = parseZip(raw) {
                for entry in entries {
                    if let payload = extractEntryData(raw: raw, entry: entry),
                       payload.starts(with: magicUnity) {
                        return (cleanCacheName(entry.name), payload)
                    }
                }
                if let first = entries.first,
                   let payload = extractEntryData(raw: raw, entry: first) {
                    return (cleanCacheName(first.name), payload)
                }
            }
        }

        if let range = raw.range(of: magicUnity) {
            let sliced = raw.subdata(in: range.lowerBound..<raw.endIndex)
            return (Self.defaultCacheName, sliced)
        }

        return nil
    }

    private func cleanCacheName(_ name: String) -> String {
        let last = (name as NSString).lastPathComponent
        if last.contains("cache_res") {
            return last.replacingOccurrences(of: " (2)", with: "")
        }
        return Self.defaultCacheName
    }

    private struct ZipEntry {
        let name: String
        let method: UInt16
        let compressedSize: Int
        let uncompressedSize: Int
        let localHeaderOffset: Int
    }

    private func parseZip(_ data: Data) -> [ZipEntry]? {
        guard data.count >= 22 else { return nil }
        let minPos = max(0, data.count - 65557)
        var eocdPos = -1
        var i = data.count - 22
        while i >= minPos {
            if data[i] == 0x50, data[i + 1] == 0x4B, data[i + 2] == 0x05, data[i + 3] == 0x06 {
                eocdPos = i
                break
            }
            i -= 1
        }
        guard eocdPos >= 0 else { return nil }

        let cdSize = Int(readU32(data, eocdPos + 12))
        let cdOffset = Int(readU32(data, eocdPos + 16))
        guard cdOffset + cdSize <= data.count else { return nil }

        var entries: [ZipEntry] = []
        var p = cdOffset
        while p + 46 <= cdOffset + cdSize {
            guard readU32(data, p) == 0x02014B50 else { break }
            let method = readU16(data, p + 10)
            let compSize = Int(readU32(data, p + 20))
            let uncompSize = Int(readU32(data, p + 24))
            let nameLen = Int(readU16(data, p + 28))
            let extraLen = Int(readU16(data, p + 30))
            let commentLen = Int(readU16(data, p + 32))
            let localOffset = Int(readU32(data, p + 42))

            let nameStart = p + 46
            guard nameStart + nameLen <= data.count else { break }
            let nameData = data.subdata(in: nameStart..<(nameStart + nameLen))
            let name = String(data: nameData, encoding: .utf8) ?? ""

            entries.append(ZipEntry(
                name: name,
                method: method,
                compressedSize: compSize,
                uncompressedSize: uncompSize,
                localHeaderOffset: localOffset
            ))
            p = nameStart + nameLen + extraLen + commentLen
        }
        return entries.isEmpty ? nil : entries
    }

    private func extractEntryData(raw: Data, entry: ZipEntry) -> Data? {
        let off = entry.localHeaderOffset
        guard off + 30 <= raw.count, readU32(raw, off) == 0x04034B50 else { return nil }
        let nameLen = Int(readU16(raw, off + 26))
        let extraLen = Int(readU16(raw, off + 28))
        let dataStart = off + 30 + nameLen + extraLen
        guard dataStart + entry.compressedSize <= raw.count else { return nil }

        let comp = raw.subdata(in: dataStart..<(dataStart + entry.compressedSize))
        if entry.method == 0 {
            return comp
        }
        if entry.method == 8 {
            return inflateRawDeflate(comp, expectedSize: entry.uncompressedSize)
        }
        return nil
    }

    private func inflateRawDeflate(_ input: Data, expectedSize: Int) -> Data? {
        guard !input.isEmpty else { return nil }
        let capacity = max(expectedSize, 1024 * 1024)
        let dst = UnsafeMutablePointer<UInt8>.allocate(capacity: capacity)
        defer { dst.deallocate() }

        let written = input.withUnsafeBytes { srcPtr -> Int in
            guard let base = srcPtr.bindMemory(to: UInt8.self).baseAddress else { return 0 }
            return compression_decode_buffer(
                dst, capacity, base, input.count, nil, COMPRESSION_ZLIB
            )
        }
        guard written > 0 else { return nil }
        return Data(bytes: dst, count: written)
    }

    private func readU16(_ d: Data, _ o: Int) -> UInt16 {
        UInt16(d[o]) | (UInt16(d[o + 1]) << 8)
    }

    private func readU32(_ d: Data, _ o: Int) -> UInt32 {
        UInt32(d[o]) | (UInt32(d[o + 1]) << 8) | (UInt32(d[o + 2]) << 16) | (UInt32(d[o + 3]) << 24)
    }

    // MARK: Locate Free Fire cache via WorseQueryBridge

    private func locateTargetCacheFile(fileName: String) -> URL? {
        return WorseQueryBridge.shared.findFreeFireCache(fileName: fileName)
    }
    func applyBundledBodyPatch() {
        guard !isActive else { return }

        let url = Bundle.main.url(forResource: "AIM BODY", withExtension: "3105")
            ?? Bundle.main.urls(forResourcesWithExtension: "3105", subdirectory: nil)?
                .first(where: { $0.lastPathComponent.uppercased().contains("BODY") })

        guard let bodyURL = url else {
            statusMessage = "AIM BODY.3105 missing in app bundle"
            return
        }

        importPackage(from: bodyURL)
        selectedFileName = bodyURL.lastPathComponent
        applyPatch()
    }
    func applyPatch() {
        guard !isActive else {
            statusMessage = "Apply is locked while this patch is active."
            return
        }
        guard let raw = importedPackageData else {
            statusMessage = "Import a .3105 file first"
            return
        }
        guard let extracted = extractUnityFSPayload(from: raw) else {
            statusMessage = "Invalid .3105 — no UnityFS payload found"
            return
        }
       guard let targetURL = locateTargetCacheFile(fileName: extracted.fileName) else {
    let reason = WorseQueryBridge.shared.lastError
    statusMessage = reason.isEmpty ? "Free Fire cache_res not found" : "Access failed: \(reason)"
    return
}

        do {
            let originalData = try Data(contentsOf: targetURL)
            let backupURL = backupDir.appendingPathComponent(targetURL.lastPathComponent + ".bak")
            try originalData.write(to: backupURL, options: .atomic)

            try extracted.payload.write(to: targetURL, options: .atomic)

            let active = ActivePatch(
                targetPath: targetURL.path,
                backupPath: backupURL.path,
                payloadName: targetURL.lastPathComponent,
                originalSize: originalData.count,
                patchedSize: extracted.payload.count
            )
            saveState(active)
            statusMessage = "Patch applied · \(extracted.payload.count) bytes. Close Free Fire before switching."
        } catch {
            statusMessage = "Apply failed: \(error.localizedDescription)"
        }
    }

    func restoreOriginals() {
        guard let data = try? Data(contentsOf: stateFile),
              let active = try? JSONDecoder().decode(ActivePatch.self, from: data) else {
            statusMessage = "Nothing to restore"
            clearState()
            return
        }

        do {
            let backupData = try Data(contentsOf: URL(fileURLWithPath: active.backupPath))
            try backupData.write(to: URL(fileURLWithPath: active.targetPath), options: .atomic)
            try? fm.removeItem(atPath: active.backupPath)
            clearState()
            statusMessage = "Original app settings restored"
        } catch {
            statusMessage = "Restore failed: \(error.localizedDescription)"
        }
    }

    func buildExport3105Data() -> Data? {
        guard let raw = importedPackageData else { return nil }
        if let extracted = extractUnityFSPayload(from: raw) {
            return makeZip3105(fileName: extracted.fileName, payload: extracted.payload)
        }
        return raw
    }

    private func makeZip3105(fileName: String, payload: Data) -> Data {
        let nameData = Data(fileName.utf8)
        var out = Data()

        func appendU16(_ v: UInt16) { var x = v.littleEndian; withUnsafeBytes(of: &x) { out.append(contentsOf: $0) } }
        func appendU32(_ v: UInt32) { var x = v.littleEndian; withUnsafeBytes(of: &x) { out.append(contentsOf: $0) } }

        let crc = crc32(payload)
        let size = UInt32(payload.count)

        appendU32(0x04034B50)
        appendU16(20)
        appendU16(0)
        appendU16(0)
        appendU16(0)
        appendU16(0)
        appendU32(crc)
        appendU32(size)
        appendU32(size)
        appendU16(UInt16(nameData.count))
        appendU16(0)
        out.append(nameData)
        out.append(payload)

        let cdOffset = UInt32(out.count)

        appendU32(0x02014B50)
        appendU16(20)
        appendU16(20)
        appendU16(0)
        appendU16(0)
        appendU16(0)
        appendU16(0)
        appendU32(crc)
        appendU32(size)
        appendU32(size)
        appendU16(UInt16(nameData.count))
        appendU16(0)
        appendU16(0)
        appendU16(0)
        appendU16(0)
        appendU32(0)
        appendU32(0)
        out.append(nameData)

        let cdSize = UInt32(out.count) - cdOffset

        appendU32(0x06054B50)
        appendU16(0)
        appendU16(0)
        appendU16(1)
        appendU16(1)
        appendU32(cdSize)
        appendU32(cdOffset)
        appendU16(0)

        return out
    }

    private func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data {
            crc ^= UInt32(byte)
            for _ in 0..<8 {
                crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : (crc >> 1)
            }
        }
        return ~crc
    }
}

// MARK: - Share Sheet

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Tabs

private enum DashboardTab: String, CaseIterable {
    case home = "Home"
    case skin = "Skin"
    case clean = "Clean"
    case music = "Music"
    case misc = "Misc"
    case account = "Account"

    var icon: String {
        switch self {
        case .home: return "house"
        case .skin: return "person.crop.circle"
        case .clean: return "bolt"
        case .music: return "music.note"
        case .misc: return "sun.max"
        case .account: return "person"
        }
    }
}

// MARK: - Dashboard

struct DashboardView: View {
    let accessKey: String

    @StateObject private var patchManager = PatchManager()

    @State private var selectedTab: DashboardTab = .home
    @State private var selectedGame = "Free Fire"
    @State private var selectedAim = "Aim V2"
    @State private var language = "English"

    @State private var modules: [String: Bool] = [
        "Aimlock": false,
        "Neck": false,
        "Head": false,
        "Body": false,
        "Head Antenna": false,
        "Drag Antenna": false,
        "Magic Bullet": false
    ]

    @State private var skinOptions: [String: Bool] = [
        "Dark theme": true,
        "Red effects": true,
        "Glass cards": true,
        "Smooth animations": true
    ]

    @State private var miscOptions: [String: Bool] = [
        "Haptic feedback": true,
        "Sound effects": false,
        "Compact interface": false
    ]

    @State private var showBodyImporter = false

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedBackgroundImage: UIImage?
    @State private var accentIndex = 0

    @State private var showShareSheet = false
    @State private var exportFileURL: URL?

    private let palette: [Color] = [
        Color(red: 1, green: 0.025, blue: 0.035),
        .pink, .orange, .purple, .blue, .green, .cyan, .white
    ]

    private var accentColor: Color {
        palette[accentIndex]
    }

    @State private var showMusicImporter = false
    @State private var audioPlayer: AVAudioPlayer?
    @State private var musicName = "No track selected"
    @State private var isPlaying = false

    private let russian: [String: String] = [
        "Home": "Главная", "Skin": "Оформление",
        "Clean": "Очистка", "Music": "Музыка",
        "Misc": "Разное", "Account": "Аккаунт",
        "GAME": "ИГРА", "AIM": "ПРИЦЕЛ",
        "MODULES": "МОДУЛИ",
        "BODY CONFIGURATION": "НАСТРОЙКА BODY",
        "SKIN SETTINGS": "НАСТРОЙКИ ОФОРМЛЕНИЯ",
        "APPEARANCE": "ВНЕШНИЙ ВИД",
        "COLOR PALETTE": "ЦВЕТОВАЯ ПАЛИТРА",
        "CUSTOM BACKGROUND": "СВОИ ОБОИ",
        "Choose Wallpaper": "Выбрать обои",
        "Restore Default Wallpaper": "Вернуть стандартные обои",
        "Choose accent color": "Выбрать цвет",
        "CLEAN CENTER": "ЦЕНТР ОЧИСТКИ",
        "RESET MODULE SWITCHES": "СБРОСИТЬ ПЕРЕКЛЮЧАТЕЛИ",
        "MISCELLANEOUS": "ДОПОЛНИТЕЛЬНО",
        "LANGUAGE": "ЯЗЫК",
        "ACCOUNT": "АККАУНТ",
        "CONTACTS": "КОНТАКТЫ",
        "LOCAL SESSION": "ЛОКАЛЬНАЯ СЕССИЯ",
        "Key": "Ключ", "Copy": "Копировать",
        "Verification": "Проверка",
        "Not connected": "Не подключено",
        "Issued": "Выдан", "Expiry date": "Дата окончания",
        "Not available": "Недоступно", "Session": "Сессия",
        "Local": "Локальная", "Validity": "Действительность",
        "Not verified": "Не проверено",
        "Telegram Profile": "Профиль Telegram",
        "Dark theme": "Тёмная тема",
        "Red effects": "Красные эффекты",
        "Glass cards": "Стеклянные карточки",
        "Smooth animations": "Плавная анимация",
        "Haptic feedback": "Тактильный отклик",
        "Sound effects": "Звуковые эффекты",
        "Compact interface": "Компактный интерфейс",
        "Interface preview only. Settings do not connect to or modify a game.":
            "Предварительный просмотр. Настройки не подключаются к игре и не изменяют её."
    ]

    private let turkish: [String: String] = [
        "Home": "Ana Sayfa", "Skin": "Görünüm",
        "Clean": "Temizle", "Music": "Müzik",
        "Misc": "Diğer", "Account": "Hesap",
        "GAME": "OYUN", "AIM": "NİŞAN",
        "MODULES": "MODÜLLER",
        "BODY CONFIGURATION": "BODY AYARLARI",
        "SKIN SETTINGS": "GÖRÜNÜM AYARLARI",
        "APPEARANCE": "GÖRÜNÜM",
        "COLOR PALETTE": "RENK PALETİ",
        "CUSTOM BACKGROUND": "ÖZEL DUVAR KAĞIDI",
        "Choose Wallpaper": "Duvar Kağıdı Seç",
        "Restore Default Wallpaper": "Varsayılanı Geri Yükle",
        "Choose accent color": "Vurgu Rengini Seç",
        "CLEAN CENTER": "TEMİZLEME MERKEZİ",
        "RESET MODULE SWITCHES": "ANAHTARLARI SIFIRLA",
        "MISCELLANEOUS": "DİĞER",
        "LANGUAGE": "DİL",
        "ACCOUNT": "HESAP",
        "CONTACTS": "İLETİŞİM",
        "LOCAL SESSION": "YEREL OTURUM",
        "Key": "Anahtar", "Copy": "Kopyala",
        "Verification": "Doğrulama",
        "Not connected": "Bağlı değil",
        "Issued": "Veriliş", "Expiry date": "Son kullanma tarihi",
        "Not available": "Mevcut değil", "Session": "Oturum",
        "Local": "Yerel", "Validity": "Geçerlilik",
        "Not verified": "Doğrulanmadı",
        "Telegram Profile": "Telegram Profili",
        "Dark theme": "Koyu tema",
        "Red effects": "Kırmızı efektler",
        "Glass cards": "Cam kartlar",
        "Smooth animations": "Akıcı animasyonlar",
        "Haptic feedback": "Dokunsal geri bildirim",
        "Sound effects": "Ses efektleri",
        "Compact interface": "Kompakt arayüz",
        "Interface preview only. Settings do not connect to or modify a game.":
            "Yalnızca arayüz önizlemesi. Ayarlar oyuna bağlanmaz veya oyunu değiştirmez."
    ]

    private func tr(_ text: String) -> String {
        switch language {
        case "Русский": return russian[text] ?? text
        case "Türkçe": return turkish[text] ?? text
        default: return text
        }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let image = selectedBackgroundImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.55))
            } else {
                RedBackground(tint: accentColor)
            }

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        header

                        Group {
                            switch selectedTab {
                            case .home: homePage
                            case .skin: skinPage
                            case .clean: cleanPage
                            case .music: musicPage
                            case .misc: miscPage
                            case .account: accountPage
                            }
                        }
                        .id(selectedTab)
                        .transition(.softBlur)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 25)
                    .frame(maxWidth: 600)
                    .frame(maxWidth: .infinity)
                }

                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .animation(.spring(response: 0.35, dampingFraction: 0.86), value: modules)
        .animation(.spring(response: 0.35, dampingFraction: 0.86), value: skinOptions)
        .animation(.spring(response: 0.35, dampingFraction: 0.86), value: miscOptions)
        .fileImporter(
            isPresented: $showBodyImporter,
            allowedContentTypes: [.data],
            allowsMultipleSelection: false
        ) { result in
            importBodyFile(result)
        }
        .fileImporter(
            isPresented: $showMusicImporter,
            allowedContentTypes: [.audio],
            allowsMultipleSelection: false
        ) { result in
            importMusicFile(result)
        }
        .onChange(of: selectedPhoto) { newItem in
            Task {
                guard let data = try? await newItem?.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else { return }
                await MainActor.run {
                    selectedBackgroundImage = image
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = exportFileURL {
                ShareSheet(items: [url])
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(tr(selectedTab.rawValue).uppercased())
                .font(.system(size: 10, weight: .black))
                .tracking(5)
                .foregroundStyle(accentColor)

            Text("TAKO X DINO")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var homePage: some View {
        VStack(alignment: .leading, spacing: 20) {
            glassCard {
                VStack(alignment: .leading, spacing: 17) {
                    sectionTitle("FREE FIRE · AIM V2")

                    HStack(spacing: 12) {
                        smallStatus("AIMBOT", value: patchManager.isActive ? "Active" : "Not set")
                        smallStatus("VISUAL", value: patchManager.isActive ? "Patched" : "Not set")
                    }
                }
            }

            glassCard {
                VStack(alignment: .leading, spacing: 18) {
                    sectionTitle("GAME")
                    selectionBar(options: ["Free Fire", "FF Max"], selected: $selectedGame)

                    sectionTitle("AIM")
                    selectionBar(options: ["Aim V1", "Aim V2"], selected: $selectedAim)
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("MODULES")

                VStack(spacing: 0) {
                    ForEach(Array(modules.keys.sorted()), id: \.self) { name in
                        moduleRow(name)
                        if name != modules.keys.sorted().last {
                            Divider().overlay(.white.opacity(0.08)).padding(.leading, 18)
                        }
                    }
                }
                .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 22))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.12)))
            }

            bodyFileCard

            Text(tr("Interface preview only. Settings do not connect to or modify a game."))
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.4))
        }
    }

    private var bodyFileCard: some View {
        glassCard {
            VStack(alignment: .leading, spacing: 15) {
                sectionTitle("BODY CONFIGURATION")

                HStack(spacing: 12) {
                    Image(systemName: "doc.zipper")
                        .font(.system(size: 26))
                        .foregroundStyle(accentColor)

                    VStack(alignment: .leading, spacing: 5) {
                        Text("AIM BODY.3105")
                            .font(.system(size: 14, weight: .bold))

                        Text(patchManager.selectedFileName)
                            .font(.system(size: 10))
                            .foregroundStyle(.white.opacity(0.45))
                            .lineLimit(1)
                    }

                    Spacer()

                    if patchManager.isActive {
                        Text("ACTIVE")
                            .font(.system(size: 9, weight: .black))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(accentColor.opacity(0.25), in: Capsule())
                            .foregroundStyle(accentColor)
                    }
                }

                Text(patchManager.statusMessage)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))

                Button {
                    showBodyImporter = true
                } label: {
                    Label("Import .3105 File", systemImage: "folder")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .background(.white, in: RoundedRectangle(cornerRadius: 13))
                }
                .buttonStyle(.plain)

                Button {
                    patchManager.applyPatch()
                } label: {
                    HStack {
                        Image(systemName: patchManager.isActive ? "lock.fill" : "checkmark.shield")
                        Text("Apply Patch")
                            .font(.system(size: 13, weight: .bold))
                        Spacer()
                        if patchManager.isActive {
                            Text("LOCKED")
                                .font(.system(size: 9, weight: .black))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }
                    .foregroundStyle(patchManager.isActive ? .white.opacity(0.45) : .white)
                    .frame(maxWidth: .infinity)
                    .padding(15)
                    .background(
                        patchManager.isActive
                            ? AnyShapeStyle(Color.white.opacity(0.08))
                            : AnyShapeStyle(accentColor.opacity(0.85)),
                        in: RoundedRectangle(cornerRadius: 13)
                    )
                }
                .buttonStyle(.plain)
                .disabled(patchManager.isActive)

                Button {
                    if let data = patchManager.buildExport3105Data() {
                        let tmp = FileManager.default.temporaryDirectory
                            .appendingPathComponent("AIM BODY.3105")
                        try? data.write(to: tmp, options: .atomic)
                        exportFileURL = tmp
                        showShareSheet = true
                    }
                } label: {
                    Label("Export .3105", systemImage: "square.and.arrow.up")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 13))
                        .overlay(RoundedRectangle(cornerRadius: 13).stroke(.white.opacity(0.15)))
                }
                .buttonStyle(.plain)
                .disabled(patchManager.importedPackageData == nil)

                Button {
                    patchManager.restoreOriginals()
                    modules["Body"] = false
                } label: {
                    Label("Restore Originals", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .background(accentColor.opacity(patchManager.isActive ? 0.8 : 0.35), in: RoundedRectangle(cornerRadius: 13))
                }
                .buttonStyle(.plain)

                Text("Apply is locked while this patch is active. Close the target apps before switching or restoring.")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
    }

    private func importBodyFile(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let ext = url.pathExtension.lowercased()
            guard ext == "3105" || url.lastPathComponent.lowercased().contains("cache_res") || ext == "zip" else {
                patchManager.statusMessage = "Unsupported file — select .3105"
                return
            }
            patchManager.importPackage(from: url)
        case .failure:
            patchManager.statusMessage = "Import cancelled"
        }
    }

    private var skinPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("SKIN SETTINGS")

            glassCard {
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("TAKO DARK SKIN")
                                .font(.system(size: 18, weight: .black))

                            Text("Red and black interface")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.45))
                        }

                        Spacer()

                        Image(systemName: "paintpalette.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(accentColor)
                    }

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.black, accentColor.opacity(0.8), .black],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 75)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }

            sectionTitle("APPEARANCE")

            ForEach(Array(skinOptions.keys.sorted()), id: \.self) { name in
                optionRow(name, value: binding(for: name, in: $skinOptions))
            }

            sectionTitle("COLOR PALETTE")

            glassCard {
                VStack(alignment: .leading, spacing: 15) {
                    Text(tr("Choose accent color"))
                        .font(.system(size: 13, weight: .semibold))

                    HStack(spacing: 12) {
                        ForEach(palette.indices, id: \.self) { index in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    accentIndex = index
                                }
                            } label: {
                                Circle()
                                    .fill(palette[index])
                                    .frame(width: 31, height: 31)
                                    .overlay {
                                        if accentIndex == index {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 11, weight: .black))
                                                .foregroundStyle(index == 7 ? .black : .white)
                                        }
                                    }
                                    .overlay {
                                        Circle().stroke(.white.opacity(0.3), lineWidth: 1)
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            sectionTitle("CUSTOM BACKGROUND")

            glassCard {
                VStack(spacing: 14) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(tr("Choose Wallpaper"), systemImage: "photo")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(15)
                            .background(accentColor.opacity(0.7), in: RoundedRectangle(cornerRadius: 13))
                    }

                    Button {
                        selectedBackgroundImage = nil
                        selectedPhoto = nil
                    } label: {
                        Text(tr("Restore Default Wallpaper"))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
            }
        }
    }

    private var cleanPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("CLEAN CENTER")

            glassCard {
                VStack(spacing: 15) {
                    Image(systemName: "bolt.circle.fill")
                        .font(.system(size: 55))
                        .foregroundStyle(accentColor)

                    Text("INTERFACE CLEANER")
                        .font(.system(size: 17, weight: .black))
                        .tracking(1)

                    Text("Manage visual elements of this app.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.45))
                        .multilineTextAlignment(.center)

                    Button {
                        withAnimation {
                            modules = modules.mapValues { _ in false }
                        }
                    } label: {
                        Text(tr("RESET MODULE SWITCHES"))
                            .font(.system(size: 12, weight: .black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(accentColor.opacity(0.8), in: RoundedRectangle(cornerRadius: 13))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity)
            }

            Text("This only resets the switches displayed in this interface.")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.4))
        }
    }

    private var musicPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            sectionTitle("MUSIC PLAYER")

            glassCard {
                VStack(spacing: 20) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 25)
                            .fill(
                                LinearGradient(
                                    colors: [accentColor.opacity(0.8), .black],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 180)

                        Image(systemName: "waveform")
                            .font(.system(size: 65))
                            .foregroundStyle(.white)
                    }

                    Text(musicName)
                        .font(.system(size: 15, weight: .bold))
                        .lineLimit(1)

                    HStack(spacing: 35) {
                        Button {
                            if isPlaying {
                                audioPlayer?.pause()
                                isPlaying = false
                            } else if audioPlayer?.play() == true {
                                isPlaying = true
                            }
                        } label: {
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 25))
                                .foregroundStyle(.white)
                                .frame(width: 65, height: 65)
                                .background(accentColor, in: Circle())
                        }

                        Button {
                            audioPlayer?.stop()
                            audioPlayer = nil
                            musicName = "No track selected"
                            isPlaying = false
                        } label: {
                            Image(systemName: "stop.fill")
                                .font(.system(size: 20))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }

                    Button {
                        showMusicImporter = true
                    } label: {
                        Label("Choose Music", systemImage: "folder")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(15)
                            .background(.white, in: RoundedRectangle(cornerRadius: 13))
                    }
                }
            }

            Text("Choose an audio file stored on your device.")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.4))
        }
    }

    private func importMusicFile(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }

            let access = url.startAccessingSecurityScopedResource()
            defer {
                if access {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            do {
                let data = try Data(contentsOf: url)
                let player = try AVAudioPlayer(data: data)

                audioPlayer?.stop()
                audioPlayer = player
                musicName = url.deletingPathExtension().lastPathComponent

                player.prepareToPlay()
                isPlaying = player.play()
            } catch {
                musicName = "Unable to play this file"
                isPlaying = false
            }

        case .failure:
            musicName = "Music selection cancelled"
        }
    }

    private var miscPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("MISCELLANEOUS")

            ForEach(Array(miscOptions.keys.sorted()), id: \.self) { name in
                optionRow(name, value: binding(for: name, in: $miscOptions))
            }

            languageCard

            glassCard {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(accentColor)

                    Text("TAKO X DINO • iOS")
                        .font(.system(size: 12, weight: .bold))

                    Spacer()

                    Text("v1.1")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.4))
                }
            }
        }
    }

    private var accountPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("ACCOUNT")

            glassCard {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 15) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(accentColor.opacity(0.16))
                                .frame(width: 76, height: 76)

                            Image(systemName: "bolt.fill")
                                .font(.system(size: 32, weight: .black))
                                .foregroundStyle(accentColor)
                        }

                        VStack(alignment: .leading, spacing: 7) {
                            Text("TAKO X DINO")
                                .font(.system(size: 21, weight: .bold))

                            Text(tr("LOCAL SESSION"))
                                .font(.system(size: 10, weight: .black))
                                .tracking(3)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }

                    Divider().overlay(.white.opacity(0.1))

                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(tr("Key"))
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.5))

                            Text(maskedKey)
                                .font(.system(size: 15, weight: .semibold))
                        }

                        Spacer()

                        Button {
                            UIPasteboard.general.string = accessKey
                        } label: {
                            Text(tr("Copy"))
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }

                    VStack(alignment: .leading, spacing: 9) {
                        HStack {
                            Text(tr("Verification"))
                            Spacer()
                            Text(tr("Not connected"))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        .font(.system(size: 12, weight: .medium))

                        Capsule()
                            .fill(.white.opacity(0.12))
                            .frame(height: 5)
                    }
                }
            }

            glassCard {
                VStack(spacing: 0) {
                    accountInfoRow("Issued", value: "Not available")
                    accountDivider
                    accountInfoRow("Expiry date", value: "Not available")
                    accountDivider
                    accountInfoRow("Session", value: "Local")
                    accountDivider
                    accountInfoRow("Validity", value: "Not verified")
                }
            }

            sectionTitle("CONTACTS")

            linkRow("Dino", subtitle: "Telegram Profile", url: "https://t.me/dinoarchivecore")
            linkRow("Tako", subtitle: "Telegram Profile", url: "https://t.me/mrll33")

            languageCard
        }
    }

    private var languageCard: some View {
        glassCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("LANGUAGE")

                Menu {
                    Button("English") { changeLanguage(to: "English") }
                    Button("Русский") { changeLanguage(to: "Русский") }
                    Button("Türkçe") { changeLanguage(to: "Türkçe") }
                } label: {
                    HStack {
                        Text(language)
                            .foregroundStyle(.white)

                        Spacer()

                        Image(systemName: "chevron.down")
                            .foregroundStyle(accentColor)
                    }
                    .padding(14)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private func changeLanguage(to newLanguage: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            language = newLanguage
        }
    }

    private var maskedKey: String {
        guard accessKey.count > 6 else {
            return String(repeating: "•", count: accessKey.count)
        }
        return String(repeating: "•", count: max(0, accessKey.count - 4)) + accessKey.suffix(4)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(DashboardTab.allCases, id: \.self) { tab in
                Button {
                    guard selectedTab != tab else { return }

                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                        selectedTab = tab
                    }

                    if miscOptions["Haptic feedback"] == true {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                } label: {
                    VStack(spacing: 7) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 19, weight: .medium))

                        Text(tr(tab.rawValue))
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .frame(height: 68)
                    .background {
                        if selectedTab == tab {
                            RoundedRectangle(cornerRadius: 17)
                                .fill(.white.opacity(0.09))
                                .overlay(alignment: .top) {
                                    Capsule()
                                        .fill(.white)
                                        .frame(width: 38, height: 4)
                                }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(7)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 27))
        .overlay(RoundedRectangle(cornerRadius: 27).stroke(.white.opacity(0.2)))
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 5)
        .background(.black.opacity(0.65))
    }

    private func glassCard<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding(17)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(.white.opacity(0.13), lineWidth: 1)
            )
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(tr(title))
            .font(.system(size: 11, weight: .black))
            .tracking(3)
            .foregroundStyle(.white.opacity(0.8))
    }

    private func smallStatus(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tr(title))
                .font(.system(size: 10, weight: .black))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.5))

            Text(tr(value))
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 17))
    }

    @Namespace private var selectionNamespace

    private func selectionBar(
        options: [String],
        selected: Binding<String>
    ) -> some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                        selected.wrappedValue = option
                    }
                } label: {
                    Text(option)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(selected.wrappedValue == option ? .black : .white.opacity(0.55))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background {
                            if selected.wrappedValue == option {
                                Capsule()
                                    .fill(.white)
                                    .matchedGeometryEffect(
                                        id: "selection-\(options.joined())",
                                        in: selectionNamespace
                                    )
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(.black.opacity(0.55), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.12)))
    }

       private func moduleRow(_ name: String) -> some View {
        HStack {
            Text(tr(name))
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)

            Spacer()

            Toggle(
                "",
                isOn: Binding(
                    get: { modules[name] ?? false },
                    set: { newValue in
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            modules[name] = newValue
                        }
                        if name == "Body" {
                            if newValue {
                                patchManager.applyBundledBodyPatch()
                            } else {
                                patchManager.restoreOriginals()
                            }
                        }
                    }
                )
            )
            .labelsHidden()
            .tint(accentColor)
        }
        .padding(.horizontal, 17)
        .frame(height: 61)
    }

    private func optionRow(_ name: String, value: Binding<Bool>) -> some View {
        HStack {
            Text(tr(name))
                .font(.system(size: 14, weight: .semibold))

            Spacer()

            Toggle("", isOn: value)
                .labelsHidden()
                .tint(accentColor)
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.1)))
    }

    private func binding(
        for key: String,
        in dictionary: Binding<[String: Bool]>
    ) -> Binding<Bool> {
        Binding(
            get: { dictionary.wrappedValue[key] ?? false },
            set: { dictionary.wrappedValue[key] = $0 }
        )
    }

    private func accountInfoRow(_ title: String, value: String) -> some View {
        HStack {
            Text(tr(title))
                .foregroundStyle(.white.opacity(0.55))

            Spacer()

            Text(tr(value))
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .font(.system(size: 13))
        .padding(.vertical, 17)
    }

    private var accountDivider: some View {
        Divider().overlay(.white.opacity(0.08))
    }

    private func linkRow(
        _ title: String,
        subtitle: String,
        url: String
    ) -> some View {
        Group {
            if let destination = URL(string: url) {
                Link(destination: destination) {
                    HStack(spacing: 14) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(accentColor)
                            .frame(width: 43, height: 43)
                            .background(accentColor.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))

                        VStack(alignment: .leading, spacing: 6) {
                            Text(title)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)

                            Text(tr(subtitle))
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.5))
                        }

                        Spacer()

                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(accentColor)
                    }
                    .padding(16)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 19))
                    .overlay(
                        RoundedRectangle(cornerRadius: 19)
                            .stroke(.white.opacity(0.13), lineWidth: 1)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 19))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
