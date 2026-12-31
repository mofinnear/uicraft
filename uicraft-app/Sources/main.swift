import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers

let UICRAFT_VERSION = "1.1.0"

// MARK: - Models

struct IconPackAppInfo: Codable {
    let label: String
    let png: String
    let png_256: String
    let icns: String
}

struct IconPack: Codable, Identifiable {
    let id: String
    let name: String
    let name_en: String
    let `default`: Bool
    let description: String
    let apps: [String: IconPackAppInfo]
}

struct IconPackManifest: Codable {
    let version: Int
    let packs: [IconPack]
}

struct CraftTarget: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let bundleName: String
    let accentHex: String
    let isOfficialOverride: Bool

    var appPath: String {
        let primary = "/Applications/\(bundleName).app"
        if FileManager.default.fileExists(atPath: primary) { return primary }
        let userPath = NSHomeDirectory() + "/Applications/\(bundleName).app"
        if FileManager.default.fileExists(atPath: userPath) { return userPath }
        return primary
    }

    var isInstalled: Bool {
        FileManager.default.fileExists(atPath: appPath)
    }
}

struct DiscoveredApp: Identifiable, Hashable {
    let id: String
    let name: String
    let path: String
    let isArtCraft: Bool
}

enum BackdropPreset: String, CaseIterable, Identifiable {
    case none = "原图直出 (Squircle)"
    case cyan = "天空青渐变"
    case mint = "薄荷绿渐变"
    case indigo = "星夜蓝紫"
    case sakura = "樱花粉紫"
    case tangerine = "暖阳活力橙"
    case obsidian = "深邃炭黑"

    var id: String { rawValue }

    var gradientColors: (NSColor, NSColor)? {
        switch self {
        case .none: return nil
        case .cyan: return (NSColor(hex: "#38BDF8"), NSColor(hex: "#0EA5E9"))
        case .mint: return (NSColor(hex: "#4FD1C5"), NSColor(hex: "#2C7A7B"))
        case .indigo: return (NSColor(hex: "#818CF8"), NSColor(hex: "#4F46E5"))
        case .sakura: return (NSColor(hex: "#F472B6"), NSColor(hex: "#8B5CF6"))
        case .tangerine: return (NSColor(hex: "#FB923C"), NSColor(hex: "#EA580C"))
        case .obsidian: return (NSColor(hex: "#262B36"), NSColor(hex: "#111318"))
        }
    }
}

// MARK: - Color Helpers

extension NSColor {
    convenience init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = CGFloat((int >> 16) & 0xFF) / 255.0
        let g = CGFloat((int >> 8) & 0xFF) / 255.0
        let b = CGFloat(int & 0xFF) / 255.0
        self.init(srgbRed: r, green: g, blue: b, alpha: 1.0)
    }
}

extension Color {
    init(hex: String) {
        self.init(NSColor(hex: hex))
    }
}

// MARK: - Core Engine (Exact-Pixel Bitmap Rendering, NSWorkspace, ArtCraft Overrides)

final class UICraftEngine: @unchecked Sendable {
    static let shared = UICraftEngine()

    let craftTargets: [CraftTarget] = [
        CraftTarget(id: "cadcraft", name: "CADCraft", subtitle: "计算机辅助设计与制图", bundleName: "CADCraft", accentHex: "#2EC4E6", isOfficialOverride: true),
        CraftTarget(id: "materialcraft", name: "MaterialCraft", subtitle: "程序化材质设计", bundleName: "MaterialCraft", accentHex: "#38B2AC", isOfficialOverride: true),
        CraftTarget(id: "photocraft", name: "PhotoCraft", subtitle: "图像编辑", bundleName: "PhotoCraft", accentHex: "#5B6EE1", isOfficialOverride: true),
        CraftTarget(id: "soundcraft", name: "SoundCraft", subtitle: "音频录制、编辑与混音", bundleName: "SoundCraft", accentHex: "#2B9EB3", isOfficialOverride: true),
        CraftTarget(id: "texturecraft", name: "TextureCraft", subtitle: "3D 纹理绘制", bundleName: "TextureCraft", accentHex: "#E67E22", isOfficialOverride: true),
        CraftTarget(id: "uicraft", name: "UICraft", subtitle: "UI 与应用图标美化工作室", bundleName: "UICraft", accentHex: "#EC4899", isOfficialOverride: true),
        CraftTarget(id: "artcraft", name: "ArtCraft Launcher", subtitle: "Craft 应用套件启动器", bundleName: "ArtCraft Launcher", accentHex: "#8B5CF6", isOfficialOverride: false),
        CraftTarget(id: "vectorcraft", name: "VectorCraft", subtitle: "矢量插画设计", bundleName: "VectorCraft", accentHex: "#E8573F", isOfficialOverride: true),
        CraftTarget(id: "filmcraft", name: "FilmCraft", subtitle: "视频剪辑、调色与音频", bundleName: "FilmCraft", accentHex: "#8B5CF6", isOfficialOverride: true),
        CraftTarget(id: "lightcraft", name: "LightCraft", subtitle: "照片库与 RAW 冲印", bundleName: "LightCraft", accentHex: "#F2A516", isOfficialOverride: true),
        CraftTarget(id: "pdfcraft", name: "PdfCraft", subtitle: "PDF 阅读、整理与保护", bundleName: "PdfCraft", accentHex: "#E8204F", isOfficialOverride: true),
        CraftTarget(id: "effectcraft", name: "EffectCraft", subtitle: "动态图形与视觉特效", bundleName: "EffectCraft", accentHex: "#E0368F", isOfficialOverride: true),
        CraftTarget(id: "anicraft", name: "AniCraft", subtitle: "2D 矢量动画", bundleName: "AniCraft", accentHex: "#DAC604", isOfficialOverride: true),
        CraftTarget(id: "designcraft", name: "DesignCraft", subtitle: "页面排版与出版", bundleName: "DesignCraft", accentHex: "#7BB51C", isOfficialOverride: true),
        CraftTarget(id: "figcraft", name: "FigCraft", subtitle: "界面设计与原型", bundleName: "FigCraft", accentHex: "#02DA96", isOfficialOverride: true),
        CraftTarget(id: "wordcraft", name: "WordCraft", subtitle: "写作与文档排版", bundleName: "WordCraft", accentHex: "#3F5FE0", isOfficialOverride: true),
        CraftTarget(id: "deckcraft", name: "DeckCraft", subtitle: "演示文稿与幻灯片", bundleName: "DeckCraft", accentHex: "#F07A1E", isOfficialOverride: true),
        CraftTarget(id: "gridcraft", name: "GridCraft", subtitle: "电子表格与数据", bundleName: "GridCraft", accentHex: "#1F9D55", isOfficialOverride: true),
        CraftTarget(id: "craft-anything", name: "Craft Anything", subtitle: "拆解并创造你的专属软件", bundleName: "Craft Anything", accentHex: "#4E7BFB", isOfficialOverride: true),
        CraftTarget(id: "stencilcraft", name: "StencilCraft", subtitle: "刻字、镂空与激光切割", bundleName: "StencilCraft", accentHex: "#7E3AF2", isOfficialOverride: true),
        CraftTarget(id: "loopcraft", name: "LoopCraft", subtitle: "节拍与循环音乐工作站", bundleName: "LoopCraft", accentHex: "#8A4DEA", isOfficialOverride: true),
        CraftTarget(id: "boxcraft", name: "BoxCraft", subtitle: "虚拟机管理器", bundleName: "BoxCraft", accentHex: "#0069F5", isOfficialOverride: true),
        CraftTarget(id: "notecraft", name: "NoteCraft", subtitle: "笔记、笔记本与画布页面（社区）", bundleName: "NoteCraft", accentHex: "#7A45B8", isOfficialOverride: false),
    ]

