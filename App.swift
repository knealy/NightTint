import SwiftUI
import CoreGraphics
import Carbon

struct TintPreset: Codable, Equatable {
    var name: String
    var brightness: Double
    var redness: Double
    var whitePoint: Double
    var contrast: Double
}

class TintManager: ObservableObject {
    static let shared = TintManager()
    @Published var enabled: Bool { didSet { save(); transitionToTarget() } }
    @Published var brightness: Double { didSet { save(); applyInstant() } }
    @Published var redness: Double { didSet { save(); applyInstant() } }
    @Published var whitePoint: Double { didSet { save(); applyInstant() } }
    @Published var contrast: Double { didSet { save(); applyInstant() } }
    @Published var presets: [TintPreset] { didSet { savePresets() } }
    @Published var activePresetIdx: Int = -1; @Published var savedNotice: String? = nil

    private var curB: Double = 1.0, curR: Double = 0.0, curW: Double = 1.0, curC: Double = 1.0
    private var fadeTimer: Timer?

    init() {
        let d = UserDefaults.standard
        self.enabled = d.object(forKey: "enabled") as? Bool ?? true
        self.brightness = d.object(forKey: "brightness") as? Double ?? 0.50
        self.redness = d.object(forKey: "redness") as? Double ?? 0.70
        self.whitePoint = d.object(forKey: "whitePoint") as? Double ?? 0.85
        self.contrast = d.object(forKey: "contrast") as? Double ?? 1.00

        if let data = d.data(forKey: "presets"), let saved = try? JSONDecoder().decode([TintPreset].self, from: data), saved.count == 3 {
            self.presets = saved
        } else {
            self.presets = [
                TintPreset(name: "Mild", brightness: 0.75, redness: 0.45, whitePoint: 0.90, contrast: 1.00),
                TintPreset(name: "Deep", brightness: 0.45, redness: 0.80, whitePoint: 0.80, contrast: 1.15),
                TintPreset(name: "Cave", brightness: 0.25, redness: 0.95, whitePoint: 0.65, contrast: 1.30)
            ]
        }

        setupObservers()
        registerHotkeys()
        transitionToTarget()
    }

    func save() {
        let d = UserDefaults.standard
        d.set(enabled, forKey: "enabled"); d.set(brightness, forKey: "brightness")
        d.set(redness, forKey: "redness"); d.set(whitePoint, forKey: "whitePoint")
        d.set(contrast, forKey: "contrast")
    }

    func savePresets() {
        if let data = try? JSONEncoder().encode(presets) {
            UserDefaults.standard.set(data, forKey: "presets")
        }
    }

