import SwiftUI

/// TEMPORARY: tries several ways to switch the TV input, to find one that works
/// on Xiaomi TVs (KEYCODE_TV_INPUT is ignored there). Shown only in TestFlight
/// and debug builds, never in the App Store. Remove once we know the answer.
enum HDMITest {
    static var isOn: Bool {
        #if DEBUG
        return true
        #else
        return Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
        #endif
    }
}

struct HDMITestPanel: View {
    @EnvironmentObject var model: AppModel

    private struct Variant: Identifiable {
        let id: String
        let run: (AppModel) -> Void
    }

    private static func link(_ service: String, _ hw: String) -> String {
        "content://android.media.tv/passthrough/" + service + "%2F" + hw
    }

    private let groups: [(String, [Variant])] = [
        ("K: кнопки HDMI 1–4", (1...4).map { n in
            Variant(id: "K\(n)") { $0.sendRaw(code: 242 + n) } // KEYCODE_TV_INPUT_HDMI_1 = 243
        }),
        ("L: «Источник» долгим нажатием", [
            Variant(id: "L1") { $0.sendRaw(code: 178, long: true) },
        ]),
        ("D: Xiaomi (Amlogic) HDMI", [
            Variant(id: "D1") { $0.openLink(HDMITestPanel.link("com.droidlogic.tvinput", ".services.Hdmi1InputService%2FHW5")) },
            Variant(id: "D2") { $0.openLink(HDMITestPanel.link("com.droidlogic.tvinput", ".services.Hdmi2InputService%2FHW6")) },
            Variant(id: "D3") { $0.openLink(HDMITestPanel.link("com.droidlogic.tvinput", ".services.Hdmi3InputService%2FHW7")) },
            Variant(id: "D4") { $0.openLink(HDMITestPanel.link("com.droidlogic.tvinput", ".services.Hdmi4InputService%2FHW8")) },
        ]),
        ("M: Xiaomi (MediaTek) HDMI", [
            Variant(id: "M1") { $0.openLink(HDMITestPanel.link("com.mediatek.tis", ".HdmiInputService%2FHW2")) },
            Variant(id: "M2") { $0.openLink(HDMITestPanel.link("com.mediatek.tis", ".HdmiInputService%2FHW3")) },
            Variant(id: "M3") { $0.openLink(HDMITestPanel.link("com.mediatek.tis", ".HdmiInputService%2FHW4")) },
            Variant(id: "M4") { $0.openLink(HDMITestPanel.link("com.mediatek.tis", ".HdmiInputService%2FHW5")) },
        ]),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Тест HDMI (только TestFlight)")
            ForEach(groups, id: \.0) { title, variants in
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Neon.muted)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                    ForEach(variants) { v in
                        Button { v.run(model) } label: {
                            Text(v.id).font(.system(size: 16, weight: .semibold, design: .rounded))
                        }
                        .buttonStyle(GlassKeyStyle(cornerRadius: 14, height: 44))
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}