    var launcherOverridesDir: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/Application Support/ai.storyteller.artcraft-launcher/app-icon-overrides")
    }

    var launcherAppRonURL: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/Application Support/ai.storyteller.artcraft-launcher/app.ron")
    }

    /// Portable icon-packs directory resolution (no hardcoded personal machine paths).
    var iconPacksRoot: URL {
        if let envPath = ProcessInfo.processInfo.environment["UICRAFT_ICON_PACKS_DIR"], !envPath.isEmpty {
            let envURL = URL(fileURLWithPath: envPath)
            if FileManager.default.fileExists(atPath: envURL.appendingPathComponent("manifest.json").path) {
                return envURL
            }
        }
        if let bundlePacks = Bundle.main.resourceURL?.appendingPathComponent("icon-packs"),
           FileManager.default.fileExists(atPath: bundlePacks.appendingPathComponent("manifest.json").path) {
            return bundlePacks
        }
        let besideBundle = Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("icon-packs")
        if FileManager.default.fileExists(atPath: besideBundle.appendingPathComponent("manifest.json").path) {
            return besideBundle
        }
        return URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("icon-packs")
    }

    func loadPacks() -> [IconPack] {
        let manifestURL = iconPacksRoot.appendingPathComponent("manifest.json")
        guard let data = try? Data(contentsOf: manifestURL),
              let manifest = try? JSONDecoder().decode(IconPackManifest.self, from: data) else {
            return []
        }
        return manifest.packs
    }

    func resolveAssetPath(_ rawPath: String, packId: String, subdir: String, filename: String) -> URL {
        let standard = iconPacksRoot.appendingPathComponent(packId).appendingPathComponent(subdir).appendingPathComponent(filename)
        if FileManager.default.fileExists(atPath: standard.path) {
            return standard
        }
        if !rawPath.hasPrefix("/") {
            let rel = iconPacksRoot.appendingPathComponent(rawPath)
            if FileManager.default.fileExists(atPath: rel.path) {
                return rel
            }
        }
        return URL(fileURLWithPath: rawPath)
    }

    /// Display-independent, thread-safe exact-pixel bitmap renderer (avoids deprecated Retina-dependent lockFocus).
    private func renderExactBitmap(pixelSize: Int, draw: (NSRect) -> Void) -> NSBitmapImageRep? {
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pixelSize,
            pixelsHigh: pixelSize,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return nil }
        rep.size = NSSize(width: pixelSize, height: pixelSize)

        guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = ctx
        ctx.imageInterpolation = .high
        draw(NSRect(x: 0, y: 0, width: pixelSize, height: pixelSize))
        ctx.flushGraphics()
        NSGraphicsContext.restoreGraphicsState()
        return rep
    }

    /// Render any source NSImage into an exact-pixel macOS squircle icon (1024x1024 padded for Dock/Finder, or 512x512 full-bleed for cards).
    func renderMacOSSquircleIcon(from source: NSImage, backdrop: BackdropPreset, paddedForMacOS: Bool) -> NSImage {
        let canvasPx = paddedForMacOS ? 1024 : 512
        let bodySize: CGFloat = paddedForMacOS ? 832 : 512
        let inset = (CGFloat(canvasPx) - bodySize) / 2.0
        let bodyRect = NSRect(x: inset, y: inset, width: bodySize, height: bodySize)
        let cornerRadius = bodySize * 0.2237

        guard let rep = renderExactBitmap(pixelSize: canvasPx, draw: { _ in
            let path = NSBezierPath(roundedRect: bodyRect, xRadius: cornerRadius, yRadius: cornerRadius)
            NSGraphicsContext.saveGraphicsState()
            path.addClip()

            if let (c1, c2) = backdrop.gradientColors, let grad = NSGradient(starting: c1, ending: c2) {
                grad.draw(in: bodyRect, angle: -65)
                let innerMargin = bodySize * 0.10
                let drawRect = bodyRect.insetBy(dx: innerMargin, dy: innerMargin)
                self.drawAspectFit(source, in: drawRect)
            } else {
                self.drawAspectFill(source, in: bodyRect)
            }
            NSGraphicsContext.restoreGraphicsState()
        }) else {
            return source
        }

        let out = NSImage(size: NSSize(width: canvasPx, height: canvasPx))
        out.addRepresentation(rep)
        return out
    }

    private func drawAspectFill(_ image: NSImage, in rect: NSRect) {
        let s = image.size
        guard s.width > 0, s.height > 0 else { return }
        let scale = max(rect.width / s.width, rect.height / s.height)
        let w = s.width * scale
        let h = s.height * scale
        let target = NSRect(x: rect.midX - w / 2, y: rect.midY - h / 2, width: w, height: h)
        image.draw(in: target, from: .zero, operation: .sourceOver, fraction: 1.0)
    }

    private func drawAspectFit(_ image: NSImage, in rect: NSRect) {
        let s = image.size
        guard s.width > 0, s.height > 0 else { return }
        let scale = min(rect.width / s.width, rect.height / s.height)
        let w = s.width * scale
        let h = s.height * scale
        let target = NSRect(x: rect.midX - w / 2, y: rect.midY - h / 2, width: w, height: h)
        image.draw(in: target, from: .zero, operation: .sourceOver, fraction: 1.0)
    }

    func savePNG(_ image: NSImage, to url: URL, size: Int = 256) throws {
        guard let rep = renderExactBitmap(pixelSize: size, draw: { rect in
            image.draw(in: rect, from: .zero, operation: .copy, fraction: 1.0)
        }), let pngData = rep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "UICraft", code: 1, userInfo: [NSLocalizedDescriptionKey: "无法编码 PNG 图像"])
        }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try pngData.write(to: url, options: .atomic)
    }

    /// Non-destructive macOS custom icon assignment (preserves app code signature).
    @discardableResult
    func setAppBundleIcon(appPath: String, iconImage: NSImage) -> Bool {
        guard FileManager.default.fileExists(atPath: appPath) else { return false }
        let ok = NSWorkspace.shared.setIcon(iconImage, forFile: appPath, options: [])
        if ok {
            NSWorkspace.shared.noteFileSystemChanged(appPath)
        }
        return ok
    }

    @discardableResult
    func restoreAppBundleIcon(appPath: String) -> Bool {
        guard FileManager.default.fileExists(atPath: appPath) else { return false }
        let ok = NSWorkspace.shared.setIcon(nil, forFile: appPath, options: [])
        if ok {
            NSWorkspace.shared.noteFileSystemChanged(appPath)
        }
        return ok
    }

    func applyPackToCraftSuite(pack: IconPack) -> (appliedApps: Int, launcherOverrides: Int, failedApps: [String]) {
        let fallbackPack = loadPacks().first(where: { $0.id == "flat-kawaii" })
        var applied = 0
        var overrides = 0
        var failed: [String] = []
        for target in craftTargets {
            let resolvedPair: (packId: String, entry: IconPackAppInfo)? = {
                if let e = pack.apps[target.id] { return (pack.id, e) }
                if let fb = fallbackPack, let e = fb.apps[target.id] { return (fb.id, e) }
                return nil
            }()
            guard let (usePackId, entry) = resolvedPair else { continue }
            let pngURL = resolveAssetPath(entry.png, packId: usePackId, subdir: "png", filename: "\(target.id).png")
            let icnsURL = resolveAssetPath(entry.icns, packId: usePackId, subdir: "icns", filename: "\(target.id).icns")

            if target.isOfficialOverride, let cardImg = NSImage(contentsOf: pngURL) {
                let dest = launcherOverridesDir.appendingPathComponent("\(target.id).png")
                if (try? savePNG(cardImg, to: dest, size: 256)) != nil {
                    overrides += 1
                }
            }

            if target.isInstalled {
                if let rawImg = NSImage(contentsOf: pngURL) ?? NSImage(contentsOf: icnsURL) {
                    let iconImg = icnsURL.pathExtension.lowercased() == "icns"
                        ? (NSImage(contentsOf: icnsURL) ?? renderMacOSSquircleIcon(from: rawImg, backdrop: .none, paddedForMacOS: true))
                        : renderMacOSSquircleIcon(from: rawImg, backdrop: .none, paddedForMacOS: true)
                    if setAppBundleIcon(appPath: target.appPath, iconImage: iconImg) {
                        applied += 1
                    } else {
                        failed.append(target.name)
                    }
                } else {
                    failed.append(target.name)
                }
            }
        }
        return (applied, overrides, failed)
    }

    func applySingleImageToCraftTarget(target: CraftTarget, sourceURL: URL, backdrop: BackdropPreset) -> (ok: Bool, cardPreview: NSImage?, error: String?) {
        guard let src = NSImage(contentsOf: sourceURL) else {
            return (false, nil, "无法读取所选图片文件")
        }
        let cardImg = renderMacOSSquircleIcon(from: src, backdrop: backdrop, paddedForMacOS: false)
        let macImg = renderMacOSSquircleIcon(from: src, backdrop: backdrop, paddedForMacOS: true)

        var anyOK = false
        var errMsg: String?
        if target.isOfficialOverride {
            let dest = launcherOverridesDir.appendingPathComponent("\(target.id).png")
            do {
                try savePNG(cardImg, to: dest, size: 256)
                anyOK = true
            } catch {
                errMsg = error.localizedDescription
            }
        }
        if target.isInstalled {
            if setAppBundleIcon(appPath: target.appPath, iconImage: macImg) {
                anyOK = true
            } else {
                errMsg = errMsg ?? "macOS 拒绝写入 \(target.name) 图标（可能需要“App 管理”权限或应用受系统保护）"
            }
        }
        return (anyOK, anyOK ? cardImg : nil, errMsg)
    }

    func restoreCraftSuite() -> (restored: Int, failed: [String]) {
        var restored = 0
        var failed: [String] = []
        for target in craftTargets {
            let overrideURL = launcherOverridesDir.appendingPathComponent("\(target.id).png")
            if FileManager.default.fileExists(atPath: overrideURL.path) {
                try? FileManager.default.removeItem(at: overrideURL)
            }
            if target.isInstalled {
                if restoreAppBundleIcon(appPath: target.appPath) {
                    restored += 1
                } else {
                    failed.append(target.name)
                }
            }
        }
        return (restored, failed)
    }

    func scanInstalledMacApps() -> [DiscoveredApp] {
        let dirs = ["/Applications", "/Applications/Utilities", NSHomeDirectory() + "/Applications"]
        let artcraftNames = Set(craftTargets.map { $0.bundleName.lowercased() })
        var results: [DiscoveredApp] = []
        var seenPaths = Set<String>()

        for dir in dirs {
            guard let items = try? FileManager.default.contentsOfDirectory(atPath: dir) else { continue }
            for item in items where item.hasSuffix(".app") {
                let full = URL(fileURLWithPath: dir).appendingPathComponent(item).standardizedFileURL.path
                if seenPaths.contains(full) { continue }
                seenPaths.insert(full)
                let name = (item as NSString).deletingPathExtension
                results.append(DiscoveredApp(
                    id: full,
                    name: name,
                    path: full,
                    isArtCraft: artcraftNames.contains(name.lowercased())
                ))
            }
        }
        return results.sorted {
            if $0.isArtCraft != $1.isArtCraft { return $0.isArtCraft }
            return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    func refreshDock(wait: Bool = false) {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        task.arguments = ["Dock"]
        do {
            try task.run()
            if wait { task.waitUntilExit() }
        } catch {
            // Non-fatal
        }
    }

    // MARK: - Launcher Appearance Tweak (app.ron)

    func readLauncherCardShape() -> (shapePct: Int, spacingPct: Int, colourHover: Bool) {
        guard let text = try? String(contentsOf: launcherAppRonURL, encoding: .utf8) else {
            return (24, 108, true)
        }
        let shape = extractInt(pattern: "card_shape_pct:\\s*(\\d+)", in: text) ?? 0
        let spacing = extractInt(pattern: "spacing_pct:\\s*(\\d+)", in: text) ?? 100
        let hover = matchesRegex("card_colour_hover:\\s*true", in: text)
        return (shape, spacing, hover)
    }

    func writeLauncherAppearance(shapePct: Int, spacingPct: Int, colourHover: Bool) -> Result<Void, Error> {
        do {
            var text = try String(contentsOf: launcherAppRonURL, encoding: .utf8)
            let backup = launcherAppRonURL.deletingLastPathComponent().appendingPathComponent("app.ron.bak")
            if !FileManager.default.fileExists(atPath: backup.path) {
                try text.write(to: backup, atomically: true, encoding: .utf8)
            }
            var hitCount = 0
            (text, hitCount) = replaceFirstRegex("card_shape_pct:\\s*\\d+", with: "card_shape_pct:\(shapePct)", in: text, hits: hitCount)
            (text, hitCount) = replaceFirstRegex("spacing_pct:\\s*\\d+", with: "spacing_pct:\(spacingPct)", in: text, hits: hitCount)
            (text, hitCount) = replaceFirstRegex("card_colour_hover:\\s*(true|false)", with: "card_colour_hover:\(colourHover ? "true" : "false")", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("card_look_by_theme:\\s*(true|false)", with: "card_look_by_theme:false", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("spacing_by_theme:\\s*(true|false)", with: "spacing_by_theme:false", in: text, hits: hitCount)

            guard hitCount > 0 else {
                return .failure(NSError(domain: "UICraft", code: 2, userInfo: [NSLocalizedDescriptionKey: "app.ron 中未匹配到外观字段，请先启动一次 ArtCraft Launcher 生成配置"]))
            }
            try text.write(to: launcherAppRonURL, atomically: true, encoding: .utf8)
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    private func extractInt(pattern: String, in text: String) -> Int? {
        guard let re = try? NSRegularExpression(pattern: pattern),
              let match = re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range(at: 1), in: text) else { return nil }
        return Int(text[range])
    }

    private func matchesRegex(_ pattern: String, in text: String) -> Bool {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return false }
        return re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    private func replaceFirstRegex(_ pattern: String, with replacement: String, in text: String, hits: Int) -> (String, Int) {
        guard let re = try? NSRegularExpression(pattern: pattern),
              let match = re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range, in: text) else {
            return (text, hits)
        }
        var updated = text
        updated.replaceSubrange(range, with: replacement)
        return (updated, hits + 1)
    }
}

// MARK: - ViewModel

@MainActor
final class StudioViewModel: ObservableObject {
    enum SidebarTab: String, CaseIterable, Identifiable {
        case artcraft = "ArtCraft 换肤"
        case allApps = "推广至其他 App"
        case launcherUI = "Launcher 界面美化"
        var id: String { rawValue }
        var icon: String {
            switch self {
            case .artcraft: return "sparkles"
            case .allApps: return "square.grid.2x2"
            case .launcherUI: return "slider.horizontal.3"
            }
        }
    }

    @Published var tab: SidebarTab = .artcraft
    @Published var packs: [IconPack] = []
    @Published var selectedPackId: String = "flat-kawaii"
    @Published var statusBanner: String = "选择一套萌系图标风格，一键美化 ArtCraft 全家桶或推广到本机任意 App。"
    @Published var isBusy: Bool = false

    // Custom live preview cache for Tab 1 (keyed by CraftTarget.id)
    @Published var customCraftPreviews: [String: NSImage] = [:]

    // All Apps tab + cached icons to prevent synchronous NSWorkspace lag during scroll/search
    @Published var discoveredApps: [DiscoveredApp] = []
    @Published var appIconCache: [String: NSImage] = [:]
    @Published var searchText: String = ""
    @Published var selectedBackdrop: BackdropPreset = .none

    // Launcher UI tab
    @Published var cardShapePct: Double = 24
    @Published var spacingPct: Double = 108
    @Published var cardColourHover: Bool = true

    private let engine = UICraftEngine.shared

    init() {
        reload()
    }

    func reload() {
        packs = engine.loadPacks()
        if packs.isEmpty {
            statusBanner = "未找到 icon-packs/manifest.json，请确认资源包完整。"
        } else if let def = packs.first(where: { $0.default }) {
            selectedPackId = def.id
        } else if let first = packs.first {
            selectedPackId = first.id
        }

        let ron = engine.readLauncherCardShape()
        cardShapePct = Double(ron.shapePct)
        spacingPct = Double(ron.spacingPct)
        cardColourHover = ron.colourHover

        Task.detached(priority: .userInitiated) { [engine] in
            let apps = engine.scanInstalledMacApps()
            var icons: [String: NSImage] = [:]
            for app in apps {
                icons[app.id] = NSWorkspace.shared.icon(forFile: app.path)
            }
            let finalIcons = icons
            await MainActor.run {
                self.discoveredApps = apps
                self.appIconCache = finalIcons
            }
        }
    }

    var selectedPack: IconPack? {
        packs.first { $0.id == selectedPackId }
    }

    var filteredApps: [DiscoveredApp] {
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            return discoveredApps
        }
        return discoveredApps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    func applySelectedPack() {
        guard let pack = selectedPack, !isBusy else { return }
        isBusy = true
        statusBanner = "正在应用「\(pack.name)」…"
        Task.detached(priority: .userInitiated) { [engine] in
            let res = engine.applyPackToCraftSuite(pack: pack)
            var refreshedIcons: [String: NSImage] = [:]
            for t in engine.craftTargets where t.isInstalled {
                refreshedIcons[t.appPath] = NSWorkspace.shared.icon(forFile: t.appPath)
            }
            let finalIcons = refreshedIcons
            await MainActor.run {
                self.customCraftPreviews.removeAll()
                for (path, img) in finalIcons {
                    self.appIconCache[path] = img
                }
                if let uiEntry = pack.apps["uicraft"] {
                    let url = engine.resolveAssetPath(uiEntry.png, packId: pack.id, subdir: "png", filename: "uicraft.png")
                    if let img = NSImage(contentsOf: url) {
                        NSApp.applicationIconImage = img
                    }
                }
                self.isBusy = false
                let failNote = res.failedApps.isEmpty ? "" : "（\(res.failedApps.joined(separator: "、")) 写入受限）"
                self.statusBanner = "已应用「\(pack.name)」：同步 \(res.appliedApps) 个 macOS 应用图标 + \(res.launcherOverrides) 个 Launcher 卡片图标\(failNote)。"
            }
        }
    }

    func restoreAllCraft() {
        guard !isBusy else { return }
        isBusy = true
        statusBanner = "正在还原 ArtCraft 全家桶原版图标…"
        Task.detached(priority: .userInitiated) { [engine] in
            let res = engine.restoreCraftSuite()
            var refreshedIcons: [String: NSImage] = [:]
            for t in engine.craftTargets where t.isInstalled {
                refreshedIcons[t.appPath] = NSWorkspace.shared.icon(forFile: t.appPath)
            }
            let finalIcons = refreshedIcons
            await MainActor.run {
                self.customCraftPreviews.removeAll()
                for (path, img) in finalIcons {
                    self.appIconCache[path] = img
                }
                self.isBusy = false
                self.statusBanner = "已无损还原 \(res.restored) 个 ArtCraft 应用为原版图标并清理 Launcher 覆写。"
            }
        }
    }

    func pickCustomIcon(for target: CraftTarget) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .icns, .bmp, .webP]
        panel.allowsMultipleSelection = false
        panel.message = "为 \(target.name) 选择一张图片（将自动裁剪为 macOS 萌系圆角图标）"
        if panel.runModal() == .OK, let url = panel.url {
            let backdrop = selectedBackdrop
            isBusy = true
            Task.detached(priority: .userInitiated) { [engine] in
                let res = engine.applySingleImageToCraftTarget(target: target, sourceURL: url, backdrop: backdrop)
                let updatedAppIcon = target.isInstalled ? NSWorkspace.shared.icon(forFile: target.appPath) : nil
                await MainActor.run {
                    self.isBusy = false
                    if res.ok {
                        if let preview = res.cardPreview {
                            self.customCraftPreviews[target.id] = preview
                            if target.id == "uicraft" {
                                NSApp.applicationIconImage = preview
                            }
                        }
                        if let updated = updatedAppIcon {
                            self.appIconCache[target.appPath] = updated
                        }
                        self.statusBanner = "已为 \(target.name) 更换自定义图标！"
                    } else {
                        self.statusBanner = res.error ?? "更换 \(target.name) 图标失败。"
                    }
                }
            }
        }
    }

    func restoreSingleCraft(_ target: CraftTarget) {
        guard target.isInstalled else { return }
        if engine.restoreAppBundleIcon(appPath: target.appPath) {
            customCraftPreviews.removeValue(forKey: target.id)
            appIconCache[target.appPath] = NSWorkspace.shared.icon(forFile: target.appPath)
            statusBanner = "已还原 \(target.name) 原版图标。"
        } else {
            statusBanner = "还原 \(target.name) 失败，请检查写入权限。"
        }
    }

    func pickCustomIconForAnyApp(_ app: DiscoveredApp) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .icns, .bmp, .webP]
        panel.allowsMultipleSelection = false
        panel.message = "为 \(app.name) 选择一张新图标（无损应用，不破坏应用签名）"
        if panel.runModal() == .OK, let url = panel.url {
            let backdrop = selectedBackdrop
            isBusy = true
            Task.detached(priority: .userInitiated) { [engine] in
                guard let src = NSImage(contentsOf: url) else {
                    await MainActor.run {
                        self.isBusy = false
                        self.statusBanner = "无法读取图片文件。"
                    }
                    return
                }
                let rendered = engine.renderMacOSSquircleIcon(from: src, backdrop: backdrop, paddedForMacOS: true)
                let ok = engine.setAppBundleIcon(appPath: app.path, iconImage: rendered)
                await MainActor.run {
                    self.isBusy = false
                    if ok {
                        self.appIconCache[app.id] = rendered
                        self.statusBanner = "已无损美化「\(app.name)」的图标！"
                    } else {
                        self.statusBanner = "「\(app.name)」受系统保护或缺少写入权限，无法写入自定义图标。"
                    }
                }
            }
        }
    }

    func restoreAnyApp(_ app: DiscoveredApp) {
        if engine.restoreAppBundleIcon(appPath: app.path) {
            appIconCache[app.id] = NSWorkspace.shared.icon(forFile: app.path)
            statusBanner = "已还原「\(app.name)」为原版图标。"
        } else {
            statusBanner = "无法还原「\(app.name)」，请检查权限。"
        }
    }

    func applyLauncherTweaks() {
        switch engine.writeLauncherAppearance(
            shapePct: Int(cardShapePct),
            spacingPct: Int(spacingPct),
            colourHover: cardColourHover
        ) {
        case .success:
            statusBanner = "已保存 ArtCraft Launcher 外观配置（圆角 \(Int(cardShapePct))%，间距 \(Int(spacingPct))%），重启 Launcher 生效。"
        case .failure(let err):
            statusBanner = "保存失败：\(err.localizedDescription)"
        }
    }

    func refreshDock() {
        engine.refreshDock(wait: false)
        statusBanner = "已通知 macOS Dock 刷新图标缓存（Dock 会短暂闪动一次）。"
    }
}

