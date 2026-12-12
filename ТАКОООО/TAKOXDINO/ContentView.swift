
import SwiftUI
import Security
import UIKit
import AVFoundation
import PhotosUI
import UniformTypeIdentifiers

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

// MARK: - Login (unchanged)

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

    // Body file
    @State private var showBodyImporter = false
    @State private var bodyFileName = "No file selected"
    @State private var bodyFileStatus = "Not imported"
    @State private var bodyFileData: Data?

    // Background
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedBackgroundImage: UIImage?
    @State private var accentIndex = 0

    private let palette: [Color] = [
        Color(red: 1, green: 0.025, blue: 0.035),
        .pink, .orange, .purple, .blue, .green, .cyan, .white
    ]

    private var accentColor: Color {
        palette[accentIndex]
    }

    // Music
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

    // MARK: Main View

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
    }

    // MARK: Header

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

    // MARK: Home

    private var homePage: some View {
        VStack(alignment: .leading, spacing: 20) {
            glassCard {
                VStack(alignment: .leading, spacing: 17) {
                    sectionTitle("FREE FIRE · AIM V2")

                    HStack(spacing: 12) {
                        smallStatus("AIMBOT", value: "Not set")
                        smallStatus("VISUAL", value: "Not set")
                    }
                }
            }

            glassCard {
                VStack(alignment: .leading, spacing: 18) {
                    sectionTitle("GAME")

                    selectionBar(
                        options: ["Free Fire", "FF Max"],
                        selected: $selectedGame
                    )

                    sectionTitle("AIM")

                    selectionBar(
                        options: ["Aim V1", "Aim V2"],
                        selected: $selectedAim
                    )
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("MODULES")

                VStack(spacing: 0) {
                    ForEach(Array(modules.keys.sorted()), id: \.self) { name in
                        moduleRow(name)

                        if name != modules.keys.sorted().last {
                            Divider()
                                .overlay(.white.opacity(0.08))
                                .padding(.leading, 18)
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

    // MARK: Body File Card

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

                        Text(bodyFileName)
                            .font(.system(size: 10))
                            .foregroundStyle(.white.opacity(0.45))
                            .lineLimit(1)
                    }

                    Spacer()
                }

                Text(bodyFileStatus)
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
                    bodyFileData = nil
                    bodyFileName = "No file selected"
                    bodyFileStatus = "Original app settings restored"
                    modules["Body"] = false
                } label: {
                    Label("Restore Originals", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .background(accentColor.opacity(0.7), in: RoundedRectangle(cornerRadius: 13))
                }
                .buttonStyle(.plain)

                Text("The imported file is stored as data only. It is not executed or injected into a game.")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
    }

    private func importBodyFile(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }

            guard url.pathExtension.lowercased() == "3105" else {
                bodyFileStatus = "Unsupported file extension"
                return
            }

            let access = url.startAccessingSecurityScopedResource()
            defer {
                if access {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            do {
                let data = try Data(contentsOf: url)

                guard data.count <= 20 * 1024 * 1024 else {
                    bodyFileStatus = "File is too large"
                    return
                }

                bodyFileData = data
                bodyFileName = url.lastPathComponent
                bodyFileStatus = "Imported successfully · \(data.count) bytes"
            } catch {
                bodyFileStatus = "Import failed"
            }

        case .failure:
            bodyFileStatus = "Import cancelled"
        }
    }

    // MARK: Skin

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

    // MARK: Clean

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

    // MARK: Music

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

    // MARK: Misc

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

    // MARK: Account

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

            linkRow("Dino", subtitle: "Telegram Profile",
                    url: "https://t.me/dinoarchivecore")

            linkRow("Tako", subtitle: "Telegram Profile",
                    url: "https://t.me/mrll33")

            languageCard
        }
    }

    // MARK: Language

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

    // MARK: Helpers

    private var maskedKey: String {
        guard accessKey.count > 6 else {
            return String(repeating: "•", count: accessKey.count)
        }

        return String(repeating: "•", count: max(0, accessKey.count - 4))
            + accessKey.suffix(4)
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