    func setupObservers() {
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            if self.fadeTimer == nil { self.applyInstant() }
        }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in
            self.applyInstant()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.applyInstant() }
        }
        CGDisplayRegisterReconfigurationCallback({ _, flags, _ in
            if flags.contains(.setModeFlag) || flags.contains(.addFlag) || flags.contains(.enabledFlag) {
                DispatchQueue.main.async { TintManager.shared.applyInstant() }
            }
        }, nil)
    }

    func registerHotkeys() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
            var hkID = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &hkID)
            DispatchQueue.main.async {
                let m = TintManager.shared
                switch hkID.id {
                case 1: m.enabled.toggle()
                case 2: m.enabled = true; m.brightness = min(1.0, m.brightness + 0.10)
                case 3: m.enabled = true; m.brightness = max(0.15, m.brightness - 0.10)
                case 4: m.cyclePreset()
                default: break
                }
            }
            return noErr
        }, 1, &eventType, nil, nil)

        let mods = UInt32(controlKey | optionKey | cmdKey)
        let keys: [(UInt32, Int)] = [(1, kVK_ANSI_N), (2, kVK_UpArrow), (3, kVK_DownArrow), (4, kVK_ANSI_P)]
        for (id, vk) in keys {
            var ref: EventHotKeyRef?
            RegisterEventHotKey(UInt32(vk), mods, EventHotKeyID(signature: 0x4E544E54, id: id), GetApplicationEventTarget(), 0, &ref)
        }
    }

    func loadPreset(_ idx: Int) {
        activePresetIdx = idx
        let p = presets[idx]
        brightness = p.brightness; redness = p.redness; whitePoint = p.whitePoint; contrast = p.contrast
        enabled = true
        transitionToTarget()
    }

    func saveToPreset(_ idx: Int) {
        presets[idx] = TintPreset(name: presets[idx].name, brightness: brightness, redness: redness, whitePoint: whitePoint, contrast: contrast)
        activePresetIdx = idx
    }

    func cyclePreset() {
        let next = (activePresetIdx + 1) % presets.count
        loadPreset(next)
    }

    func transitionToTarget() {
        fadeTimer?.invalidate()
        let tB = enabled ? brightness : 1.0
        let tR = enabled ? redness : 0.0
        let tW = enabled ? whitePoint : 1.0
        let tC = enabled ? contrast : 1.0
        let sB = curB, sR = curR, sW = curW, sC = curC
        var step = 0
        let totalSteps = 24

        fadeTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { timer in
            step += 1
            let t = Double(step) / Double(totalSteps)
            let ease = t * t * (3.0 - 2.0 * t)
            self.curB = sB + (tB - sB) * ease
            self.curR = sR + (tR - sR) * ease
            self.curW = sW + (tW - sW) * ease
            self.curC = sC + (tC - sC) * ease
            self.renderLUT(b: self.curB, r: self.curR, w: self.curW, c: self.curC)

            if step >= totalSteps {
                timer.invalidate()
                self.fadeTimer = nil
                if !self.enabled { CGDisplayRestoreColorSyncSettings() }
            }
        }
    }

    func applyInstant() {
        guard fadeTimer == nil else { return }
        guard enabled else {
            curB = 1.0; curR = 0.0; curW = 1.0; curC = 1.0
            CGDisplayRestoreColorSyncSettings()
            return
        }
        curB = brightness; curR = redness; curW = whitePoint; curC = contrast
        renderLUT(b: curB, r: curR, w: curW, c: curC)
    }

    func renderLUT(b: Double, r: Double, w: Double, c: Double) {
        var count: UInt32 = 0
        CGGetActiveDisplayList(0, nil, &count)
        var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
        CGGetActiveDisplayList(count, &displays, &count)

        let rMax = Float(b * w)
        let gMax = Float(b * w * (1.0 - r * 0.85))
        let bMax = Float(b * w * (1.0 - r))
        let gamma = Float(c)

        var red = [Float](repeating: 0, count: 256)
        var green = [Float](repeating: 0, count: 256)
        var blue = [Float](repeating: 0, count: 256)
        for i in 0..<256 {
            let v = pow(Float(i) / 255.0, gamma)
            red[i] = v * rMax; green[i] = v * gMax; blue[i] = v * bMax
        }
        for id in displays { CGSetDisplayTransferByTable(id, 256, &red, &green, &blue) }
    }
}

@main
struct NightTintApp: App {
    @ObservedObject private var tint = TintManager.shared

    var body: some Scene {
        MenuBarExtra("NightTint", systemImage: tint.enabled ? "moon.fill" : "moon") {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Toggle("Active", isOn: $tint.enabled).toggleStyle(.switch)
                    Spacer()
                    Text("⌃⌥⌘N").font(.caption).foregroundColor(.secondary)
                }
                Divider()
                Group {
                    Text("Brightness: \(Int(tint.brightness * 100))%  (⌃⌥⌘↑↓)").font(.subheadline)
                    Slider(value: $tint.brightness, in: 0.15...1.0)
                    Text("Redness: \(Int(tint.redness * 100))%").font(.subheadline)
                    Slider(value: $tint.redness, in: 0.0...1.0)
                    Text("White Point: \(Int(tint.whitePoint * 100))%").font(.subheadline)
                    Slider(value: $tint.whitePoint, in: 0.30...1.0)
                    Text("Contrast Curve: \(String(format: "%.2f", tint.contrast))").font(.subheadline)
                    Slider(value: $tint.contrast, in: 0.80...1.60)
                }
                Divider()
                HStack {
                    ForEach(0..<3, id: \.self) { idx in
                        Button(tint.presets[idx].name) {
                            if NSEvent.modifierFlags.contains(.option) {
                                tint.saveToPreset(idx)
                                tint.savedNotice = "Saved to \(tint.presets[idx].name)!"
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { tint.savedNotice = nil }
                            } else {
                                tint.loadPreset(idx)
                            }
                        }
                    }
                    Spacer()
                    Text("⌃⌥⌘P").font(.caption).foregroundColor(.secondary)
                }
                Text(tint.savedNotice ?? "Tip: Hold ⌥ Option + click preset to save").font(.caption2).foregroundColor(.secondary)
                Divider()
                Button("Reset & Quit") {
                    CGDisplayRestoreColorSyncSettings()
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(12)
            .frame(width: 265)
        }
        .menuBarExtraStyle(.window)
    }
}