// MARK: - SwiftUI Views

struct ContentView: View {
    @StateObject private var vm = StudioViewModel()
    private let engine = UICraftEngine.shared

    var body: some View {
        NavigationSplitView {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(LinearGradient(colors: [Color(hex: "#EC4899"), Color(hex: "#8B5CF6")], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 34, height: 34)
                        Image(systemName: "wand.and.stars")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .bold))
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("UICraft")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        Text("UI & 图标美化工作室 v\(UICRAFT_VERSION)")
                            .font(.system(size: 10.5))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 14)
                .padding(.bottom, 10)

                List(StudioViewModel.SidebarTab.allCases, selection: $vm.tab) { item in
                    Label(item.rawValue, systemImage: item.icon)
                        .font(.system(size: 13, weight: .medium))
                        .padding(.vertical, 4)
                        .tag(item)
                }
                .listStyle(.sidebar)

                Spacer()

                VStack(alignment: .leading, spacing: 6) {
                    Button {
                        vm.refreshDock()
                    } label: {
                        Label("刷新 macOS Dock", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .help("重启 Dock 进程以立刻刷新图标缓存")

                    Text("无损换肤 · 不破签名 · 一键还原")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(12)
            }
            .navigationSplitViewColumnWidth(min: 205, ideal: 220, max: 245)
        } detail: {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    if vm.isBusy {
                        ProgressView().controlSize(.small)
                    } else {
                        Image(systemName: "sparkles")
                            .foregroundColor(Color(hex: "#F472B6"))
                    }
                    Text(vm.statusBanner)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(2)
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Color(hex: "#1B1F2A"))

                Divider().opacity(0.25)

                Group {
                    switch vm.tab {
                    case .artcraft:
                        artcraftView
                    case .allApps:
                        allAppsView
                    case .launcherUI:
                        launcherUIView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(hex: "#12151C"))
            }
        }
        .preferredColorScheme(.dark)
        .frame(minWidth: 960, minHeight: 660)
    }

    // MARK: Tab 1 - ArtCraft Suite
    private var artcraftView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ArtCraft 全家桶萌系图标主题包")
                            .font(.system(size: 20, weight: .bold))
                        Text("同步美化 ArtCraft Launcher 卡片图标与 macOS 桌面/Dock 应用图标")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button("还原原版") {
                        vm.restoreAllCraft()
                    }
                    .buttonStyle(.bordered)
                    .disabled(vm.isBusy)

                    Button {
                        vm.applySelectedPack()
                    } label: {
                        Label("一键应用到全家桶", systemImage: "wand.and.stars")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(hex: "#EC4899"))
                    .disabled(vm.isBusy || vm.packs.isEmpty)
                }

                if vm.packs.isEmpty {
                    Text("未加载到内置图标主题包，请检查 UICraft.app/Contents/Resources/icon-packs/manifest.json。")
                        .font(.system(size: 13))
                        .foregroundColor(.orange)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(vm.packs) { pack in
                                let selected = pack.id == vm.selectedPackId
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(spacing: 6) {
                                        ForEach(["cadcraft", "photocraft", "soundcraft", "uicraft"], id: \.self) { aid in
                                            if let info = pack.apps[aid] {
                                                let url = engine.resolveAssetPath(info.png_256, packId: pack.id, subdir: "png", filename: "\(aid)_256.png")
                                                if let nsImg = NSImage(contentsOf: url) {
                                                    Image(nsImage: nsImg)
                                                        .resizable()
                                                        .frame(width: 34, height: 34)
                                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                                }
                                            }
                                        }
                                    }
                                    Text(pack.name)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text(pack.description)
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                        .frame(width: 190, alignment: .leading)
                                }
                                .padding(12)
                                .background(selected ? Color(hex: "#252B3B") : Color(hex: "#191D26"))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(selected ? Color(hex: "#EC4899") : Color.white.opacity(0.08), lineWidth: selected ? 2 : 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .onTapGesture {
                                    vm.selectedPackId = pack.id
                                    vm.customCraftPreviews.removeAll()
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                Text("当前主题包预览与单应用混搭")
                    .font(.system(size: 15, weight: .semibold))

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 250, maximum: 320), spacing: 14)], spacing: 14) {
                    ForEach(engine.craftTargets) { target in
                        craftCard(target)
                    }
                }
            }
            .padding(22)
        }
    }

    private func craftCard(_ target: CraftTarget) -> some View {
        let previewImg: NSImage? = {
            if let custom = vm.customCraftPreviews[target.id] {
                return custom
            }
            if let pack = vm.selectedPack, let info = pack.apps[target.id] {
                let url = engine.resolveAssetPath(info.png_256, packId: pack.id, subdir: "png", filename: "\(target.id)_256.png")
                return NSImage(contentsOf: url)
            }
            if let fb = vm.packs.first(where: { $0.id == "flat-kawaii" }), let info = fb.apps[target.id] {
                let url = engine.resolveAssetPath(info.png_256, packId: fb.id, subdir: "png", filename: "\(target.id)_256.png")
                return NSImage(contentsOf: url)
            }
            return nil
        }()

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                if let img = previewImg {
                    Image(nsImage: img)
                        .resizable()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                } else {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(Color(hex: target.accentHex).opacity(0.3))
                        .frame(width: 56, height: 56)
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(target.name)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color(hex: target.accentHex))
                        if target.isInstalled {
                            Text("已安装")
                                .font(.system(size: 10, weight: .medium))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green.opacity(0.18))
                                .foregroundColor(.green)
                                .clipShape(Capsule())
                        }
                    }
                    Text(target.subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }

            HStack(spacing: 8) {
                Button("自定义换图…") {
                    vm.pickCustomIcon(for: target)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(vm.isBusy)

                if target.isInstalled {
                    Button("还原") {
                        vm.restoreSingleCraft(target)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(vm.isBusy)
                }
                Spacer()
            }
        }
        .padding(14)
        .background(Color(hex: "#191D26"))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: Tab 2 - Promote to Any macOS App
    private var allAppsView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("全机 macOS 应用图标美化中心")
                        .font(.system(size: 20, weight: .bold))
                    Text("同一套 Squircle 萌系规范，直接推广到本机任意第三方 App（共扫描到 \(vm.discoveredApps.count) 个应用）")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Picker("圆角底框", selection: $vm.selectedBackdrop) {
                    ForEach(BackdropPreset.allCases) { preset in
                        Text(preset.rawValue).tag(preset)
                    }
                }
                .frame(width: 200)

                TextField("搜索应用…", text: $vm.searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 190)
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220, maximum: 280), spacing: 12)], spacing: 12) {
                    ForEach(vm.filteredApps) { app in
                        HStack(spacing: 10) {
                            if let cachedIcon = vm.appIconCache[app.id] {
                                Image(nsImage: cachedIcon)
                                    .resizable()
                                    .frame(width: 42, height: 42)
                            } else {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.white.opacity(0.08))
                                    .frame(width: 42, height: 42)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(app.name)
                                    .font(.system(size: 13, weight: .semibold))
                                    .lineLimit(1)
                                HStack(spacing: 6) {
                                    Button("换图标") {
                                        vm.pickCustomIconForAnyApp(app)
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(Color(hex: "#6366F1"))
                                    .controlSize(.mini)
                                    .disabled(vm.isBusy)

                                    Button("还原") {
                                        vm.restoreAnyApp(app)
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                    .disabled(vm.isBusy)
                                }
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(Color(hex: "#191D26"))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(app.isArtCraft ? Color(hex: "#EC4899").opacity(0.45) : Color.white.opacity(0.07), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 22)
            }
        }
    }

    // MARK: Tab 3 - Launcher UI Beautifier
    private var launcherUIView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("ArtCraft Launcher 界面美学调节")
                    .font(.system(size: 20, weight: .bold))
                Text("直接优化 ArtCraft Launcher 的卡片圆角、呼吸间距与悬浮高亮，告别生硬直角，自动保留原配置备份（app.ron.bak）。")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)

                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("卡片圆角柔和度 (card_shape_pct)")
                            Spacer()
                            Text("\(Int(vm.cardShapePct))%")
                                .foregroundColor(Color(hex: "#F472B6"))
                                .monospacedDigit()
                        }
                        Slider(value: $vm.cardShapePct, in: 0...100, step: 2)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("卡片呼吸间距 (spacing_pct)")
                            Spacer()
                            Text("\(Int(vm.spacingPct))%")
                                .foregroundColor(Color(hex: "#38BDF8"))
                                .monospacedDigit()
                        }
                        Slider(value: $vm.spacingPct, in: 80...140, step: 2)
                    }

                    Toggle("鼠标悬停时点亮应用主题色边框 (card_colour_hover)", isOn: $vm.cardColourHover)
                        .toggleStyle(.switch)

                    HStack(spacing: 12) {
                        Button("推荐萌系柔和预设（圆角 36% · 间距 112% · 悬浮高亮）") {
                            vm.cardShapePct = 36
                            vm.spacingPct = 112
                            vm.cardColourHover = true
                            vm.applyLauncherTweaks()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(hex: "#EC4899"))

                        Button("保存当前调节") {
                            vm.applyLauncherTweaks()
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(18)
                .background(Color(hex: "#191D26"))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(22)
        }
    }
}

