
import SwiftUI
import Security
import UIKit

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

// MARK: - Colors

private let red = Color(red: 1, green: 0.025, blue: 0.035)
private let cardColor = Color(red: 0.075, green: 0.075, blue: 0.08)

// MARK: - Background

private struct RedBackground: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black

                Circle()
                    .fill(red.opacity(0.45))
                    .frame(width: 240, height: 240)
                    .blur(radius: 90)
                    .position(x: proxy.size.width * 0.05,
                              y: proxy.size.height * 0.18)

                Circle()
                    .fill(red.opacity(0.35))
                    .frame(width: 270, height: 270)
                    .blur(radius: 100)
                    .position(x: proxy.size.width * 0.95,
                              y: proxy.size.height * 0.55)

                Circle()
                    .fill(red.opacity(0.25))
                    .frame(width: 220, height: 220)
                    .blur(radius: 90)
                    .position(x: proxy.size.width * 0.25,
                              y: proxy.size.height * 0.9)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Dashboard

private enum DashboardTab: String, CaseIterable {
    case home = "Home"
    case skin = "Skin"
    case clean = "Clean"
    case misc = "Misc"
    case account = "Account"

    var icon: String {
        switch self {
        case .home: return "house"
        case .skin: return "person.crop.circle"
        case .clean: return "bolt"
        case .misc: return "sun.max"
        case .account: return "person"
        }
    }
}

struct DashboardView: View {
    let accessKey: String

    @State private var selectedTab: DashboardTab = .home
    @State private var selectedGame = "Free Fire"
    @State private var selectedAim = "Aim V2"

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

    @State private var language = "English"

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RedBackground()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        header

                        switch selectedTab {
                        case .home:
                            homePage
                        case .skin:
                            skinPage
                        case .clean:
                            cleanPage
                        case .misc:
                            miscPage
                        case .account:
                            accountPage
                        }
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
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(selectedTab.rawValue.uppercased())
                .font(.system(size: 10, weight: .black))
                .tracking(5)
                .foregroundStyle(red)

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
                            Divider().overlay(.white.opacity(0.08))
                                .padding(.leading, 18)
                        }
                    }
                }
                .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 22))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.12)))
            }

            Text("Interface preview only. Settings do not connect to or modify a game.")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.4))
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
                            .foregroundStyle(red)
                    }

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.black, red.opacity(0.8), .black],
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
                        .foregroundStyle(red)

                    Text("INTERFACE CLEANER")
                        .font(.system(size: 17, weight: .black))
                        .tracking(1)

                    Text("Manage visual elements of this app.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.45))
                        .multilineTextAlignment(.center)

                    Button {
                        modules = modules.mapValues { _ in false }
                    } label: {
                        Text("RESET MODULE SWITCHES")
                            .font(.system(size: 12, weight: .black))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(red.opacity(0.8), in: RoundedRectangle(cornerRadius: 13))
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

    // MARK: Misc

    private var miscPage: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("MISCELLANEOUS")

            ForEach(Array(miscOptions.keys.sorted()), id: \.self) { name in
                optionRow(name, value: binding(for: name, in: $miscOptions))
            }

            glassCard {
                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle("LANGUAGE")

                    Menu {
                        Button("English") { language = "English" }
                        Button("Русский") { language = "Русский" }
                        Button("Türkçe") { language = "Türkçe" }
                    } label: {
                        HStack {
                            Text(language)
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundStyle(red)
                        }
                        .padding(14)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }

            glassCard {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(red)

                    Text("TAKO X DINO • iOS")
                        .font(.system(size: 12, weight: .bold))

                    Spacer()

                    Text("v1.0")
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
                                .fill(red.opacity(0.16))
                                .frame(width: 76, height: 76)

                            Image(systemName: "bolt.fill")
                                .font(.system(size: 32, weight: .black))
                                .foregroundStyle(red)
                        }

                        VStack(alignment: .leading, spacing: 7) {
                            Text("TAKO X DINO")
                                .font(.system(size: 21, weight: .bold))

                            Text("LOCAL SESSION")
                                .font(.system(size: 10, weight: .black))
                                .tracking(3)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }

                    Divider().overlay(.white.opacity(0.1))

                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Key")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.5))

                            Text(maskedKey)
                                .font(.system(size: 15, weight: .semibold))
                        }

                        Spacer()

                        Button {
                            UIPasteboard.general.string = accessKey
                        } label: {
                            Text("Copy")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }

                    VStack(alignment: .leading, spacing: 9) {
                        HStack {
                            Text("Verification")
                            Spacer()
                            Text("Not connected")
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

            linkRow(
                "Dino",
                subtitle: "Telegram Profile",
                url: "https://t.me/mrll33"
            )

            linkRow(
                "Taco",
                subtitle: "Telegram Profile",
                url: "https://t.me/dinoarchivecore"
            )

            sectionTitle("LANGUAGE")

            glassCard {
                Menu {
                    Button("English") { language = "English" }
                    Button("Русский") { language = "Русский" }
                    Button("Türkçe") { language = "Türkçe" }
                } label: {
                    HStack {
                        Text(language)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundStyle(red)
                    }
                    .foregroundStyle(.white)
                }
            }
        }
    }

    private var maskedKey: String {
        guard accessKey.count > 6 else {
            return String(repeating: "•", count: accessKey.count)
        }

        return String(repeating: "•", count: max(0, accessKey.count - 4))
            + accessKey.suffix(4)
    }

    // MARK: Bottom Navigation

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(DashboardTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 7) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 19, weight: .medium))

                        Text(tab.rawValue)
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

    // MARK: Reusable Components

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
        Text(title)
            .font(.system(size: 11, weight: .black))
            .tracking(3)
            .foregroundStyle(.white.opacity(0.8))
    }

    private func smallStatus(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 10, weight: .black))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.5))

            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 17))
    }

    private func selectionBar(
        options: [String],
        selected: Binding<String>
    ) -> some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                Button {
                    selected.wrappedValue = option
                } label: {
                    Text(option)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(
                            selected.wrappedValue == option ? .black : .white.opacity(0.55)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background {
                            if selected.wrappedValue == option {
                                Capsule().fill(.white)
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
            Text(name)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)

            Spacer()

            Toggle(
                "",
                isOn: Binding(
                    get: { modules[name] ?? false },
                    set: { modules[name] = $0 }
                )
            )
            .labelsHidden()
            .tint(red)
        }
        .padding(.horizontal, 17)
        .frame(height: 61)
    }

    private func optionRow(_ name: String, value: Binding<Bool>) -> some View {
        HStack {
            Text(name)
                .font(.system(size: 14, weight: .semibold))

            Spacer()

            Toggle("", isOn: value)
                .labelsHidden()
                .tint(red)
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
            Text(title)
                .foregroundStyle(.white.opacity(0.55))

            Spacer()

            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .font(.system(size: 13))
        .padding(.vertical, 17)
    }

    private var accountDivider: some View {
        Divider().overlay(.white.opacity(0.08))
    }

    private func linkRow(_ title: String, subtitle: String, url: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack(spacing: 14) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(red)
                    .frame(width: 43, height: 43)
                    .background(red.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))

                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)

                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.5))
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(red)
            }
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 19))
            .overlay(
                RoundedRectangle(cornerRadius: 19)
                    .stroke(.white.opacity(0.13), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
