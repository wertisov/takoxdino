
import Security
import UIKit

struct ContentView: View {
    @State private var isLoggedIn = false

    var body: some View {
        Group {
            if isLoggedIn {
                DashboardView()
            } else {
                LoginView {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isLoggedIn = true
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct LoginView: View {
    let onLaunch: () -> Void

    @State private var key = KeyStore.load()
    @State private var remember = true
    @State private var showKey = false
    @State private var errorMessage = ""

    private let red = Color(red: 1.0, green: 0.025, blue: 0.035)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            GeometryReader { proxy in
                ZStack {
                    Circle().fill(red.opacity(0.28))
                        .frame(width: 260, height: 260)
                        .blur(radius: 75)
                        .position(x: proxy.size.width * 0.12, y: proxy.size.height * 0.16)
                    Circle().fill(red.opacity(0.22))
                        .frame(width: 300, height: 300)
                        .blur(radius: 85)
                        .position(x: proxy.size.width * 0.95, y: proxy.size.height * 0.58)
                    Circle().fill(red.opacity(0.16))
                        .frame(width: 220, height: 220)
                        .blur(radius: 70)
                        .position(x: proxy.size.width * 0.18, y: proxy.size.height * 0.88)
                }
                .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                Spacer(minLength: 36)

                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(LinearGradient(colors: [red, Color(red: 0.28, green: 0.01, blue: 0.02)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 25, weight: .black))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 54, height: 54)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("TAKO X DINO")
                            .font(.system(size: 19, weight: .black, design: .rounded))
                            .tracking(1.2)
                            .foregroundStyle(.white)
                        Text("IOS • EXTERNAL")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(2.5)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }

                Spacer().frame(height: 48)

                Text("Sign In")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("TAKO X DINO ACCESS")
                    .font(.system(size: 11, weight: .medium))
                    .tracking(4)
                    .foregroundStyle(.white.opacity(0.52))
                    .padding(.top, 12)

                Spacer().frame(height: 48)

                HStack(spacing: 12) {
                    Image(systemName: "lock")
                        .foregroundStyle(.white.opacity(0.75))
                    Group {
                        if showKey {
                            TextField("Enter your key", text: $key)
                        } else {
                            SecureField("Enter your key", text: $key)
                        }
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .foregroundStyle(.white)
                    Button {
                        showKey.toggle()
                    } label: {
                        Image(systemName: showKey ? "eye" : "eye.slash")
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal, 19)
                .frame(height: 62)
                .background(.white.opacity(0.085), in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.16), lineWidth: 1))

                HStack {
                    Button {
                        remember.toggle()
                    } label: {
                        HStack(spacing: 9) {
                            Image(systemName: remember ? "checkmark.square.fill" : "square")
                                .font(.system(size: 20))
                                .foregroundStyle(remember ? .white : .white.opacity(0.55))
                            Text("Remember")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button("Paste Key") {
                        if let pasted = UIPasteboard.general.string {
                            key = pasted.trimmingCharacters(in: .whitespacesAndNewlines)
                        }
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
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
                    onLaunch()
                } label: {
                    HStack(spacing: 14) {
                        Spacer()
                        Text("Launch")
                            .font(.system(size: 20, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 19, weight: .semibold))
                        Spacer()
                    }
                    .foregroundStyle(.black)
                    .frame(height: 68)
                    .background(.white, in: RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(.plain)
                .padding(.top, 34)

                Text(errorMessage.isEmpty ? "Enter your key to open the panel." : errorMessage)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(errorMessage.isEmpty ? .white.opacity(0.48) : .red.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.top, 22)

                Spacer()
                Text("TAKO X DINO  •  iOS")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.28))
                    .padding(.bottom, 22)
            }
            .padding(.horizontal, 28)
            .frame(maxWidth: 520)
        }
    }
}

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
              let value = String(data: data, encoding: .utf8) else { return "" }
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

import SwiftUI

private let ink = Color(red: 0.035, green: 0.04, blue: 0.045)
private let panel = Color(red: 0.085, green: 0.09, blue: 0.10)
private let yellow = Color(red: 1.0, green: 0.78, blue: 0.05)

struct DashboardView: View {
    @State private var selectedTab = "ОБЗОР"
    @State private var animations = true
    @State private var compact = false
    @State private var sounds = false
    @State private var haptics = true
    @State private var scale = 1.0

    private let tabs = ["ОБЗОР", "ВИД", "НАСТРОЙКИ"]

    var body: some View {
        ZStack {
            ink.ignoresSafeArea()
            LinearGradient(colors: [yellow.opacity(0.13), .clear, .black.opacity(0.4)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    header
                    titleBlock
                    tabBar
                    if selectedTab == "ОБЗОР" { overview }
                    else if selectedTab == "ВИД" { appearance }
                    else { settings }
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 28)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(yellow)
                Image(systemName: "bolt.fill")
                    .font(.system(size: 21, weight: .black))
                    .foregroundStyle(ink)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text("TAKO X DINO")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.white)
                Text("ПАНЕЛЬ ИНТЕРФЕЙСА")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.8)
                    .foregroundStyle(yellow)
            }
            Spacer()
            Text("UI")
                .font(.system(size: 11, weight: .black))
                .foregroundStyle(yellow)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(yellow.opacity(0.12), in: Capsule())
                .overlay(Capsule().stroke(yellow.opacity(0.4), lineWidth: 1))
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("ТВОЯ ПАНЕЛЬ")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(2.2)
                    .foregroundStyle(yellow)
                Spacer()
                Circle().fill(Color.green).frame(width: 7, height: 7)
                Text("ГОТОВО")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white.opacity(0.6))
            }
            Text("Настрой свой\nинтерфейс.")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text("Визуальные параметры приложения")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.48))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(LinearGradient(colors: [panel, Color.black], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "hexagon.fill")
                        .font(.system(size: 110))
                        .foregroundStyle(yellow.opacity(0.07))
                        .rotationEffect(.degrees(12))
                        .offset(x: 18, y: -25)
                        .clipped()
                }
        )
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(yellow.opacity(0.22), lineWidth: 1))
    }

    private var tabBar: some View {
        HStack(spacing: 6) {
            ForEach(tabs, id: \.self) { tab in
                Button { withAnimation(.easeInOut(duration: 0.18)) { selectedTab = tab } } label: {
                    Text(tab)
                        .font(.system(size: 10, weight: .black))
                        .tracking(0.7)
                        .foregroundStyle(selectedTab == tab ? ink : .white.opacity(0.65))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(selectedTab == tab ? yellow : .clear, in: RoundedRectangle(cornerRadius: 11))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(panel, in: RoundedRectangle(cornerRadius: 15))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.06), lineWidth: 1))
    }

    private var overview: some View {
        VStack(spacing: 12) {
            sectionHeading("БЫСТРЫЕ ПАРАМЕТРЫ", subtitle: "Обычные настройки интерфейса")
            settingRow("Плавные анимации", detail: "Анимация элементов меню", icon: "sparkles", value: $animations)
            settingRow("Компактный режим", detail: "Более плотное расположение карточек", icon: "rectangle.compress.vertical", value: $compact)
            settingRow("Звуки интерфейса", detail: "Звуки нажатия кнопок", icon: "speaker.wave.2", value: $sounds)
            settingRow("Тактильный отклик", detail: "Виброотклик при нажатии", icon: "hand.tap", value: $haptics)
        }
    }

    private var appearance: some View {
        VStack(spacing: 12) {
            sectionHeading("ВНЕШНИЙ ВИД", subtitle: "Настрой оформление приложения")
            HStack(spacing: 12) {
                colorSwatch("ЧЁРНЫЙ", color: ink, selected: true)
                colorSwatch("ЖЁЛТЫЙ", color: yellow, selected: true)
                colorSwatch("СЕРЫЙ", color: .gray, selected: false)
            }
            .padding(15).background(panel, in: RoundedRectangle(cornerRadius: 16))
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Масштаб интерфейса", systemImage: "text.magnifyingglass")
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                    Text("\(Int(scale * 100))%").foregroundStyle(yellow).font(.system(size: 13, weight: .black))
                }
                Slider(value: $scale, in: 0.85...1.15, step: 0.05).tint(yellow)
            }
            .padding(16).background(panel, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var settings: some View {
        VStack(spacing: 12) {
            sectionHeading("НАСТРОЙКИ", subtitle: "Управление поведением интерфейса")
            settingRow("Плавные анимации", detail: "Переходы между разделами", icon: "wand.and.stars", value: $animations)
            settingRow("Звуки интерфейса", detail: "Звуковая обратная связь", icon: "waveform", value: $sounds)
            settingRow("Тактильный отклик", detail: "Отклик при взаимодействии", icon: "iphone.radiowaves.left.and.right", value: $haptics)
            HStack {
                Image(systemName: "info.circle.fill").foregroundStyle(yellow)
                Text("Это самостоятельный макет интерфейса. Он не подключается к игре и не меняет её работу.")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(yellow.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func sectionHeading(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 11, weight: .black)).tracking(1.5).foregroundStyle(yellow)
            Text(subtitle).font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.42))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private func settingRow(_ title: String, detail: String, icon: String, value: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(yellow)
                .frame(width: 38, height: 38)
                .background(yellow.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                Text(detail).font(.system(size: 10, weight: .medium)).foregroundStyle(.white.opacity(0.42))
            }
            Spacer()
            Toggle("", isOn: value).labelsHidden().tint(yellow).scaleEffect(0.88)
        }
        .padding(13)
        .background(panel, in: RoundedRectangle(cornerRadius: 15))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.055), lineWidth: 1))
    }

    private func colorSwatch(_ title: String, color: Color, selected: Bool) -> some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 10).fill(color).frame(height: 48)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? yellow : .white.opacity(0.1), lineWidth: selected ? 2 : 1))
            Text(title).font(.system(size: 9, weight: .black)).foregroundStyle(.white.opacity(0.65))
        }.frame(maxWidth: .infinity)
    }

    private var footer: some View {
        HStack {
            Text("TAKO X DINO")
                .font(.system(size: 9, weight: .black)).tracking(1.5).foregroundStyle(yellow)
            Spacer()
            Text("BLACK • YELLOW")
                .font(.system(size: 8, weight: .bold)).tracking(1.2).foregroundStyle(.white.opacity(0.3))
        }
        .padding(.top, 6)
    }
}