// MARK: - App Entrypoint (Dual CLI + Native SwiftUI GUI)

struct UICraftApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.titleBar)
    }
}

func printCLIUsage() {
    let msg = """
    UICraft v\(UICRAFT_VERSION) — Kawaii UI & App Icon Studio for ArtCraft & macOS

    Usage:
      UICraft                                        Launch native SwiftUI GUI
      UICraft --list-packs                           List built-in icon packs
      UICraft --apply-pack [pack-id] [options]       Apply icon pack to ArtCraft Suite (default: flat-kawaii)
        --beautify-launcher                          Also apply smooth card styling to ArtCraft Launcher app.ron
        --refresh-dock                               Restart Dock to refresh cached icons
      UICraft --set-icon <app.app> <image>           Apply squircle icon non-destructively to any macOS .app
      UICraft --restore-all                          Restore original ArtCraft icons and clear overrides
      UICraft --version                              Print version
      UICraft --help | -h                            Show this help
    """
    print(msg)
}

func runCLIIfNeeded() -> Bool {
    // Filter out macOS LaunchServices / AppKit system arguments (e.g. -psn_*, -NSDocumentRevisionsDebugMode)
    let rawArgs = Array(CommandLine.arguments.dropFirst())
    var args: [String] = []
    var i = 0
    while i < rawArgs.count {
        let a = rawArgs[i]
        if a.hasPrefix("-psn_") {
            i += 1
            continue
        }
        if a.hasPrefix("-NS") || a.hasPrefix("-Apple") {
            i += 2
            continue
        }
        args.append(a)
        i += 1
    }

    if args.isEmpty { return false }

    if args.contains("--help") || args.contains("-h") {
        printCLIUsage()
        return true
    }
    if args.contains("--version") || args.contains("-v") {
        print("UICraft \(UICRAFT_VERSION)")
        return true
    }
    if args.contains("--list-packs") {
        let packs = UICraftEngine.shared.loadPacks()
        for p in packs {
            print("\(p.id)\t\(p.name)\tdefault=\(p.default)")
        }
        return true
    }
    if args.contains("--restore-all") {
        let res = UICraftEngine.shared.restoreCraftSuite()
        print("OK: Restored \(res.restored) ArtCraft apps" + (res.failed.isEmpty ? "" : " (failed: \(res.failed.joined(separator: ", ")))"))
        if args.contains("--refresh-dock") {
            UICraftEngine.shared.refreshDock(wait: true)
        }
        return true
    }
    if let idx = args.firstIndex(of: "--apply-pack") {
        let nextIsValue = (idx + 1 < args.count) && !args[idx + 1].hasPrefix("-")
        let packId = nextIsValue ? args[idx + 1] : "flat-kawaii"
        let packs = UICraftEngine.shared.loadPacks()
        guard let pack = packs.first(where: { $0.id == packId }) else {
            fputs("Error: pack '\(packId)' not found. Available: \(packs.map(\.id).joined(separator: ", "))\n", stderr)
            exit(1)
        }
        let res = UICraftEngine.shared.applyPackToCraftSuite(pack: pack)
        print("OK: Applied pack '\(pack.id)' -> \(res.appliedApps) macOS apps, \(res.launcherOverrides) launcher overrides")
        if !res.failedApps.isEmpty {
            fputs("Warning: failed to update macOS icon for: \(res.failedApps.joined(separator: ", "))\n", stderr)
        }
        if args.contains("--beautify-launcher") {
            switch UICraftEngine.shared.writeLauncherAppearance(shapePct: 36, spacingPct: 112, colourHover: true) {
            case .success: print("OK: Launcher appearance updated")
            case .failure(let e): fputs("Warning: Launcher appearance not updated: \(e.localizedDescription)\n", stderr)
            }
        }
        if args.contains("--refresh-dock") {
            UICraftEngine.shared.refreshDock(wait: true)
        }
        return true
    }
    if let idx = args.firstIndex(of: "--set-icon") {
        guard idx + 2 < args.count,
              !args[idx + 1].hasPrefix("-"),
              !args[idx + 2].hasPrefix("-") else {
            fputs("Usage: UICraft --set-icon <app_path> <image_path>\n", stderr)
            exit(1)
        }
        let appPath = args[idx + 1]
        let imgPath = args[idx + 2]
        guard FileManager.default.fileExists(atPath: appPath) else {
            fputs("Error: target app does not exist: \(appPath)\n", stderr)
            exit(1)
        }
        guard let src = NSImage(contentsOfFile: imgPath) else {
            fputs("Error: cannot read image at \(imgPath)\n", stderr)
            exit(1)
        }
        let rendered = UICraftEngine.shared.renderMacOSSquircleIcon(from: src, backdrop: .none, paddedForMacOS: true)
        let ok = UICraftEngine.shared.setAppBundleIcon(appPath: appPath, iconImage: rendered)
        print(ok ? "OK: Updated icon for \(appPath)" : "FAIL: Could not update icon for \(appPath)")
        exit(ok ? 0 : 1)
    }

    // Any unrecognized CLI flag exits with error instead of unexpectedly opening GUI
    fputs("Error: unrecognized arguments: \(args.joined(separator: " "))\n", stderr)
    printCLIUsage()
    exit(1)
}

@main
enum UICraftEntrypoint {
    static func main() {
        if !runCLIIfNeeded() {
            UICraftApp.main()
        }
    }
}
