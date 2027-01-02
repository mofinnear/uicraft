import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers

let UICRAFT_VERSION = "1.6.4"

// MARK: - Localization (Auto-detect + Live Switcher: EN / 简体中文 / 繁體中文 / 日本語 / 한국어)

enum AppLanguage: String, CaseIterable, Identifiable {
    case auto = "auto"
    case en = "en"
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case ja = "ja"
    case ko = "ko"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .auto: return "Auto / 自动"
        case .en: return "English"
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        }
    }

    var resolved: AppLanguage {
        if self != .auto { return self }
        let pref = Locale.preferredLanguages.first?.lowercased() ?? "en"
        if pref.hasPrefix("zh-hant") || pref.hasPrefix("zh-tw") || pref.hasPrefix("zh-hk") { return .zhHant }
        if pref.hasPrefix("zh") { return .zhHans }
        if pref.hasPrefix("ja") { return .ja }
        if pref.hasPrefix("ko") { return .ko }
        return .en
    }
}

struct L10n {
    let lang: AppLanguage

    private var r: AppLanguage { lang.resolved }

    func t(_ key: String) -> String {
        let table: [AppLanguage: [String: String]] = [
            .en: [
                "subtitle_app": "UI & Icon Studio",
                "tab_hub": "Craft Hub",
                "tab_artcraft": "ArtCraft Skins",
                "tab_all_apps": "All macOS Apps",
                "tab_launcher": "Launcher UI",
                "btn_refresh_dock": "Refresh macOS Dock",
                "help_refresh_dock": "Restart Dock to immediately refresh cached app icons",
                "footer_tagline": "Non-destructive · Preserves Signatures",
                "banner_welcome": "Pick a kawaii icon pack to beautify the ArtCraft Suite or any macOS app.",
                "banner_no_packs": "icon-packs/manifest.json not found. Please check app resources.",
                "banner_applying": "Applying \"%@\"…",
                "banner_applied": "Applied \"%@\": synced %d macOS apps + %d Launcher card icons%@.",
                "banner_applied_failed_suffix": " (%@ restricted)",
                "banner_restoring": "Restoring original ArtCraft icons…",
                "banner_restored": "Restored %d ArtCraft apps and cleared %d Launcher icon overrides.",
                "banner_restored_partial": "Partial restore: %d restored, %d failed (%@)%@.",
                "banner_restored_perm_suffix": " — stopped on permission denial to avoid repeated prompts",
                "banner_custom_ok": "Updated custom icon for %@!",
                "banner_custom_fail": "Failed to update icon for %@.",
                "banner_restore_one_ok": "Restored original icon for %@.",
                "banner_restore_one_override_only": "Cleared Launcher icon override for %@, but failed to restore app bundle icon (check permissions).",
                "banner_restore_one_cache_cleared": "Cleared Launcher icon override for %@.",
                "banner_restore_one_fail": "Could not restore %@. Check permissions.",
                "banner_any_ok": "Beautified icon for \"%@\"!",
                "banner_any_fail": "\"%@\" is system-protected or lacks write permission.",
                "banner_img_read_fail": "Could not read the selected image file.",
                "banner_tweak_ok": "Saved ArtCraft Launcher appearance (roundness %d%%, spacing %d%%). Restart Launcher to apply.",
                "banner_tweak_fail": "Save failed: %@",
                "banner_dock_ok": "Refreshed macOS Dock icon cache (Dock will briefly restart).",
                "header_artcraft_title": "ArtCraft Suite Kawaii Icon Packs",
                "header_artcraft_sub": "Syncs ArtCraft Launcher card icons and macOS Dock/Finder app icons together",
                "btn_restore_all": "Restore Originals",
                "btn_apply_pack": "Apply to Suite",
                "empty_packs_warn": "No built-in icon packs loaded. Check UICraft.app/Contents/Resources/icon-packs/manifest.json.",
                "section_preview_mix": "Pack Preview & Per-App Mix-and-Match",
                "badge_installed": "Installed",
                "btn_custom_pick": "Custom Image…",
                "btn_restore": "Restore",
                "panel_pick_craft": "Choose an image for %@ (auto-cropped to macOS squircle)",
                "panel_pick_any": "Choose a new icon for %@ (non-destructive, preserves signature)",
                "header_all_title": "All macOS Apps Icon Customizer",
                "header_all_sub": "Apply the same kawaii squircle standard to any macOS app (%d apps found)",
                "label_backdrop": "Backdrop",
                "placeholder_search": "Search apps…",
                "btn_change_icon": "Set Icon",
                "header_launcher_title": "ArtCraft Launcher Appearance Tweaker",
                "header_launcher_sub": "Tune card roundness, breathing spacing, and hover highlights (auto-backs up app.ron.bak).",
                "label_card_shape": "Card Aspect Ratio",
                "label_spacing": "Overall Breathing Room",
                "label_card_gap": "Grid Card Gap",
                "toggle_hover": "Accent border on hover",
                "toggle_minimal": "Minimal icon-only cards",
                "toggle_compact": "Compact density",
                "lbl_theme": "Appearance",
                "lbl_card_style": "Card Style",
                "lbl_view_mode": "Layout View",
                "lbl_icon_size": "Icon Size",
                "btn_preset_soft": "Recommended Soft Kawaii Preset (36% · 112% · Hover)",
                "btn_save_tweaks": "Save Settings",
                "label_language": "Language",
                "bd_none": "Original Image (Squircle)",
                "bd_cyan": "Sky Cyan Gradient",
                "bd_mint": "Mint Teal Gradient",
                "bd_indigo": "Twilight Indigo",
                "bd_sakura": "Sakura Pink-Violet",
                "bd_tangerine": "Warm Tangerine",
                "bd_obsidian": "Deep Charcoal",
            ],
            .zhHans: [
                "subtitle_app": "UI 与图标美化工作室",
                "tab_hub": "颜值启动台",
                "tab_artcraft": "ArtCraft 换肤",
                "tab_all_apps": "推广至其他 App",
                "tab_launcher": "Launcher 界面美化",
                "btn_refresh_dock": "刷新 macOS Dock",
                "help_refresh_dock": "重启 Dock 进程以立刻刷新图标缓存",
                "footer_tagline": "无损换肤 · 不破签名 · 一键还原",
                "banner_welcome": "选择一套萌系图标风格，一键美化 ArtCraft 全家桶或推广到本机任意 App。",
                "banner_no_packs": "未找到 icon-packs/manifest.json，请确认资源包完整。",
                "banner_applying": "正在应用「%@」…",
                "banner_applied": "已应用「%@」：同步 %d 个 macOS 应用图标 + %d 个 Launcher 卡片图标%@。",
                "banner_applied_failed_suffix": "（%@ 写入受限）",
                "banner_restoring": "正在还原 ArtCraft 全家桶原版图标…",
                "banner_restored": "已无损还原 %d 个 ArtCraft 应用为原版图标并清理 %d 个 Launcher 覆写。",
                "banner_restored_partial": "部分还原完成：成功 %d 个，失败 %d 个（%@）%@。",
                "banner_restored_perm_suffix": "（遇权限拒绝已熔断停止，请授权后重试）",
                "banner_custom_ok": "已为 %@ 更换自定义图标！",
                "banner_custom_fail": "更换 %@ 图标失败。",
                "banner_restore_one_ok": "已还原 %@ 原版图标并清理 Launcher 缓存。",
                "banner_restore_one_override_only": "已清理 %@ 的 Launcher 图标缓存，但系统应用图标还原失败（请检查权限）。",
                "banner_restore_one_cache_cleared": "已清理 %@ 的 Launcher 图标缓存。",
                "banner_restore_one_fail": "还原 %@ 失败，请检查写入权限。",
                "banner_any_ok": "已无损美化「%@」的图标！",
                "banner_any_fail": "「%@」受系统保护或缺少写入权限，无法写入自定义图标。",
                "banner_img_read_fail": "无法读取所选图片文件。",
                "banner_tweak_ok": "已保存 ArtCraft Launcher 外观配置（圆角 %d%%，间距 %d%%），重启 Launcher 生效。",
                "banner_tweak_fail": "保存失败：%@",
                "banner_dock_ok": "已通知 macOS Dock 刷新图标缓存（Dock 会短暂闪动一次）。",
                "header_artcraft_title": "ArtCraft 全家桶萌系图标主题包",
                "header_artcraft_sub": "同步美化 ArtCraft Launcher 卡片图标与 macOS 桌面/Dock 应用图标",
                "btn_restore_all": "还原原版",
                "btn_apply_pack": "一键应用到全家桶",
                "empty_packs_warn": "未加载到内置图标主题包，请检查 UICraft.app/Contents/Resources/icon-packs/manifest.json。",
                "section_preview_mix": "当前主题包预览与单应用混搭",
                "badge_installed": "已安装",
                "btn_custom_pick": "自定义换图…",
                "btn_restore": "还原",
                "panel_pick_craft": "为 %@ 选择一张图片（将自动裁剪为 macOS 萌系圆角图标）",
                "panel_pick_any": "为 %@ 选择一张新图标（无损应用，不破坏应用签名）",
                "header_all_title": "全机 macOS 应用图标美化中心",
                "header_all_sub": "同一套 Squircle 萌系规范，直接推广到本机任意第三方 App（共扫描到 %d 个应用）",
                "label_backdrop": "圆角底框",
                "placeholder_search": "搜索应用…",
                "btn_change_icon": "换图标",
                "header_launcher_title": "ArtCraft Launcher 界面美学调节",
                "header_launcher_sub": "直接优化卡片圆角、呼吸间距与悬浮高亮，告别生硬直角，自动保留备份（app.ron.bak）。",
                "label_card_shape": "卡片长宽比",
                "label_spacing": "整体留白密度",
                "label_card_gap": "卡片间距",
                "toggle_hover": "悬停点亮主题色边框",
                "toggle_minimal": "极简无文字卡片",
                "toggle_compact": "紧凑模式",
                "lbl_theme": "明暗外观",
                "lbl_card_style": "卡片风格",
                "lbl_view_mode": "视图模式",
                "lbl_icon_size": "图标大小",
                "btn_preset_soft": "推荐萌系柔和预设（圆角 36% · 间距 112% · 悬浮高亮）",
                "btn_save_tweaks": "保存当前调节",
                "label_language": "语言 / Language",
                "bd_none": "原图直出 (Squircle)",
                "bd_cyan": "天空青渐变",
                "bd_mint": "薄荷绿渐变",
                "bd_indigo": "星夜蓝紫",
                "bd_sakura": "樱花粉紫",
                "bd_tangerine": "暖阳活力橙",
                "bd_obsidian": "深邃炭黑",
            ],
            .zhHant: [
                "subtitle_app": "UI 與圖示美化工作室",
                "tab_hub": "顏值啟動台",
                "tab_artcraft": "ArtCraft 換膚",
                "tab_all_apps": "推廣至其他 App",
                "tab_launcher": "Launcher 介面美化",
                "btn_refresh_dock": "重新整理 macOS Dock",
                "help_refresh_dock": "重啟 Dock 以立即更新圖示快取",
                "footer_tagline": "無損換膚 · 不破簽名 · 一鍵還原",
                "banner_welcome": "選擇一套萌系圖示風格，一鍵美化 ArtCraft 全家桶或本機任意 App。",
                "banner_no_packs": "找不到 icon-packs/manifest.json，請確認資源包完整。",
                "banner_applying": "正在套用「%@」…",
                "banner_applied": "已套用「%@」：同步 %d 個 macOS 應用圖示 + %d 個 Launcher 卡片圖示%@。",
                "banner_applied_failed_suffix": "（%@ 寫入受限）",
                "banner_restoring": "正在還原 ArtCraft 全家桶原版圖示…",
                "banner_restored": "已無損還原 %d 個 ArtCraft 應用並清理 %d 個 Launcher 覆寫。",
                "banner_restored_partial": "部分還原完成：成功 %d 個，失敗 %d 個（%@）%@。",
                "banner_restored_perm_suffix": "（遇權限拒絕已熔斷停止）",
                "banner_custom_ok": "已為 %@ 更換自訂圖示！",
                "banner_custom_fail": "更換 %@ 圖示失敗。",
                "banner_restore_one_ok": "已還原 %@ 原版圖示並清理 Launcher 快取。",
                "banner_restore_one_override_only": "已清理 %@ 的 Launcher 圖示快取，但系統應用圖示還原失敗。",
                "banner_restore_one_cache_cleared": "已清理 %@ 的 Launcher 圖示快取。",
                "banner_restore_one_fail": "還原 %@ 失敗，請檢查寫入權限。",
                "banner_any_ok": "已無損美化「%@」的圖示！",
                "banner_any_fail": "「%@」受系統保護或缺少寫入權限。",
                "banner_img_read_fail": "無法讀取所選圖片檔案。",
                "banner_tweak_ok": "已儲存 ArtCraft Launcher 外觀設定（圓角 %d%%，間距 %d%%），重啟 Launcher 生效。",
                "banner_tweak_fail": "儲存失敗：%@",
                "banner_dock_ok": "已通知 macOS Dock 重新整理圖示快取。",
                "header_artcraft_title": "ArtCraft 全家桶萌系圖示主題包",
                "header_artcraft_sub": "同步美化 ArtCraft Launcher 卡片圖示與 macOS 桌面/Dock 應用圖示",
                "btn_restore_all": "還原原版",
                "btn_apply_pack": "一鍵套用至全家桶",
                "empty_packs_warn": "未載入內建圖示主題包，請檢查資源檔案。",
                "section_preview_mix": "目前主題包預覽與單應用混搭",
                "badge_installed": "已安裝",
                "btn_custom_pick": "自訂換圖…",
                "btn_restore": "還原",
                "panel_pick_craft": "為 %@ 選擇一張圖片（自動裁切為 macOS 圓角圖示）",
                "panel_pick_any": "為 %@ 選擇一張新圖示（無損套用，不破壞簽名）",
                "header_all_title": "全機 macOS 應用圖示美化中心",
                "header_all_sub": "同一套 Squircle 萌系規範，直接推廣至本機任意第三方 App（共掃描 %d 個）",
                "label_backdrop": "圓角底框",
                "placeholder_search": "搜尋應用…",
                "btn_change_icon": "換圖示",
                "header_launcher_title": "ArtCraft Launcher 介面美學調節",
                "header_launcher_sub": "視覺化調整卡片圓角、呼吸間距與懸浮高亮（自動備份 app.ron.bak）。",
                "label_card_shape": "卡片長寬比",
                "label_spacing": "整體留白密度",
                "label_card_gap": "卡片間距",
                "toggle_hover": "懸停點亮主題色邊框",
                "toggle_minimal": "極簡無文字卡片",
                "toggle_compact": "緊湊模式",
                "lbl_theme": "明暗外觀",
                "lbl_card_style": "卡片風格",
                "lbl_view_mode": "檢視模式",
                "lbl_icon_size": "圖示大小",
                "btn_preset_soft": "推薦萌系柔和預設（圓角 36% · 間距 112% · 懸浮高亮）",
                "btn_save_tweaks": "儲存目前調節",
                "label_language": "語言 / Language",
                "bd_none": "原圖直出 (Squircle)",
                "bd_cyan": "天空青漸層",
                "bd_mint": "薄荷綠漸層",
                "bd_indigo": "星夜藍紫",
                "bd_sakura": "櫻花粉紫",
                "bd_tangerine": "暖陽活力橙",
                "bd_obsidian": "深邃炭黑",
            ],
            .ja: [
                "subtitle_app": "UI＆アイコン美化スタジオ",
                "tab_hub": "ランチャーハブ",
                "tab_artcraft": "ArtCraft 着せ替え",
                "tab_all_apps": "他の macOS アプリ",
                "tab_launcher": "Launcher 外観調整",
                "btn_refresh_dock": "Dock を再読み込み",
                "help_refresh_dock": "Dock を再起動してアイコンキャッシュを即時更新します",
                "footer_tagline": "非破壊 · 署名維持 · ワンクリック復元",
                "banner_welcome": "かわいいアイコンパックを選んで、ArtCraft やお好きな macOS アプリを美化しましょう。",
                "banner_no_packs": "icon-packs/manifest.json が見つかりません。",
                "banner_applying": "「%@」を適用中…",
                "banner_applied": "「%@」を適用完了：%d 個の macOS アプリ + %d 個の Launcher カードを同期%@。",
                "banner_applied_failed_suffix": "（%@ は書き込み制限）",
                "banner_restoring": "ArtCraft の標準アイコンを復元中…",
                "banner_restored": "%d 個の ArtCraft アプリを標準アイコンに復元し、%d 個の Launcher 上書きを解除しました。",
                "banner_restored_partial": "一部復元：成功 %d 個、失敗 %d 個（%@）%@。",
                "banner_restored_perm_suffix": "（権限エラーにより中断しました）",
                "banner_custom_ok": "%@ のカスタムアイコンを更新しました！",
                "banner_custom_fail": "%@ のアイコン更新に失敗しました。",
                "banner_restore_one_ok": "%@ を標準アイコンに復元しました。",
                "banner_restore_one_override_only": "%@ の Launcher キャッシュを削除しましたが、アプリ本体の復元に失敗しました。",
                "banner_restore_one_cache_cleared": "%@ の Launcher アイコンキャッシュを削除しました。",
                "banner_restore_one_fail": "%@ の復元に失敗しました。権限を確認してください。",
                "banner_any_ok": "「%@」のアイコンを美化しました！",
                "banner_any_fail": "「%@」はシステム保護されているか書き込み権限がありません。",
                "banner_img_read_fail": "選択した画像ファイルを読み込めません。",
                "banner_tweak_ok": "Launcher 外観を保存しました（角丸 %d%%、余白 %d%%）。再起動で反映されます。",
                "banner_tweak_fail": "保存失敗：%@",
                "banner_dock_ok": "macOS Dock のアイコンキャッシュを更新しました。",
                "header_artcraft_title": "ArtCraft スイート かわいいアイコンパック",
                "header_artcraft_sub": "ArtCraft Launcher のカードと macOS の Dock / Finder アイコンを一括同期",
                "btn_restore_all": "すべて復元",
                "btn_apply_pack": "一括適用",
                "empty_packs_warn": "内蔵アイコンパックを読み込めませんでした。",
                "section_preview_mix": "プレビュー＆アプリ別カスタマイズ",
                "badge_installed": "導入済",
                "btn_custom_pick": "画像を選択…",
                "btn_restore": "復元",
                "panel_pick_craft": "%@ の画像を選択（macOS スクワークルに自動整形）",
                "panel_pick_any": "%@ の新しいアイコンを選択（非破壊・署名維持）",
                "header_all_title": "全 macOS アプリ アイコン美化センター",
                "header_all_sub": "同じかわいいスクワークル基準をあらゆる macOS アプリに適用（%d 個検出）",
                "label_backdrop": "背景フレーム",
                "placeholder_search": "アプリを検索…",
                "btn_change_icon": "変更",
                "header_launcher_title": "ArtCraft Launcher 外観カスタマイズ",
                "header_launcher_sub": "カードの角丸・余白・ホバー発光を直感調整（app.ron.bak を自動バックアップ）。",
                "label_card_shape": "カード縦横比",
                "label_spacing": "全体の余白",
                "label_card_gap": "カード間隔",
                "toggle_hover": "ホバー時にテーマ色で枠を強調",
                "toggle_minimal": "ミニマルカード",
                "toggle_compact": "コンパクト密度",
                "lbl_theme": "外観",
                "lbl_card_style": "カードスタイル",
                "lbl_view_mode": "表示モード",
                "lbl_icon_size": "アイコンサイズ",
                "btn_preset_soft": "おすすめソフト萌えプリセット（36% · 112% · ホバー）",
                "btn_save_tweaks": "設定を保存",
                "label_language": "言語 / Language",
                "bd_none": "元画像そのまま (Squircle)",
                "bd_cyan": "スカイシアン",
                "bd_mint": "ミントティール",
                "bd_indigo": "トワイライト藍紫",
                "bd_sakura": "サクラピンク紫",
                "bd_tangerine": "サンセットオレンジ",
                "bd_obsidian": "ディープチャコール",
            ],
            .ko: [
                "subtitle_app": "UI & 아이콘 꾸미기 스튜디오",
                "tab_hub": "런처 허브",
                "tab_artcraft": "ArtCraft 테마",
                "tab_all_apps": "모든 macOS 앱",
                "tab_launcher": "Launcher UI 조정",
                "btn_refresh_dock": "macOS Dock 새로고침",
                "help_refresh_dock": "Dock을 재시작하여 아이콘 캐시를 즉시 갱신합니다",
                "footer_tagline": "비파괴 · 서명 유지 · 원클릭 복원",
                "banner_welcome": "귀여운 아이콘 팩을 선택해 ArtCraft 제품군과 모든 macOS 앱을 꾸며보세요.",
                "banner_no_packs": "icon-packs/manifest.json 파일을 찾을 수 없습니다.",
                "banner_applying": "「%@」 적용 중…",
                "banner_applied": "「%@」 적용 완료: macOS 앱 %d개 + Launcher 카드 %d개 동기화%@.",
                "banner_applied_failed_suffix": " (%@ 권한 제한)",
                "banner_restoring": "ArtCraft 기본 아이콘 복원 중…",
                "banner_restored": "ArtCraft 앱 %d개의 기본 아이콘을 복원하고 Launcher 덮어쓰기 %d개를 정리했습니다.",
                "banner_restored_partial": "부분 복원: 성공 %d개, 실패 %d개 (%@)%@.",
                "banner_restored_perm_suffix": " (권한 거부로 중단됨)",
                "banner_custom_ok": "%@ 사용자 지정 아이콘이 적용되었습니다!",
                "banner_custom_fail": "%@ 아이콘 변경에 실패했습니다.",
                "banner_restore_one_ok": "%@ 기본 아이콘을 복원했습니다.",
                "banner_restore_one_override_only": "%@ Launcher 캐시는 정리했으나 앱 아이콘 복원에 실패했습니다.",
                "banner_restore_one_cache_cleared": "%@ Launcher 아이콘 캐시를 정리했습니다.",
                "banner_restore_one_fail": "%@ 복원에 실패했습니다. 권한을 확인하세요.",
                "banner_any_ok": "「%@」 아이콘이 적용되었습니다!",
                "banner_any_fail": "「%@」은(는) 시스템 보호 앱이거나 쓰기 권한이 없습니다.",
                "banner_img_read_fail": "선택한 이미지 파일을 읽을 수 없습니다.",
                "banner_tweak_ok": "Launcher 외관 설정 저장됨 (둥글기 %d%%, 간격 %d%%). 재시작 후 적용됩니다.",
                "banner_tweak_fail": "저장 실패: %@",
                "banner_dock_ok": "macOS Dock 아이콘 캐시를 새로고침했습니다.",
                "header_artcraft_title": "ArtCraft 제품군 귀여운 아이콘 팩",
                "header_artcraft_sub": "ArtCraft Launcher 카드 아이콘과 macOS Dock/Finder 아이콘을 한 번에 동기화",
                "btn_restore_all": "기본값 복원",
                "btn_apply_pack": "전체 일괄 적용",
                "empty_packs_warn": "내장 아이콘 팩을 불러오지 못했습니다.",
                "section_preview_mix": "팩 미리보기 및 개별 커스텀",
                "badge_installed": "설치됨",
                "btn_custom_pick": "이미지 선택…",
                "btn_restore": "복원",
                "panel_pick_craft": "%@ 이미지 선택 (macOS 스쿼클 자동 적용)",
                "panel_pick_any": "%@ 새 아이콘 선택 (비파괴, 서명 유지)",
                "header_all_title": "모든 macOS 앱 아이콘 꾸미기",
                "header_all_sub": "동일한 귀여운 스쿼클 스타일을 모든 macOS 앱에 적용 (%d개 발견)",
                "label_backdrop": "배경 프레임",
                "placeholder_search": "앱 검색…",
                "btn_change_icon": "아이콘 변경",
                "header_launcher_title": "ArtCraft Launcher 외관 설정",
                "header_launcher_sub": "카드 둥글기, 간격 및 호버 강조 효과를 조정합니다 (app.ron.bak 자동 백업).",
                "label_card_shape": "카드 종횡비",
                "label_spacing": "전체 여백 밀도",
                "label_card_gap": "카드 간격",
                "toggle_hover": "호버 시 테마 색상 테두리 강조",
                "toggle_minimal": "미니멀 카드",
                "toggle_compact": "컴팩트 밀도",
                "lbl_theme": "화면 모드",
                "lbl_card_style": "카드 스타일",
                "lbl_view_mode": "보기 모드",
                "lbl_icon_size": "아이콘 크기",
                "btn_preset_soft": "추천 소프트 프리셋 (36% · 112% · 호버)",
                "btn_save_tweaks": "설정 저장",
                "label_language": "언어 / Language",
                "bd_none": "원본 이미지 (Squircle)",
                "bd_cyan": "스카이 시안",
                "bd_mint": "민트 틸",
                "bd_indigo": "트와일라잇 인디고",
                "bd_sakura": "사쿠라 핑크-바이올렛",
                "bd_tangerine": "웜 탠저린",
                "bd_obsidian": "딥 차콜",
            ],
        ]
        return table[r]?[key] ?? table[.en]?[key] ?? key
    }

    func packName(_ pack: IconPack) -> String {
        switch r {
        case .zhHans, .zhHant: return pack.name
        case .ja:
            switch pack.id {
            case "flat-kawaii": return "ミニマルフラット萌え (Style E)"
            case "clay-3d": return "3D クレイトイ風 (Style A)"
            case "flat-cats": return "癒やし系ネコ家族 (Style B)"
            case "plush-jelly": return "ぬいぐるみ＆ゼリーガラス (Style C)"
            case "pixel-tools": return "レトロピクセル擬人化 (Style D)"
            case "official-original": return "ArtCraft 公式オリジナル"
            default: return pack.name_en
            }
        case .ko:
            switch pack.id {
            case "flat-kawaii": return "미니멀 플랫 귀여움 (Style E)"
            case "clay-3d": return "3D 클레이 토이 (Style A)"
            case "flat-cats": return "힐링 고양이 패밀리 (Style B)"
            case "plush-jelly": return "플러시 & 젤리 글래스 (Style C)"
            case "pixel-tools": return "레트로 픽셀 도구 (Style D)"
            case "official-original": return "ArtCraft 공식 오리지널"
            default: return pack.name_en
            }
        default:
            return pack.name_en
        }
    }

    func packDesc(_ pack: IconPack) -> String {
        switch r {
        case .zhHans, .zhHant: return pack.description
        case .ja:
            switch pack.id {
            case "flat-kawaii": return "全 23 アプリ対応のフラット幾何学アイコン。小サイズでもくっきり。"
            case "clay-3d": return "立体クレイ質感のキュートなマスコット風デザイン。"
            case "flat-cats": return "職業ごとのかわいいネコで統一された癒やし系パック。"
            case "plush-jelly": return "すりガラスとふわふわ質感が映えるプレミアム仕様。"
            case "pixel-tools": return "かわいい表情つきのドット絵クリエイティブツール。"
            case "official-original": return "ArtCraft 本来の公式アイコンに戻します。"
            default: return pack.name_en
            }
        case .ko:
            switch pack.id {
            case "flat-kawaii": return "전체 23개 앱을 지원하는 깔끔한 플랫 지오메트리 귀여운 스타일."
            case "clay-3d": return "입체 클레이 피규어 감성의 귀여운 마스코트 스타일."
            case "flat-cats": return "직업별 귀여운 고양이로 통일된 힐링 아이콘 팩."
            case "plush-jelly": return "반투명 젤리 글래스와 포근한 플러시 질감."
            case "pixel-tools": return "귀여운 표정이 담긴 레트로 픽셀 도구 아이콘."
            case "official-original": return "ArtCraft 기본 공식 아이콘으로 언제든 되돌릴 수 있습니다."
            default: return pack.name_en
            }
        default:
            switch pack.id {
            case "flat-kawaii": return "Crisp flat geometric kawaii icons covering all 23 Craft Suite apps."
            case "clay-3d": return "Pixar-like 3D soft clay toy mascots for macOS (all 23 apps)."
            case "flat-cats": return "Unified occupational kawaii cat family across all 23 apps."
            case "plush-jelly": return "Frosted candy jelly glass with soft plush mascots (all 23 apps)."
            case "pixel-tools": return "Neo-retro kawaii anthropomorphic creative tools (all 23 apps)."
            case "official-original": return "Original built-in ArtCraft icons — switch back anytime."
            default: return pack.name_en
            }
        }
    }

    func appSubtitle(_ target: CraftTarget) -> String {
        switch r {
        case .zhHans, .zhHant: return target.subtitleZh
        default: return target.subtitleEn
        }
    }
}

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
    let subtitleZh: String
    let subtitleEn: String
    let bundleName: String
    let accentHex: String
    let isOfficialOverride: Bool
    var customAppPath: String? = nil

    var appPath: String {
        if let customAppPath { return customAppPath }
        let primary = "/Applications/\(bundleName).app"
        if FileManager.default.fileExists(atPath: primary) { return primary }
        let userPath = NSHomeDirectory() + "/Applications/\(bundleName).app"
        if FileManager.default.fileExists(atPath: userPath) { return userPath }
        return primary
    }

    var isInstalled: Bool {
        FileManager.default.fileExists(atPath: appPath)
    }

    var installedVersion: String? {
        guard isInstalled,
              let bundle = Bundle(path: appPath),
              let ver = bundle.infoDictionary?["CFBundleShortVersionString"] as? String else { return nil }
        return ver
    }

    var hubCategory: String {
        switch id {
        case "photocraft", "lightcraft", "lenscraft", "vectorcraft", "designcraft", "figcraft", "stencilcraft", "filmcraft", "effectcraft", "anicraft":
            return "visual"
        case "memocraft", "notecraft", "pdfcraft", "gridcraft", "wordcraft", "deckcraft":
            return "office"
        case "soundcraft", "loopcraft", "cadcraft", "materialcraft", "texturecraft":
            return "studio"
        default:
            return "system"
        }
    }
}

struct DiscoveredApp: Identifiable, Hashable {
    let id: String
    let name: String
    let path: String
    let isArtCraft: Bool
}

enum BackdropPreset: String, CaseIterable, Identifiable {
    case none = "bd_none"
    case cyan = "bd_cyan"
    case mint = "bd_mint"
    case indigo = "bd_indigo"
    case sakura = "bd_sakura"
    case tangerine = "bd_tangerine"
    case obsidian = "bd_obsidian"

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
        CraftTarget(id: "cadcraft", name: "CADCraft", subtitleZh: "计算机辅助设计与制图", subtitleEn: "Computer-aided design & drafting", bundleName: "CADCraft", accentHex: "#2EC4E6", isOfficialOverride: true),
        CraftTarget(id: "materialcraft", name: "MaterialCraft", subtitleZh: "程序化材质设计", subtitleEn: "Procedural material design", bundleName: "MaterialCraft", accentHex: "#38B2AC", isOfficialOverride: true),
        CraftTarget(id: "photocraft", name: "PhotoCraft", subtitleZh: "图像编辑", subtitleEn: "Image editing", bundleName: "PhotoCraft", accentHex: "#5B6EE1", isOfficialOverride: true),
        CraftTarget(id: "soundcraft", name: "SoundCraft", subtitleZh: "音频录制、编辑与混音", subtitleEn: "Audio recording, editing & mixing", bundleName: "SoundCraft", accentHex: "#2B9EB3", isOfficialOverride: true),
        CraftTarget(id: "texturecraft", name: "TextureCraft", subtitleZh: "3D 纹理绘制", subtitleEn: "3D texture painting", bundleName: "TextureCraft", accentHex: "#E67E22", isOfficialOverride: true),
        CraftTarget(id: "uicraft", name: "UICraft", subtitleZh: "UI 与应用图标美化工作室", subtitleEn: "UI & App icon beautifier", bundleName: "UICraft", accentHex: "#EC4899", isOfficialOverride: true),
        CraftTarget(id: "artcraft", name: "ArtCraft Launcher", subtitleZh: "Craft 应用套件启动器", subtitleEn: "Craft App Suite launcher", bundleName: "ArtCraft Launcher", accentHex: "#8B5CF6", isOfficialOverride: false),
        CraftTarget(id: "vectorcraft", name: "VectorCraft", subtitleZh: "矢量插画设计", subtitleEn: "Vector illustration", bundleName: "VectorCraft", accentHex: "#E8573F", isOfficialOverride: true),
        CraftTarget(id: "filmcraft", name: "FilmCraft", subtitleZh: "视频剪辑、调色与音频", subtitleEn: "Video editing, color & sound", bundleName: "FilmCraft", accentHex: "#8B5CF6", isOfficialOverride: true),
        CraftTarget(id: "lightcraft", name: "LightCraft", subtitleZh: "照片库与 RAW 冲印", subtitleEn: "Photo library & RAW development", bundleName: "LightCraft", accentHex: "#F2A516", isOfficialOverride: true),
        CraftTarget(id: "pdfcraft", name: "PdfCraft", subtitleZh: "PDF 阅读、整理与保护", subtitleEn: "Reading, organizing & protecting PDFs", bundleName: "PdfCraft", accentHex: "#E8204F", isOfficialOverride: true),
        CraftTarget(id: "effectcraft", name: "EffectCraft", subtitleZh: "动态图形与视觉特效", subtitleEn: "Motion graphics & visual effects", bundleName: "EffectCraft", accentHex: "#E0368F", isOfficialOverride: true),
        CraftTarget(id: "anicraft", name: "AniCraft", subtitleZh: "2D 矢量动画", subtitleEn: "2D vector animation", bundleName: "AniCraft", accentHex: "#DAC604", isOfficialOverride: true),
        CraftTarget(id: "designcraft", name: "DesignCraft", subtitleZh: "页面排版与出版", subtitleEn: "Page layout & publishing", bundleName: "DesignCraft", accentHex: "#7BB51C", isOfficialOverride: true),
        CraftTarget(id: "figcraft", name: "FigCraft", subtitleZh: "界面设计与原型", subtitleEn: "Interface design & prototyping", bundleName: "FigCraft", accentHex: "#02DA96", isOfficialOverride: true),
        CraftTarget(id: "wordcraft", name: "WordCraft", subtitleZh: "写作与文档排版", subtitleEn: "Writing & document design", bundleName: "WordCraft", accentHex: "#3F5FE0", isOfficialOverride: true),
        CraftTarget(id: "deckcraft", name: "DeckCraft", subtitleZh: "演示文稿与幻灯片", subtitleEn: "Presentations & slide shows", bundleName: "DeckCraft", accentHex: "#F07A1E", isOfficialOverride: true),
        CraftTarget(id: "gridcraft", name: "GridCraft", subtitleZh: "电子表格与数据", subtitleEn: "Spreadsheets & data", bundleName: "GridCraft", accentHex: "#1F9D55", isOfficialOverride: true),
        CraftTarget(id: "craft-anything", name: "Craft Anything", subtitleZh: "拆解并创造你的专属软件", subtitleEn: "Craft your own software", bundleName: "Craft Anything", accentHex: "#4E7BFB", isOfficialOverride: true),
        CraftTarget(id: "stencilcraft", name: "StencilCraft", subtitleZh: "刻字、镂空与激光切割", subtitleEn: "Vinyl, stencil & laser cut studio", bundleName: "StencilCraft", accentHex: "#7E3AF2", isOfficialOverride: true),
        CraftTarget(id: "loopcraft", name: "LoopCraft", subtitleZh: "节拍与循环音乐工作站", subtitleEn: "Pattern-based music workstation", bundleName: "LoopCraft", accentHex: "#8A4DEA", isOfficialOverride: true),
        CraftTarget(id: "boxcraft", name: "BoxCraft", subtitleZh: "虚拟机管理器", subtitleEn: "Virtual machine manager", bundleName: "BoxCraft", accentHex: "#0069F5", isOfficialOverride: true),
        CraftTarget(id: "notecraft", name: "NoteCraft", subtitleZh: "笔记、笔记本与画布（社区）", subtitleEn: "Notes & canvas pages (Community)", bundleName: "NoteCraft", accentHex: "#7A45B8", isOfficialOverride: false),
        CraftTarget(id: "lenscraft", name: "LensCraft", subtitleZh: "原生看图、RAW 与 PDF 浏览器", subtitleEn: "Native image, RAW & PDF viewer", bundleName: "LensCraft", accentHex: "#0EA5E9", isOfficialOverride: true),
        CraftTarget(id: "memocraft", name: "MemoCraft", subtitleZh: "极简原生轻笺笔记", subtitleEn: "Minimalist native notes", bundleName: "MemoCraft", accentHex: "#3B82F6", isOfficialOverride: false),
        CraftTarget(id: "tagcraft", name: "TagCraft", subtitleZh: "AI 数据集打标与视觉标注", subtitleEn: "AI dataset caption & annotation", bundleName: "TagCraft", accentHex: "#F58E3D", isOfficialOverride: false),
    ]

    var launcherOverridesDir: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/Application Support/ai.storyteller.artcraft-launcher/app-icon-overrides")
    }

    var launcherAppRonURL: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/Application Support/ai.storyteller.artcraft-launcher/app.ron")
    }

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
            throw NSError(domain: "UICraft", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
        }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try pngData.write(to: url, options: .atomic)
    }

    @discardableResult
    func setAppBundleIcon(appPath: String, iconImage: NSImage) -> Bool {
        guard FileManager.default.fileExists(atPath: appPath) else { return false }
        let ok = NSWorkspace.shared.setIcon(iconImage, forFile: appPath, options: [])
        if ok { NSWorkspace.shared.noteFileSystemChanged(appPath) }
        return ok
    }

    struct RestoreTargetResult {
        let bundleRestored: Bool
        let overrideCleared: Bool
        let permissionDenied: Bool
        let errorCode: Int32
    }

    struct RestoreSuiteResult {
        let restored: Int
        let clearedOverrides: Int
        let failed: [String]
        let skippedDueToPermission: [String]
        let permissionAborted: Bool
    }

    func hasLauncherOverride(for target: CraftTarget, overridesDir: URL? = nil) -> Bool {
        let dir = overridesDir ?? launcherOverridesDir
        let overrideURL = dir.appendingPathComponent("\(target.id).png")
        return FileManager.default.fileExists(atPath: overrideURL.path)
    }

    @discardableResult
    func clearLauncherOverride(targetId: String, overridesDir: URL? = nil) -> Bool {
        let dir = overridesDir ?? launcherOverridesDir
        let overrideURL = dir.appendingPathComponent("\(targetId).png")
        guard FileManager.default.fileExists(atPath: overrideURL.path) else { return false }
        do {
            try FileManager.default.removeItem(at: overrideURL)
            return true
        } catch {
            return false
        }
    }

    func restoreAppBundleIconWithStatus(appPath: String) -> (ok: Bool, permissionDenied: Bool, errorCode: Int32) {
        guard FileManager.default.fileExists(atPath: appPath) else { return (false, false, ENOENT) }
        errno = 0
        let ok = NSWorkspace.shared.setIcon(nil, forFile: appPath, options: [])
        let err = errno
        if ok {
            NSWorkspace.shared.noteFileSystemChanged(appPath)
            return (true, false, 0)
        }
        let writable = FileManager.default.isWritableFile(atPath: appPath)
        let permDenied = (err == EACCES || err == EPERM || !writable)
        return (false, permDenied, err)
    }

    @discardableResult
    func restoreAppBundleIcon(appPath: String) -> Bool {
        restoreAppBundleIconWithStatus(appPath: appPath).ok
    }

    func restoreCraftTarget(_ target: CraftTarget, overridesDir: URL? = nil) -> RestoreTargetResult {
        let overrideCleared = clearLauncherOverride(targetId: target.id, overridesDir: overridesDir)
        guard target.isInstalled else {
            return RestoreTargetResult(bundleRestored: false, overrideCleared: overrideCleared, permissionDenied: false, errorCode: 0)
        }
        let status = restoreAppBundleIconWithStatus(appPath: target.appPath)
        return RestoreTargetResult(
            bundleRestored: status.ok,
            overrideCleared: overrideCleared,
            permissionDenied: status.permissionDenied,
            errorCode: status.errorCode
        )
    }

    func applyPackToCraftSuite(pack: IconPack) -> (appliedApps: Int, launcherOverrides: Int, failedApps: [String]) {
        if pack.id == "official-original" {
            let res = restoreCraftSuite()
            return (res.restored, res.clearedOverrides, res.failed + res.skippedDueToPermission)
        }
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
                        // Circuit-breaker: if macOS blocks the first bundle icon write (App Management permission),
                        // stop spamming setIcon on remaining apps so the user doesn't get 10+ repeated notifications!
                        if applied == 0 && failed.count == 1 {
                            break
                        }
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
            return (false, nil, "Cannot read selected image")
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
                errMsg = errMsg ?? "macOS denied icon write for \(target.name)"
            }
        }
        return (anyOK, anyOK ? cardImg : nil, errMsg)
    }

    func restoreCraftSuite(targets: [CraftTarget]? = nil, overridesDir: URL? = nil) -> RestoreSuiteResult {
        let targetList = targets ?? craftTargets
        var restored = 0
        var clearedOverrides = 0
        var failed: [String] = []
        var skippedDueToPermission: [String] = []
        var permissionAborted = false

        for (idx, target) in targetList.enumerated() {
            let res = restoreCraftTarget(target, overridesDir: overridesDir)
            if res.overrideCleared {
                clearedOverrides += 1
            }
            if target.isInstalled {
                if res.bundleRestored {
                    restored += 1
                } else {
                    failed.append(target.name)
                    // Circuit-breaker: stop immediately on EACCES/EPERM (or first bundle denial)
                    // so macOS does not spam App Management permission prompts for remaining apps.
                    if res.permissionDenied || (restored == 0 && failed.count == 1) {
                        permissionAborted = true
                        skippedDueToPermission = targetList.dropFirst(idx + 1).filter(\.isInstalled).map(\.name)
                        break
                    }
                }
            }
        }
        return RestoreSuiteResult(
            restored: restored,
            clearedOverrides: clearedOverrides,
            failed: failed,
            skippedDueToPermission: skippedDueToPermission,
            permissionAborted: permissionAborted
        )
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
        } catch {}
    }

    struct LauncherAppearanceConfig {
        var shapePct: Int = 0
        var spacingPct: Int = 104
        var gapPct: Int = 110
        var colourHover: Bool = true
        var minimal: Bool = false
        var compact: Bool = false
        var theme: String = "System"      // System | Dark | Light
        var cardLook: String = "Modern"   // Modern | Classic
        var iconSize: String = "Medium"   // Small | Medium | Large
        var viewMode: String = "Grid"     // Grid | List
        var suiteThemeId: String = "uicraft.soft-kawaii"
        var seedNeutralLight: String = "#F5F3F7"
        var seedNeutralDark: String = "#1B1924"
        var seedAccentLight: String = "#DB2777"
        var seedAccentDark: String = "#F472B6"
        var controlRadius: Double = 7.0
        var panelRadius: Double = 10.0
        var windowRadius: Double = 12.0
        // Explicit high-contrast surface pins so skin changes are unmistakable!
        var darkBg: String = "#191224"
        var darkPanel: String = "#241A33"
        var darkChrome: String = "#130D1C"
        var darkSunken: String = "#150F20"
        var darkBorder: String = "#3D2C56"
        var darkHover: String = "#2F2242"
        var lightBg: String = "#FDF4F8"
        var lightPanel: String = "#FFFFFF"
        var lightChrome: String = "#F8E8F0"
        var lightSunken: String = "#F5E2EC"
        var lightBorder: String = "#EBCAD9"
        var lightHover: String = "#F6E4EE"
    }

    struct LauncherThemePreset: Identifiable {
        let id: String
        let nameZh: String
        let nameEn: String
        let descZh: String
        let descEn: String
        let accentHex: String
        let isLightPreview: Bool
        let config: LauncherAppearanceConfig
    }

    let launcherThemePresets: [LauncherThemePreset] = [
        LauncherThemePreset(
            id: "soft-kawaii",
            nameZh: "樱花莓果暗房",
            nameEn: "Sakura Berry Studio",
            descZh: "深莓紫绒面卡片 + 樱粉高亮 + 柔和圆角，与萌系图标绝配",
            descEn: "Velvet berry-purple surfaces, sakura rose accent & soft rounded corners",
            accentHex: "#F472B6",
            isLightPreview: false,
            config: LauncherAppearanceConfig(
                shapePct: 0, spacingPct: 104, gapPct: 112, colourHover: true, minimal: false, compact: false,
                theme: "System", cardLook: "Modern", iconSize: "Medium",
                suiteThemeId: "uicraft.soft-kawaii",
                seedNeutralLight: "#FDF4F8", seedNeutralDark: "#191224",
                seedAccentLight: "#DB2777", seedAccentDark: "#F472B6",
                controlRadius: 8.0, panelRadius: 12.0, windowRadius: 14.0,
                darkBg: "#191224", darkPanel: "#251B35", darkChrome: "#130D1C", darkSunken: "#150F20", darkBorder: "#402E5C", darkHover: "#322447",
                lightBg: "#FDF4F8", lightPanel: "#FFFFFF", lightChrome: "#F8E8F0", lightSunken: "#F5E2EC", lightBorder: "#EBCAD9", lightHover: "#F6E4EE"
            )
        ),
        LauncherThemePreset(
            id: "swiss-minimal",
            nameZh: "极简瑞士画报",
            nameEn: "Swiss Minimalist",
            descZh: "纯净瑞士灰 + 钴蓝高亮 + 极简无冗余文字卡片",
            descEn: "Crisp Swiss contrast, cobalt accent & minimal clutter-free cards",
            accentHex: "#60A5FA",
            isLightPreview: false,
            config: LauncherAppearanceConfig(
                shapePct: 0, spacingPct: 104, gapPct: 110, colourHover: true, minimal: true, compact: false,
                theme: "System", cardLook: "Modern", iconSize: "Medium",
                suiteThemeId: "uicraft.swiss-minimal",
                seedNeutralLight: "#F3F5F8", seedNeutralDark: "#111318",
                seedAccentLight: "#2563EB", seedAccentDark: "#60A5FA",
                controlRadius: 6.0, panelRadius: 9.0, windowRadius: 12.0,
                darkBg: "#111318", darkPanel: "#1A1E26", darkChrome: "#0C0E12", darkSunken: "#141820", darkBorder: "#2B3240", darkHover: "#242A36",
                lightBg: "#F3F5F8", lightPanel: "#FFFFFF", lightChrome: "#E9EDF2", lightSunken: "#ECEFF4", lightBorder: "#D4DBE4", lightHover: "#E6EBF2"
            )
        ),
        LauncherThemePreset(
            id: "arctic-darkroom",
            nameZh: "深海冰川蓝",
            nameEn: "Arctic Deep Sea",
            descZh: "深邃北冰洋蓝底色 + 冰蓝卡片 + 天青高亮，高级沉浸感",
            descEn: "Deep ocean-blue darkroom surfaces with glacier-cyan accents",
            accentHex: "#38BDF8",
            isLightPreview: false,
            config: LauncherAppearanceConfig(
                shapePct: 0, spacingPct: 104, gapPct: 108, colourHover: true, minimal: false, compact: false,
                theme: "Dark", cardLook: "Modern", iconSize: "Medium",
                suiteThemeId: "uicraft.arctic-darkroom",
                seedNeutralLight: "#F0F7FC", seedNeutralDark: "#0B1526",
                seedAccentLight: "#0284C7", seedAccentDark: "#38BDF8",
                controlRadius: 7.0, panelRadius: 11.0, windowRadius: 13.0,
                darkBg: "#0B1526", darkPanel: "#12223A", darkChrome: "#08101E", darkSunken: "#0E1A2E", darkBorder: "#213B60", darkHover: "#1A3050",
                lightBg: "#F0F7FC", lightPanel: "#FFFFFF", lightChrome: "#E1EFF8", lightSunken: "#E6F1F9", lightBorder: "#C5DDF0", lightHover: "#DCECF7"
            )
        ),
        LauncherThemePreset(
            id: "porcelain-daylight",
            nameZh: "晴昼暖宣纸",
            nameEn: "Porcelain Daylight",
            descZh: "强制明亮暖白宣纸底色 + 象牙白卡片 + 琉璃蓝高亮",
            descEn: "Bright warm porcelain daylight surfaces with crisp ivory cards",
            accentHex: "#0284C7",
            isLightPreview: true,
            config: LauncherAppearanceConfig(
                shapePct: 0, spacingPct: 104, gapPct: 112, colourHover: true, minimal: false, compact: false,
                theme: "Light", cardLook: "Modern", iconSize: "Medium",
                suiteThemeId: "uicraft.porcelain-daylight",
                seedNeutralLight: "#F5F2EB", seedNeutralDark: "#1C1D22",
                seedAccentLight: "#0284C7", seedAccentDark: "#38BDF8",
                controlRadius: 8.0, panelRadius: 11.0, windowRadius: 13.0,
                darkBg: "#1C1B18", darkPanel: "#262420", darkChrome: "#151412", darkSunken: "#1F1D1A", darkBorder: "#3D3A33", darkHover: "#302D28",
                lightBg: "#F5F2EB", lightPanel: "#FFFFFF", lightChrome: "#ECE7DD", lightSunken: "#EFECE4", lightBorder: "#DDD6C8", lightHover: "#EAE4D8"
            )
        ),
        LauncherThemePreset(
            id: "matcha-cream",
            nameZh: "抹茶森系护眼",
            nameEn: "Matcha Forest",
            descZh: "深森林墨绿暗房 / 抹茶奶霜浅色 + 翡翠绿高亮，护眼治愈",
            descEn: "Calm deep forest-green dark / matcha-cream light surfaces",
            accentHex: "#34D399",
            isLightPreview: false,
            config: LauncherAppearanceConfig(
                shapePct: 0, spacingPct: 104, gapPct: 108, colourHover: true, minimal: false, compact: false,
                theme: "System", cardLook: "Modern", iconSize: "Medium",
                suiteThemeId: "uicraft.matcha-cream",
                seedNeutralLight: "#F2F7F4", seedNeutralDark: "#0F1C17",
                seedAccentLight: "#059669", seedAccentDark: "#34D399",
                controlRadius: 8.0, panelRadius: 11.0, windowRadius: 13.0,
                darkBg: "#0F1C17", darkPanel: "#172B23", darkChrome: "#0A1410", darkSunken: "#12211B", darkBorder: "#27473A", darkHover: "#1E382E",
                lightBg: "#F2F7F4", lightPanel: "#FFFFFF", lightChrome: "#E4EFE9", lightSunken: "#E8F2EC", lightBorder: "#C8DED2", lightHover: "#DCECE3"
            )
        ),
        LauncherThemePreset(
            id: "official-classic",
            nameZh: "原生经典硬朗",
            nameEn: "Official Classic",
            descZh: "一键还原 ArtCraft 官方默认全局主题与经典直角卡片",
            descEn: "Restore official ArtCraft suite theme & classic square cards",
            accentHex: "#94A3B8",
            isLightPreview: false,
            config: LauncherAppearanceConfig(
                shapePct: 0, spacingPct: 100, gapPct: 100, colourHover: false, minimal: false, compact: false,
                theme: "System", cardLook: "Classic", iconSize: "Medium",
                suiteThemeId: "craft.artcraft",
                seedNeutralLight: "#F0F0F0", seedNeutralDark: "#535353",
                seedAccentLight: "#378EF0", seedAccentDark: "#78ADF6",
                controlRadius: 0.0, panelRadius: 0.0, windowRadius: 0.0
            )
        ),
    ]

    func readLauncherAppearance() -> LauncherAppearanceConfig {
        guard let text = try? String(contentsOf: launcherAppRonURL, encoding: .utf8) else {
            return LauncherAppearanceConfig()
        }
        return LauncherAppearanceConfig(
            shapePct: extractInt(pattern: "card_shape_pct:\\s*(\\d+)", in: text) ?? 36,
            spacingPct: extractInt(pattern: "spacing_pct:\\s*(\\d+)", in: text) ?? 112,
            gapPct: extractInt(pattern: "card_gap_pct:\\s*(\\d+)", in: text) ?? 100,
            colourHover: matchesRegex("card_colour_hover:\\s*true", in: text),
            minimal: matchesRegex("card_minimal:\\s*true", in: text),
            compact: matchesRegex("compact_density:\\s*true", in: text),
            theme: extractString(pattern: ",theme:\\s*(System|Dark|Light)", in: text) ?? "System",
            cardLook: extractString(pattern: "card_look:\\s*(Modern|Classic)", in: text) ?? "Modern",
            iconSize: extractString(pattern: "icon_size:\\s*(Small|Medium|Large)", in: text) ?? "Medium",
            viewMode: extractString(pattern: ",view:\\s*(Grid|List)", in: text) ?? "Grid"
        )
    }

    func writeLauncherAppearance(shapePct: Int, spacingPct: Int, colourHover: Bool) -> Result<Void, Error> {
        var cfg = readLauncherAppearance()
        cfg.shapePct = shapePct
        cfg.spacingPct = spacingPct
        cfg.colourHover = colourHover
        return writeLauncherAppearance(cfg)
    }

    var suiteThemesDir: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/Application Support/ArtCraft/themes")
    }

    private func backupCorruptSelectionJSON(_ data: Data, in themesDir: URL) -> URL {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "yyyyMMdd-HHmmss"
        let ts = fmt.string(from: Date())
        var backupURL = themesDir.appendingPathComponent("selection.json.corrupt-\(ts).bak")
        if FileManager.default.fileExists(atPath: backupURL.path) {
            let suffix = UUID().uuidString.prefix(6)
            backupURL = themesDir.appendingPathComponent("selection.json.corrupt-\(ts)-\(suffix).bak")
        }
        try? data.write(to: backupURL, options: .atomic)
        return backupURL
    }

    /// Writes a standard `craft-design-theme` v1 JSON to ArtCraft's shared Suite Theme library
    /// and atomically updates `selection.json`, restyling ALL installed Craft apps (Launcher, PhotoCraft, CADCraft, etc.) live!
    func applySuiteThemePreset(_ preset: LauncherThemePreset, themesDir overrideThemesDir: URL? = nil, syncLauncherAppearance: Bool = true) -> Result<Void, Error> {
        do {
            let cfg = preset.config
            let themesDir = overrideThemesDir ?? suiteThemesDir
            let libDir = themesDir.appendingPathComponent("library")
            try FileManager.default.createDirectory(at: libDir, withIntermediateDirectories: true)

            // Read & validate existing selection.json BEFORE mutating anything.
            // Never overwrite an existing selection.json with an empty dictionary if read/parse fails.
            let selURL = themesDir.appendingPathComponent("selection.json")
            var sel: [String: Any] = [:]
            if FileManager.default.fileExists(atPath: selURL.path) {
                let existingData: Data
                do {
                    existingData = try Data(contentsOf: selURL)
                } catch {
                    return .failure(NSError(domain: "UICraft", code: 10, userInfo: [
                        NSLocalizedDescriptionKey: "Failed to read existing selection.json (\(error.localizedDescription)); aborted write to preserve ArtCraft settings."
                    ]))
                }
                do {
                    let parsed = try JSONSerialization.jsonObject(with: existingData)
                    guard let obj = parsed as? [String: Any] else {
                        throw NSError(domain: "UICraft", code: 11, userInfo: [
                            NSLocalizedDescriptionKey: "selection.json root is not a JSON object"
                        ])
                    }
                    sel = obj
                } catch {
                    let backupURL = backupCorruptSelectionJSON(existingData, in: themesDir)
                    return .failure(NSError(domain: "UICraft", code: 12, userInfo: [
                        NSLocalizedDescriptionKey: "Existing selection.json is corrupted (\(error.localizedDescription)). Backed up to \(backupURL.lastPathComponent) and aborted write."
                    ]))
                }
            }

            var bumpLibraryRev = false
            if !cfg.suiteThemeId.hasPrefix("craft.") {
                let themeObj: [String: Any] = [
                    "schema": "craft-design-theme",
                    "schema_version": 1,
                    "id": cfg.suiteThemeId,
                    "name": "\(preset.nameEn) (UICraft)",
                    "version": 1,
                    "variants": "both",
                    "contrast_intent": "standard",
                    "seeds": [
                        "neutral": cfg.seedNeutralDark,
                        "accent": cfg.seedAccentDark,
                        "status": [
                            "good": "#52C478",
                            "warn": "#E8B046",
                            "bad": "#F06060",
                            "info": cfg.seedAccentDark,
                        ],
                    ],
                    "shape": [
                        "edge": "flat",
                        "radius": [
                            "button": cfg.controlRadius,
                            "control": cfg.controlRadius,
                            "panel": cfg.panelRadius,
                            "pill": cfg.controlRadius,
                            "surface": cfg.panelRadius,
                            "window": cfg.windowRadius,
                        ],
                        "wells": "round",
                    ],
                    "light": [
                        "surface.background": cfg.lightBg,
                        "surface.sunken": cfg.lightSunken,
                        "surface.panel": cfg.lightPanel,
                        "surface.chrome": cfg.lightChrome,
                        "surface.control": cfg.lightSunken,
                        "surface.raised": cfg.lightPanel,
                        "line.border": cfg.lightBorder,
                        "line.control_edge": cfg.lightBorder,
                        "line.divider": cfg.lightBorder,
                        "line.button_edge": cfg.lightBorder,
                        "line.focus": cfg.seedAccentLight,
                        "accent.indicator": cfg.seedAccentLight,
                        "accent.text": cfg.seedAccentLight,
                        "accent.fill": cfg.seedAccentLight,
                        "accent.soft": cfg.lightHover,
                        "accent.border": cfg.seedAccentLight,
                        "state.hover": cfg.lightHover,
                        "state.selected": cfg.lightPanel,
                        "text.normal": "#1A1D24",
                        "text.muted": "#5B5F69",
                        "text.faint": "#6D717E",
                        "seeds": [
                            "neutral": cfg.seedNeutralLight,
                            "accent": cfg.seedAccentLight,
                            "status": [
                                "good": "#0A7563",
                                "warn": "#9A6100",
                                "bad": "#B42335",
                                "info": cfg.seedAccentLight,
                            ],
                        ],
                    ],
                    "dark": [
                        "surface.background": cfg.darkBg,
                        "surface.sunken": cfg.darkSunken,
                        "surface.panel": cfg.darkPanel,
                        "surface.chrome": cfg.darkChrome,
                        "surface.control": cfg.darkSunken,
                        "surface.raised": cfg.darkPanel,
                        "line.border": cfg.darkBorder,
                        "line.control_edge": cfg.darkBorder,
                        "line.divider": cfg.darkBorder,
                        "line.button_edge": cfg.darkBorder,
                        "line.focus": cfg.seedAccentDark,
                        "accent.indicator": cfg.seedAccentDark,
                        "accent.text": cfg.seedAccentDark,
                        "accent.fill": cfg.seedAccentDark,
                        "accent.soft": cfg.darkHover,
                        "accent.border": cfg.darkBorder,
                        "state.hover": cfg.darkHover,
                        "state.selected": cfg.darkHover,
                        "text.normal": "#F3F1F8",
                        "text.muted": "#B8B2C8",
                        "text.faint": "#847D99",
                        "seeds": [
                            "neutral": cfg.seedNeutralDark,
                            "accent": cfg.seedAccentDark,
                            "status": [
                                "good": "#3FD6B8",
                                "warn": "#FFBE4F",
                                "bad": "#F58F99",
                                "info": cfg.seedAccentDark,
                            ],
                        ],
                    ],
                ]
                let themeData = try JSONSerialization.data(withJSONObject: themeObj, options: [.prettyPrinted, .sortedKeys])
                let themeURL = libDir.appendingPathComponent("\(cfg.suiteThemeId).json")
                try themeData.write(to: themeURL, options: .atomic)
                bumpLibraryRev = true
            }

            let prevRev = (sel["revision"] as? Int) ?? 0
            let prevLibRev = (sel["library_revision"] as? Int) ?? 0
            var suite = (sel["suite"] as? [String: Any]) ?? [:]
            suite["theme"] = [
                "light": cfg.suiteThemeId,
                "dark": cfg.suiteThemeId,
            ]
            suite["mode"] = cfg.theme.lowercased()
            suite["size"] = cfg.compact ? "compact" : "comfortable"

            sel["schema_version"] = 2
            sel["revision"] = prevRev + 1
            sel["library_revision"] = bumpLibraryRev ? (prevLibRev + 1) : prevLibRev
            sel["suite"] = suite
            sel["written_by"] = "uicraft \(UICRAFT_VERSION)"

            let selData = try JSONSerialization.data(withJSONObject: sel, options: [.prettyPrinted, .sortedKeys])
            try selData.write(to: selURL, options: .atomic)

            // Also ensure ArtCraft Launcher follows Suite theme & applies layout tweaks
            if syncLauncherAppearance && FileManager.default.fileExists(atPath: launcherAppRonURL.path) {
                if case .failure(let err) = writeLauncherAppearance(cfg) {
                    return .failure(err)
                }
            }
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    /// Gracefully asks ArtCraft Launcher to quit before modifying app.ron so it cannot overwrite our edits on exit.
    /// Never force-kills (SIGKILL / forceTerminate) on timeout; aborts configuration writes instead.
    private func quitLauncherIfRunning(timeout: TimeInterval = 2.5) -> Result<Bool, Error> {
        let running = NSWorkspace.shared.runningApplications.filter {
            $0.bundleIdentifier == "ai.storyteller.artcraft-launcher" || $0.localizedName == "ArtCraft Launcher"
        }
        guard !running.isEmpty else { return .success(false) }
        for app in running {
            app.terminate()
        }
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if running.allSatisfy(\.isTerminated) { break }
            Thread.sleep(forTimeInterval: 0.1)
        }
        if !running.allSatisfy(\.isTerminated) {
            return .failure(NSError(
                domain: "UICraft",
                code: 20,
                userInfo: [NSLocalizedDescriptionKey: "ArtCraft Launcher 优雅退出超时，为避免丢失未保存数据已中止写入配置，请先手动关闭 ArtCraft Launcher 后重试。"]
            ))
        }
        Thread.sleep(forTimeInterval: 0.15)
        return .success(true)
    }

    func writeLauncherAppearance(
        _ cfg: LauncherAppearanceConfig,
        appRonURL overrideAppRonURL: URL? = nil,
        quitLauncher: (() -> Result<Bool, Error>)? = nil
    ) -> Result<Void, Error> {
        do {
            let wasRunning = try (quitLauncher ?? { self.quitLauncherIfRunning() })().get()
            let targetRonURL = overrideAppRonURL ?? launcherAppRonURL
            var text = try String(contentsOf: targetRonURL, encoding: .utf8)
            let backup = targetRonURL.deletingLastPathComponent().appendingPathComponent("app.ron.bak")
            if !FileManager.default.fileExists(atPath: backup.path) {
                try text.write(to: backup, atomically: true, encoding: .utf8)
            }
            var hitCount = 0
            // Update BOTH top-level fields and nested theme_layouts entries so changes always take effect!
            (text, hitCount) = replaceAllRegex("card_shape_pct:\\s*\\d+", with: "card_shape_pct:\(cfg.shapePct)", in: text, hits: hitCount)
            (text, hitCount) = replaceAllRegex("spacing_pct:\\s*\\d+", with: "spacing_pct:\(cfg.spacingPct)", in: text, hits: hitCount)
            (text, hitCount) = replaceAllRegex("card_gap_pct:\\s*\\d+", with: "card_gap_pct:\(cfg.gapPct)", in: text, hits: hitCount)
            (text, hitCount) = replaceAllRegex("card_colour_hover:\\s*(true|false)", with: "card_colour_hover:\(cfg.colourHover ? "true" : "false")", in: text, hits: hitCount)
            (text, _) = replaceAllRegex("card_minimal:\\s*(true|false)", with: "card_minimal:\(cfg.minimal ? "true" : "false")", in: text, hits: hitCount)
            (text, _) = replaceAllRegex("card_look:\\s*(Modern|Classic)", with: "card_look:\(cfg.cardLook)", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("compact_density:\\s*(true|false)", with: "compact_density:\(cfg.compact ? "true" : "false")", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("icon_size:\\s*(Small|Medium|Large)", with: "icon_size:\(cfg.iconSize)", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex(",view:\\s*(Grid|List)", with: ",view:\(cfg.viewMode)", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex(",theme:\\s*(System|Dark|Light)", with: ",theme:\(cfg.theme)", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("theme_source:\\s*(Suite|ArtCraft|Legacy|Mine)", with: "theme_source:Suite", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("card_minimal_by_theme:\\s*(true|false)", with: "card_minimal_by_theme:false", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("card_look_by_theme:\\s*(true|false)", with: "card_look_by_theme:false", in: text, hits: hitCount)
            (text, _) = replaceFirstRegex("spacing_by_theme:\\s*(true|false)", with: "spacing_by_theme:false", in: text, hits: hitCount)

            guard hitCount > 0 else {
                return .failure(NSError(domain: "UICraft", code: 2, userInfo: [NSLocalizedDescriptionKey: "No matching appearance fields found in app.ron"]))
            }
            try text.write(to: targetRonURL, atomically: true, encoding: .utf8)
            if wasRunning && overrideAppRonURL == nil {
                let launcherURL = URL(fileURLWithPath: "/Applications/ArtCraft Launcher.app")
                if FileManager.default.fileExists(atPath: launcherURL.path) {
                    let conf = NSWorkspace.OpenConfiguration()
                    conf.activates = false
                    NSWorkspace.shared.openApplication(at: launcherURL, configuration: conf)
                }
            }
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

    private func extractString(pattern: String, in text: String) -> String? {
        guard let re = try? NSRegularExpression(pattern: pattern),
              let match = re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range(at: 1), in: text) else { return nil }
        return String(text[range])
    }

    private func matchesRegex(_ pattern: String, in text: String) -> Bool {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return false }
        return re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    private func replaceAllRegex(_ pattern: String, with replacement: String, in text: String, hits: Int) -> (String, Int) {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return (text, hits) }
        let full = NSRange(text.startIndex..., in: text)
        let matches = re.numberOfMatches(in: text, range: full)
        guard matches > 0 else { return (text, hits) }
        let updated = re.stringByReplacingMatches(in: text, range: full, withTemplate: replacement)
        return (updated, hits + matches)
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
        case hub = "tab_hub"
        case artcraft = "tab_artcraft"
        case allApps = "tab_all_apps"
        case launcherUI = "tab_launcher"
        var id: String { rawValue }
        var icon: String {
            switch self {
            case .hub: return "square.grid.3x3.fill"
            case .artcraft: return "sparkles"
            case .allApps: return "square.grid.2x2"
            case .launcherUI: return "slider.horizontal.3"
            }
        }
    }

    enum HubLayoutMode: String, CaseIterable, Identifiable {
        case launchpad = "launchpad"
        case sidebar = "sidebar"
        case gallery = "gallery"
        case compact = "compact"
        var id: String { rawValue }
        var icon: String {
            switch self {
            case .launchpad: return "square.grid.3x3.fill"
            case .sidebar: return "sidebar.left"
            case .gallery: return "rectangle.grid.2x2.fill"
            case .compact: return "list.bullet"
            }
        }
        func label(isZh: Bool) -> String {
            switch self {
            case .launchpad: return isZh ? "启动台" : "Launchpad"
            case .sidebar: return isZh ? "分类工作台" : "Sidebar"
            case .gallery: return isZh ? "画廊卡片" : "Gallery"
            case .compact: return isZh ? "紧凑清单" : "Compact"
            }
        }
    }

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "uicraft.language")
            statusBanner = l10n.t("banner_welcome")
        }
    }
    @Published var tab: SidebarTab = .hub
    @Published var hubLayout: HubLayoutMode = {
        let saved = UserDefaults.standard.string(forKey: "uicraft.hubLayout") ?? "launchpad"
        return HubLayoutMode(rawValue: saved) ?? .launchpad
    }() {
        didSet { UserDefaults.standard.set(hubLayout.rawValue, forKey: "uicraft.hubLayout") }
    }
    @Published var hubSearch: String = ""
    @Published var hubOnlyInstalled: Bool = true
    @Published var hubCategory: String = "all"
    @Published var packs: [IconPack] = []
    @Published var selectedPackId: String = "flat-kawaii"
    @Published var statusBanner: String = ""
    @Published var isBusy: Bool = false

    @Published var customCraftPreviews: [String: NSImage] = [:]
    @Published var discoveredApps: [DiscoveredApp] = []
    @Published var appIconCache: [String: NSImage] = [:]
    @Published var searchText: String = ""
    @Published var selectedBackdrop: BackdropPreset = .none

    @Published var cardShapePct: Double = 0
    @Published var spacingPct: Double = 104
    @Published var cardGapPct: Double = 112
    @Published var cardColourHover: Bool = true
    @Published var cardMinimal: Bool = false
    @Published var compactDensity: Bool = false
    @Published var launcherTheme: String = "System"
    @Published var launcherCardLook: String = "Modern"
    @Published var launcherIconSize: String = "Medium"
    @Published var launcherViewMode: String = "Grid"
    @Published var selectedLauncherPresetId: String = {
        UserDefaults.standard.string(forKey: "uicraft.skinPreset") ?? "soft-kawaii"
    }() {
        didSet { UserDefaults.standard.set(selectedLauncherPresetId, forKey: "uicraft.skinPreset") }
    }

    var activeSkin: UICraftEngine.LauncherThemePreset {
        engine.launcherThemePresets.first(where: { $0.id == selectedLauncherPresetId }) ?? engine.launcherThemePresets[0]
    }

    func launchTarget(_ target: CraftTarget) {
        guard target.isInstalled else { return }
        let url = URL(fileURLWithPath: target.appPath)
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
        statusBanner = "🚀 \(target.name)"
    }

    func openOfficialLauncher() {
        let url = URL(fileURLWithPath: "/Applications/ArtCraft Launcher.app")
        if FileManager.default.fileExists(atPath: url.path) {
            NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
        }
    }

    private let engine = UICraftEngine.shared

    var l10n: L10n { L10n(lang: language) }

    init() {
        let saved = UserDefaults.standard.string(forKey: "uicraft.language") ?? "auto"
        let initLang = AppLanguage(rawValue: saved) ?? .auto
        self.language = initLang
        self.statusBanner = L10n(lang: initLang).t("banner_welcome")
        reload()
    }

    func reload() {
        packs = engine.loadPacks()
        if packs.isEmpty {
            statusBanner = l10n.t("banner_no_packs")
        } else if let def = packs.first(where: { $0.default }) {
            selectedPackId = def.id
        } else if let first = packs.first {
            selectedPackId = first.id
        }

        let ron = engine.readLauncherAppearance()
        cardShapePct = Double(ron.shapePct)
        spacingPct = Double(ron.spacingPct)
        cardGapPct = Double(ron.gapPct)
        cardColourHover = ron.colourHover
        cardMinimal = ron.minimal
        compactDensity = ron.compact
        launcherTheme = ron.theme
        launcherCardLook = ron.cardLook
        launcherIconSize = ron.iconSize
        launcherViewMode = ron.viewMode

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
        let loc = l10n
        let displayPackName = loc.packName(pack)
        isBusy = true
        statusBanner = String(format: loc.t("banner_applying"), displayPackName)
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
                        NSApp.applicationIconImage = engine.renderMacOSSquircleIcon(from: img, backdrop: .none, paddedForMacOS: true)
                    }
                }
                self.isBusy = false
                let failNote = res.failedApps.isEmpty ? "" : String(format: loc.t("banner_applied_failed_suffix"), res.failedApps.joined(separator: ", "))
                self.statusBanner = String(format: loc.t("banner_applied"), displayPackName, res.appliedApps, res.launcherOverrides, failNote)
            }
        }
    }

    func restoreAllCraft() {
        guard !isBusy else { return }
        let loc = l10n
        isBusy = true
        statusBanner = loc.t("banner_restoring")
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
                let allFailed = res.failed + res.skippedDueToPermission
                if allFailed.isEmpty && !res.permissionAborted {
                    self.statusBanner = String(format: loc.t("banner_restored"), res.restored, res.clearedOverrides)
                } else {
                    let permSuffix = res.permissionAborted ? loc.t("banner_restored_perm_suffix") : ""
                    self.statusBanner = String(format: loc.t("banner_restored_partial"), res.restored, allFailed.count, allFailed.joined(separator: ", "), permSuffix)
                }
            }
        }
    }

    func pickCustomIcon(for target: CraftTarget) {
        let loc = l10n
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .icns, .bmp, .webP]
        panel.allowsMultipleSelection = false
        panel.message = String(format: loc.t("panel_pick_craft"), target.name)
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
                                NSApp.applicationIconImage = engine.renderMacOSSquircleIcon(from: preview, backdrop: .none, paddedForMacOS: true)
                            }
                        }
                        if let updated = updatedAppIcon {
                            self.appIconCache[target.appPath] = updated
                        }
                        self.statusBanner = String(format: loc.t("banner_custom_ok"), target.name)
                    } else {
                        self.statusBanner = res.error ?? String(format: loc.t("banner_custom_fail"), target.name)
                    }
                }
            }
        }
    }

    func restoreSingleCraft(_ target: CraftTarget) {
        let res = engine.restoreCraftTarget(target)
        customCraftPreviews.removeValue(forKey: target.id)
        if target.isInstalled {
            appIconCache[target.appPath] = NSWorkspace.shared.icon(forFile: target.appPath)
            if res.bundleRestored {
                statusBanner = String(format: l10n.t("banner_restore_one_ok"), target.name)
            } else if res.overrideCleared {
                statusBanner = String(format: l10n.t("banner_restore_one_override_only"), target.name)
            } else {
                statusBanner = String(format: l10n.t("banner_restore_one_fail"), target.name)
            }
        } else if res.overrideCleared {
            statusBanner = String(format: l10n.t("banner_restore_one_cache_cleared"), target.name)
        } else {
            statusBanner = String(format: l10n.t("banner_restore_one_fail"), target.name)
        }
    }

    func pickCustomIconForAnyApp(_ app: DiscoveredApp) {
        let loc = l10n
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .icns, .bmp, .webP]
        panel.allowsMultipleSelection = false
        panel.message = String(format: loc.t("panel_pick_any"), app.name)
        if panel.runModal() == .OK, let url = panel.url {
            let backdrop = selectedBackdrop
            isBusy = true
            Task.detached(priority: .userInitiated) { [engine] in
                guard let src = NSImage(contentsOf: url) else {
                    await MainActor.run {
                        self.isBusy = false
                        self.statusBanner = loc.t("banner_img_read_fail")
                    }
                    return
                }
                let rendered = engine.renderMacOSSquircleIcon(from: src, backdrop: backdrop, paddedForMacOS: true)
                let ok = engine.setAppBundleIcon(appPath: app.path, iconImage: rendered)
                await MainActor.run {
                    self.isBusy = false
                    if ok {
                        self.appIconCache[app.id] = rendered
                        self.statusBanner = String(format: loc.t("banner_any_ok"), app.name)
                    } else {
                        self.statusBanner = String(format: loc.t("banner_any_fail"), app.name)
                    }
                }
            }
        }
    }

    func restoreAnyApp(_ app: DiscoveredApp) {
        if engine.restoreAppBundleIcon(appPath: app.path) {
            appIconCache[app.id] = NSWorkspace.shared.icon(forFile: app.path)
            statusBanner = String(format: l10n.t("banner_restore_one_ok"), app.name)
        } else {
            statusBanner = String(format: l10n.t("banner_restore_one_fail"), app.name)
        }
    }

    func applyLauncherPreset(_ preset: UICraftEngine.LauncherThemePreset) {
        selectedLauncherPresetId = preset.id
        let c = preset.config
        cardShapePct = Double(c.shapePct)
        spacingPct = Double(c.spacingPct)
        cardGapPct = Double(c.gapPct)
        cardColourHover = c.colourHover
        cardMinimal = c.minimal
        compactDensity = c.compact
        launcherTheme = c.theme
        launcherCardLook = c.cardLook
        launcherIconSize = c.iconSize
        launcherViewMode = c.viewMode
        switch engine.applySuiteThemePreset(preset) {
        case .success:
            statusBanner = "✅ 已将「\(preset.nameZh)」应用到 ArtCraft 全家桶全局主题与 Launcher！"
        case .failure(let err):
            statusBanner = String(format: l10n.t("banner_tweak_fail"), err.localizedDescription)
        }
    }

    func applyLauncherTweaks() {
        let cfg = UICraftEngine.LauncherAppearanceConfig(
            shapePct: Int(cardShapePct),
            spacingPct: Int(spacingPct),
            gapPct: Int(cardGapPct),
            colourHover: cardColourHover,
            minimal: cardMinimal,
            compact: compactDensity,
            theme: launcherTheme,
            cardLook: launcherCardLook,
            iconSize: launcherIconSize,
            viewMode: launcherViewMode
        )
        switch engine.writeLauncherAppearance(cfg) {
        case .success:
            statusBanner = String(format: l10n.t("banner_tweak_ok"), Int(cardShapePct), Int(spacingPct))
        case .failure(let err):
            statusBanner = String(format: l10n.t("banner_tweak_fail"), err.localizedDescription)
        }
    }

    func refreshDock() {
        engine.refreshDock(wait: false)
        statusBanner = l10n.t("banner_dock_ok")
    }
}

// MARK: - SwiftUI Views

struct ContentView: View {
    @StateObject private var vm = StudioViewModel()
    private let engine = UICraftEngine.shared

    private var L: L10n { vm.l10n }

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
                        Text("\(L.t("subtitle_app")) v\(UICRAFT_VERSION)")
                            .font(.system(size: 10.5))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 14)
                .padding(.bottom, 10)

                List(StudioViewModel.SidebarTab.allCases, selection: $vm.tab) { item in
                    Label(L.t(item.rawValue), systemImage: item.icon)
                        .font(.system(size: 13, weight: .medium))
                        .padding(.vertical, 4)
                        .tag(item)
                }
                .listStyle(.sidebar)

                Spacer()

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "globe")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        Picker("", selection: $vm.language) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.displayName).tag(lang)
                            }
                        }
                        .labelsHidden()
                        .controlSize(.small)
                    }

                    Button {
                        vm.refreshDock()
                    } label: {
                        Label(L.t("btn_refresh_dock"), systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .help(L.t("help_refresh_dock"))

                    Text(L.t("footer_tagline"))
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(12)
            }
            .navigationSplitViewColumnWidth(min: 210, ideal: 225, max: 250)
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
                    case .hub:
                        craftHubView
                    case .artcraft:
                        artcraftView
                    case .allApps:
                        allAppsView
                    case .launcherUI:
                        launcherUIView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(hex: vm.activeSkin.isLightPreview ? vm.activeSkin.config.lightBg : vm.activeSkin.config.darkBg))
            }
        }
        .preferredColorScheme(vm.activeSkin.isLightPreview ? .light : .dark)
        .frame(minWidth: 980, minHeight: 680)
    }

    // MARK: Tab 0 - Multi-Layout Craft Hub (Launchpad / Sidebar / Gallery / Compact)
    private var hubFilteredTargets: [CraftTarget] {
        let base = engine.craftTargets.filter { $0.id != "artcraft" && $0.id != "uicraft" }
        let installedFilter = vm.hubOnlyInstalled ? base.filter(\.isInstalled) : base
        let catFilter: [CraftTarget] = {
            if vm.hubLayout != .sidebar || vm.hubCategory == "all" { return installedFilter }
            return installedFilter.filter { $0.hubCategory == vm.hubCategory }
        }()
        let q = vm.hubSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return catFilter }
        return catFilter.filter {
            $0.name.lowercased().contains(q) || $0.subtitleZh.lowercased().contains(q) || $0.subtitleEn.lowercased().contains(q)
        }
    }

    private func hubIcon(for target: CraftTarget) -> NSImage? {
        if let custom = vm.customCraftPreviews[target.id] { return custom }
        if let pack = vm.selectedPack, let info = pack.apps[target.id] {
            let url = engine.resolveAssetPath(info.png_256, packId: pack.id, subdir: "png", filename: "\(target.id)_256.png")
            if let im = NSImage(contentsOf: url) { return im }
        }
        if target.isInstalled {
            return NSWorkspace.shared.icon(forFile: target.appPath)
        }
        return nil
    }

    private var craftHubView: some View {
        let skin = vm.activeSkin
        let isLight = skin.isLightPreview
        let isZh = vm.language.resolved == .zhHans || vm.language.resolved == .zhHant
        let panelColor = Color(hex: isLight ? skin.config.lightPanel : skin.config.darkPanel)
        let borderColor = Color(hex: isLight ? skin.config.lightBorder : skin.config.darkBorder)
        let accentColor = Color(hex: skin.accentHex)
        let primaryText: Color = isLight ? Color(hex: "#18181C") : .white
        let mutedText: Color = isLight ? Color(hex: "#52525E") : Color.white.opacity(0.62)

        return VStack(spacing: 0) {
            // Top Hub Control Deck: Layout Switcher + Skin Swatches + Search + Official Launcher
            HStack(spacing: 12) {
                // 4-Layout Segmented Switcher
                HStack(spacing: 3) {
                    ForEach(StudioViewModel.HubLayoutMode.allCases) { mode in
                        let active = vm.hubLayout == mode
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) { vm.hubLayout = mode }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: mode.icon)
                                    .font(.system(size: 11))
                                Text(mode.label(isZh: isZh))
                                    .font(.system(size: 11.5, weight: active ? .semibold : .medium))
                            }
                            .foregroundColor(active ? .white : mutedText)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5.5)
                            .background(active ? accentColor : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(3)
                .background(panelColor)
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(borderColor, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                // Quick Skin Color Dots
                HStack(spacing: 6) {
                    ForEach(engine.launcherThemePresets) { preset in
                        let isCur = vm.selectedLauncherPresetId == preset.id
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) { vm.applyLauncherPreset(preset) }
                        } label: {
                            Circle()
                                .fill(Color(hex: preset.accentHex))
                                .frame(width: 15, height: 15)
                                .overlay(Circle().stroke(isCur ? primaryText : Color.clear, lineWidth: 2))
                                .scaleEffect(isCur ? 1.15 : 1.0)
                        }
                        .buttonStyle(.plain)
                        .help(isZh ? preset.nameZh : preset.nameEn)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(panelColor)
                .clipShape(Capsule())

                Spacer(minLength: 8)

                // Search Box
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass").font(.system(size: 11)).foregroundColor(mutedText)
                    TextField(isZh ? "搜索 Craft 应用…" : "Search Craft apps…", text: $vm.hubSearch)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5.5)
                .frame(width: 168)
                .background(panelColor)
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(borderColor, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Toggle(isZh ? "仅已安装" : "Installed", isOn: $vm.hubOnlyInstalled)
                    .toggleStyle(.switch)
                    .controlSize(.small)

                Button {
                    vm.openOfficialLauncher()
                } label: {
                    Label(isZh ? "官方更新" : "Launcher", systemImage: "arrow.up.right.square")
                        .font(.system(size: 11.5, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color(hex: isLight ? skin.config.lightChrome : skin.config.darkChrome))

            Rectangle().fill(borderColor.opacity(0.7)).frame(height: 1)

            // Main Layout Body
            let items = hubFilteredTargets
            switch vm.hubLayout {
            case .launchpad:
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 118, maximum: 138), spacing: 18)], spacing: 22) {
                        ForEach(items) { target in
                            Button {
                                vm.launchTarget(target)
                            } label: {
                                VStack(spacing: 9) {
                                    ZStack(alignment: .bottomTrailing) {
                                        if let im = hubIcon(for: target) {
                                            Image(nsImage: im)
                                                .resizable()
                                                .frame(width: 72, height: 72)
                                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                                .shadow(color: Color.black.opacity(isLight ? 0.14 : 0.35), radius: 8, x: 0, y: 4)
                                                .opacity(target.isInstalled ? 1.0 : 0.42)
                                        }
                                        if target.isInstalled {
                                            Circle()
                                                .fill(Color.green)
                                                .frame(width: 9, height: 9)
                                                .overlay(Circle().stroke(panelColor, lineWidth: 1.5))
                                                .offset(x: 2, y: 2)
                                        }
                                    }
                                    Text(target.name)
                                        .font(.system(size: 12.5, weight: .semibold))
                                        .foregroundColor(primaryText)
                                        .lineLimit(1)
                                }
                                .padding(.vertical, 10)
                                .padding(.horizontal, 8)
                                .frame(maxWidth: .infinity)
                                .background(panelColor.opacity(0.55))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(24)
                }

            case .sidebar:
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 6) {
                        let cats: [(id: String, zh: String, en: String, icon: String)] = [
                            ("all", "全部应用", "All Apps", "square.grid.2x2"),
                            ("visual", "图像与设计", "Visual & Design", "paintbrush.pointed"),
                            ("office", "办公与笔记", "Office & Notes", "doc.text"),
                            ("studio", "音频与 3D", "Audio & 3D", "waveform"),
                            ("system", "系统与工具", "Utilities", "wrench.and.screwdriver"),
                        ]
                        ForEach(cats, id: \.id) { c in
                            let active = vm.hubCategory == c.id
                            Button {
                                withAnimation(.easeInOut(duration: 0.15)) { vm.hubCategory = c.id }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: c.icon).font(.system(size: 12)).frame(width: 16)
                                    Text(isZh ? c.zh : c.en).font(.system(size: 12.5, weight: active ? .semibold : .medium))
                                    Spacer()
                                }
                                .foregroundColor(active ? .white : mutedText)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(active ? accentColor : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .frame(width: 176)
                    .background(panelColor.opacity(0.6))

                    Rectangle().fill(borderColor.opacity(0.6)).frame(width: 1)

                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 250, maximum: 340), spacing: 14)], spacing: 14) {
                            ForEach(items) { target in
                                hubGalleryCard(target, panelColor: panelColor, borderColor: borderColor, accentColor: accentColor, primaryText: primaryText, mutedText: mutedText, isZh: isZh)
                            }
                        }
                        .padding(20)
                    }
                }

            case .gallery:
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 260, maximum: 340), spacing: 16)], spacing: 16) {
                        ForEach(items) { target in
                            hubGalleryCard(target, panelColor: panelColor, borderColor: borderColor, accentColor: accentColor, primaryText: primaryText, mutedText: mutedText, isZh: isZh)
                        }
                    }
                    .padding(22)
                }

            case .compact:
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(items) { target in
                            HStack(spacing: 12) {
                                if let im = hubIcon(for: target) {
                                    Image(nsImage: im)
                                        .resizable()
                                        .frame(width: 30, height: 30)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                }
                                Text(target.name)
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(primaryText)
                                    .frame(width: 130, alignment: .leading)
                                Text(L.appSubtitle(target))
                                    .font(.system(size: 12))
                                    .foregroundColor(mutedText)
                                    .lineLimit(1)
                                Spacer()
                                if let ver = target.installedVersion {
                                    Text("v\(ver)")
                                        .font(.system(size: 11))
                                        .foregroundColor(mutedText)
                                        .monospacedDigit()
                                }
                                Button(target.isInstalled ? (isZh ? "打开" : "Open") : (isZh ? "未安装" : "Not Installed")) {
                                    vm.launchTarget(target)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(target.isInstalled ? accentColor : Color.gray.opacity(0.4))
                                .controlSize(.small)
                                .disabled(!target.isInstalled)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(panelColor)
                            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(borderColor, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                    }
                    .padding(18)
                }
            }
        }
    }

    private func hubGalleryCard(_ target: CraftTarget, panelColor: Color, borderColor: Color, accentColor: Color, primaryText: Color, mutedText: Color, isZh: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                if let im = hubIcon(for: target) {
                    Image(nsImage: im)
                        .resizable()
                        .frame(width: 54, height: 54)
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(target.name)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(primaryText)
                        if let ver = target.installedVersion {
                            Text("v\(ver)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(accentColor)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(accentColor.opacity(0.15))
                                .clipShape(Capsule())
                                .monospacedDigit()
                        }
                    }
                    Text(L.appSubtitle(target))
                        .font(.system(size: 12))
                        .foregroundColor(mutedText)
                        .lineLimit(1)
                }
                Spacer()
            }

            HStack {
                Button {
                    vm.launchTarget(target)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: target.isInstalled ? "play.fill" : "arrow.down.circle")
                            .font(.system(size: 10.5))
                        Text(target.isInstalled ? (isZh ? "立即打开" : "Launch") : (isZh ? "未安装" : "Not Installed"))
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                }
                .buttonStyle(.borderedProminent)
                .tint(target.isInstalled ? accentColor : Color.gray.opacity(0.35))
                .disabled(!target.isInstalled)
            }
        }
        .padding(14)
        .background(panelColor)
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(borderColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    // MARK: Tab 1 - ArtCraft Suite
    private var artcraftView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L.t("header_artcraft_title"))
                            .font(.system(size: 20, weight: .bold))
                        Text(L.t("header_artcraft_sub"))
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button(L.t("btn_restore_all")) {
                        vm.restoreAllCraft()
                    }
                    .buttonStyle(.bordered)
                    .disabled(vm.isBusy)

                    Button {
                        vm.applySelectedPack()
                    } label: {
                        Label(L.t("btn_apply_pack"), systemImage: "wand.and.stars")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(hex: "#EC4899"))
                    .disabled(vm.isBusy || vm.packs.isEmpty)
                }

                if vm.packs.isEmpty {
                    Text(L.t("empty_packs_warn"))
                        .font(.system(size: 13))
                        .foregroundColor(.orange)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    ScrollViewReader { proxy in
                        HStack(spacing: 10) {
                            Button {
                                if let idx = vm.packs.firstIndex(where: { $0.id == vm.selectedPackId }), idx > 0 {
                                    let prev = vm.packs[idx - 1].id
                                    vm.selectedPackId = prev
                                    vm.customCraftPreviews.removeAll()
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        proxy.scrollTo(prev, anchor: .center)
                                    }
                                }
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white.opacity(vm.packs.first?.id == vm.selectedPackId ? 0.25 : 0.85))
                                    .frame(width: 30, height: 30)
                                    .background(Color.white.opacity(0.07))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .disabled(vm.packs.first?.id == vm.selectedPackId)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(vm.packs) { pack in
                                        let selected = pack.id == vm.selectedPackId
                                        VStack(alignment: .leading, spacing: 9) {
                                            HStack(spacing: 6) {
                                                ForEach(["cadcraft", "photocraft", "soundcraft", "texturecraft"], id: \.self) { aid in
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
                                                Spacer(minLength: 4)
                                                if selected {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .font(.system(size: 15))
                                                        .foregroundColor(Color(hex: "#EC4899"))
                                                }
                                            }
                                            Text(L.packName(pack))
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundColor(.white)
                                                .lineLimit(1)
                                            Text(L.packDesc(pack))
                                                .font(.system(size: 11))
                                                .foregroundColor(.white.opacity(0.62))
                                                .lineLimit(2)
                                                .frame(width: 204, alignment: .leading)
                                        }
                                        .padding(13)
                                        .background(selected ? Color(hex: "#23293A") : Color(hex: "#181C26"))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                                .stroke(selected ? Color(hex: "#EC4899") : Color.white.opacity(0.08), lineWidth: selected ? 1.8 : 1)
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                                        .shadow(color: selected ? Color(hex: "#EC4899").opacity(0.18) : .clear, radius: 10, x: 0, y: 4)
                                        .id(pack.id)
                                        .onTapGesture {
                                            vm.selectedPackId = pack.id
                                            vm.customCraftPreviews.removeAll()
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                proxy.scrollTo(pack.id, anchor: .center)
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 6)
                            }

                            Button {
                                if let idx = vm.packs.firstIndex(where: { $0.id == vm.selectedPackId }), idx + 1 < vm.packs.count {
                                    let next = vm.packs[idx + 1].id
                                    vm.selectedPackId = next
                                    vm.customCraftPreviews.removeAll()
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        proxy.scrollTo(next, anchor: .center)
                                    }
                                }
                            } label: {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white.opacity(vm.packs.last?.id == vm.selectedPackId ? 0.25 : 0.85))
                                    .frame(width: 30, height: 30)
                                    .background(Color.white.opacity(0.07))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .disabled(vm.packs.last?.id == vm.selectedPackId)
                        }
                    }
                }

                Text(L.t("section_preview_mix"))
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
                            Text(L.t("badge_installed"))
                                .font(.system(size: 10, weight: .medium))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green.opacity(0.18))
                                .foregroundColor(.green)
                                .clipShape(Capsule())
                        }
                    }
                    Text(L.appSubtitle(target))
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }

            HStack(spacing: 8) {
                Button(L.t("btn_custom_pick")) {
                    vm.pickCustomIcon(for: target)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(vm.isBusy)

                if target.isInstalled || engine.hasLauncherOverride(for: target) {
                    Button(L.t("btn_restore")) {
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
                    Text(L.t("header_all_title"))
                        .font(.system(size: 20, weight: .bold))
                    Text(String(format: L.t("header_all_sub"), vm.discoveredApps.count))
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Picker(L.t("label_backdrop"), selection: $vm.selectedBackdrop) {
                    ForEach(BackdropPreset.allCases) { preset in
                        Text(L.t(preset.rawValue)).tag(preset)
                    }
                }
                .frame(width: 215)

                TextField(L.t("placeholder_search"), text: $vm.searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 180)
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
                                    Button(L.t("btn_change_icon")) {
                                        vm.pickCustomIconForAnyApp(app)
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(Color(hex: "#6366F1"))
                                    .controlSize(.mini)
                                    .disabled(vm.isBusy)

                                    Button(L.t("btn_restore")) {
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

    // MARK: Tab 3 - Launcher UI Theme Studio (Powered by Impeccable + Better-UI Presets)
    private var launcherUIView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L.t("header_launcher_title"))
                            .font(.system(size: 20, weight: .bold))
                        Text(L.t("header_launcher_sub"))
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button {
                        vm.applyLauncherTweaks()
                    } label: {
                        Label(L.t("btn_save_tweaks"), systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(hex: "#EC4899"))
                }

                // Clean 2x3 Visual Theme Presets Grid (never ragged 4+2!)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                    ForEach(engine.launcherThemePresets) { preset in
                        launcherPresetCard(preset)
                    }
                }

                // Fine-Tuning Studio Controls (Balanced 4-col pickers + 3-col compact sliders + 3-col switches)
                VStack(alignment: .leading, spacing: 18) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 4), spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L.t("lbl_theme")).font(.system(size: 11.5, weight: .semibold)).foregroundColor(.secondary)
                            Picker("", selection: $vm.launcherTheme) {
                                Text("System").tag("System")
                                Text("Dark").tag("Dark")
                                Text("Light").tag("Light")
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L.t("lbl_card_style")).font(.system(size: 11.5, weight: .semibold)).foregroundColor(.secondary)
                            Picker("", selection: $vm.launcherCardLook) {
                                Text("Modern").tag("Modern")
                                Text("Classic").tag("Classic")
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L.t("lbl_view_mode")).font(.system(size: 11.5, weight: .semibold)).foregroundColor(.secondary)
                            Picker("", selection: $vm.launcherViewMode) {
                                Text("Grid").tag("Grid")
                                Text("List").tag("List")
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L.t("lbl_icon_size")).font(.system(size: 11.5, weight: .semibold)).foregroundColor(.secondary)
                            Picker("", selection: $vm.launcherIconSize) {
                                Text("Small").tag("Small")
                                Text("Medium").tag("Medium")
                                Text("Large").tag("Large")
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                        }
                    }

                    Divider().opacity(0.22)

                    // Compact 3-column smooth sliders (no full-width sprawling tracks or noisy tick marks)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 20), count: 3), spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(L.t("label_card_shape"))
                                    .font(.system(size: 12, weight: .medium))
                                    .lineLimit(1)
                                Spacer()
                                Text("\(Int(round(vm.cardShapePct)))%")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#F472B6"))
                                    .monospacedDigit()
                            }
                            Slider(value: $vm.cardShapePct, in: 0...100)
                                .tint(Color(hex: "#F472B6"))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(L.t("label_spacing"))
                                    .font(.system(size: 12, weight: .medium))
                                    .lineLimit(1)
                                Spacer()
                                Text("\(Int(round(vm.spacingPct)))%")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#38BDF8"))
                                    .monospacedDigit()
                            }
                            Slider(value: $vm.spacingPct, in: 80...140)
                                .tint(Color(hex: "#38BDF8"))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(L.t("label_card_gap"))
                                    .font(.system(size: 12, weight: .medium))
                                    .lineLimit(1)
                                Spacer()
                                Text("\(Int(round(vm.cardGapPct)))%")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#A855F7"))
                                    .monospacedDigit()
                            }
                            Slider(value: $vm.cardGapPct, in: 60...160)
                                .tint(Color(hex: "#A855F7"))
                        }
                    }

                    Divider().opacity(0.22)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 20), count: 3), spacing: 10) {
                        Toggle(L.t("toggle_hover"), isOn: $vm.cardColourHover)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                        Toggle(L.t("toggle_minimal"), isOn: $vm.cardMinimal)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                        Toggle(L.t("toggle_compact"), isOn: $vm.compactDensity)
                            .toggleStyle(.switch)
                            .controlSize(.small)
                    }
                }
                .padding(18)
                .background(Color(hex: "#191D26"))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.07), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(22)
        }
    }

    private func launcherPresetCard(_ preset: UICraftEngine.LauncherThemePreset) -> some View {
        let selected = vm.selectedLauncherPresetId == preset.id
        let isZh = vm.language.resolved == .zhHans || vm.language.resolved == .zhHant
        let r = CGFloat(preset.config.panelRadius) * 0.75
        let previewBg = preset.isLightPreview ? Color(hex: preset.config.lightBg) : Color(hex: preset.config.darkBg)
        let cardFill = preset.isLightPreview ? Color(hex: preset.config.lightPanel) : Color(hex: preset.config.darkPanel)
        let barColor = preset.isLightPreview ? Color.black.opacity(0.14) : Color.white.opacity(0.18)

        return VStack(alignment: .leading, spacing: 10) {
            // Live miniature visual mockup of the preset
            HStack(spacing: preset.config.compact ? 5 : 8) {
                ForEach(0..<3, id: \.self) { i in
                    VStack(alignment: .leading, spacing: 5) {
                        RoundedRectangle(cornerRadius: max(3, r * 0.7), style: .continuous)
                            .fill(Color(hex: preset.accentHex).opacity(i == 0 ? 0.9 : 0.45))
                            .frame(width: preset.config.iconSize == "Large" ? 22 : (preset.config.iconSize == "Small" ? 14 : 18),
                                   height: preset.config.iconSize == "Large" ? 22 : (preset.config.iconSize == "Small" ? 14 : 18))
                        RoundedRectangle(cornerRadius: 2).fill(barColor).frame(height: 4)
                        if !preset.config.minimal {
                            RoundedRectangle(cornerRadius: 2).fill(barColor.opacity(0.6)).frame(width: 34, height: 3)
                        }
                    }
                    .padding(7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(cardFill)
                    .clipShape(RoundedRectangle(cornerRadius: r, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: r, style: .continuous)
                            .stroke(i == 0 && preset.config.colourHover ? Color(hex: preset.accentHex).opacity(0.85) : barColor.opacity(0.4), lineWidth: 1)
                    )
                }
            }
            .padding(10)
            .background(previewBg)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

            HStack {
                Text(isZh ? preset.nameZh : preset.nameEn)
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: preset.accentHex))
                }
            }

            Text(isZh ? preset.descZh : preset.descEn)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.62))
                .lineLimit(2)
        }
        .padding(12)
        .background(selected ? Color(hex: "#23293A") : Color(hex: "#181C26"))
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(selected ? Color(hex: preset.accentHex) : Color.white.opacity(0.08), lineWidth: selected ? 1.8 : 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture {
            vm.applyLauncherPreset(preset)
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
      UICraft --self-test                            Run isolated self-tests (safe temp dir, no user config touched)
      UICraft --version                              Print version
      UICraft --help | -h                            Show this help
    """
    print(msg)
}

@inline(never)
func requireCheck(_ condition: @autoclosure () -> Bool, _ message: String) {
    if !condition() {
        fputs("SELF-TEST FAIL: \(message)\n", stderr)
        exit(1)
    }
}

func runSelfTests() {
    let fm = FileManager.default
    let engine = UICraftEngine.shared
    let tmpRoot = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("uicraft-selftest-\(UUID().uuidString)")
    var chmodPathsToReset: [String] = []
    defer {
        for p in chmodPathsToReset {
            _ = chmod(p, 0o755)
        }
        try? fm.removeItem(at: tmpRoot)
    }

    do {
        try fm.createDirectory(at: tmpRoot, withIntermediateDirectories: true)
    } catch {
        fputs("SELF-TEST FAIL: cannot create temp root \(tmpRoot.path): \(error)\n", stderr)
        exit(1)
    }

    // 1. Version consistency check
    requireCheck(UICRAFT_VERSION == "1.6.4", "Expected UICRAFT_VERSION == 1.6.4, got \(UICRAFT_VERSION)")

    // 2. --list-packs / loadPacks check
    let packs = engine.loadPacks()
    requireCheck(!packs.isEmpty, "loadPacks() returned empty list")
    requireCheck(packs.contains(where: { $0.id == "flat-kawaii" }), "loadPacks() missing flat-kawaii pack")

    // 3. P0-1: Corrupt selection.json must be backed up and must abort write without clearing/overwriting original
    guard let preset = engine.launcherThemePresets.first else {
        fputs("SELF-TEST FAIL: no launcherThemePresets found\n", stderr)
        exit(1)
    }
    let corruptThemesDir = tmpRoot.appendingPathComponent("themes-corrupt")
    try? fm.createDirectory(at: corruptThemesDir, withIntermediateDirectories: true)
    let corruptSelURL = corruptThemesDir.appendingPathComponent("selection.json")
    let corruptPayload = Data("{not valid json!!! \"keep\": 123".utf8)
    do {
        try corruptPayload.write(to: corruptSelURL)
    } catch {
        fputs("SELF-TEST FAIL: failed writing corrupt fixture: \(error)\n", stderr)
        exit(1)
    }
    let corruptRes = engine.applySuiteThemePreset(preset, themesDir: corruptThemesDir, syncLauncherAppearance: false)
    if case .success = corruptRes {
        requireCheck(false, "Corrupt selection.json unexpectedly succeeded")
    }
    let afterCorruptData = try? Data(contentsOf: corruptSelURL)
    requireCheck(afterCorruptData == corruptPayload, "Corrupt selection.json was modified or cleared instead of preserved")
    let corruptDirItems = (try? fm.contentsOfDirectory(atPath: corruptThemesDir.path)) ?? []
    let corruptBaks = corruptDirItems.filter { $0.hasPrefix("selection.json.corrupt-") && $0.hasSuffix(".bak") }
    requireCheck(corruptBaks.count == 1, "Expected 1 selection.json.corrupt-*.bak backup, found \(corruptBaks)")
    if let bakName = corruptBaks.first {
        let bakData = try? Data(contentsOf: corruptThemesDir.appendingPathComponent(bakName))
        requireCheck(bakData == corruptPayload, "Backup contents do not match original corrupt selection.json")
    }

    // Also verify non-object JSON (array) triggers the same backup + abort guard
    let arrayThemesDir = tmpRoot.appendingPathComponent("themes-array")
    try? fm.createDirectory(at: arrayThemesDir, withIntermediateDirectories: true)
    let arraySelURL = arrayThemesDir.appendingPathComponent("selection.json")
    let arrayPayload = Data("[1, 2, 3]".utf8)
    try? arrayPayload.write(to: arraySelURL)
    let arrayRes = engine.applySuiteThemePreset(preset, themesDir: arrayThemesDir, syncLauncherAppearance: false)
    if case .success = arrayRes {
        requireCheck(false, "Non-object selection.json unexpectedly succeeded")
    }
    requireCheck((try? Data(contentsOf: arraySelURL)) == arrayPayload, "Non-object selection.json was overwritten")
    let arrayBaks = ((try? fm.contentsOfDirectory(atPath: arrayThemesDir.path)) ?? []).filter { $0.hasPrefix("selection.json.corrupt-") && $0.hasSuffix(".bak") }
    requireCheck(arrayBaks.count == 1, "Expected backup for non-object selection.json")

    // 4. Valid selection.json initialization & read/write consistency (preserving unknown keys)
    let validThemesDir = tmpRoot.appendingPathComponent("themes-valid")
    let initRes = engine.applySuiteThemePreset(preset, themesDir: validThemesDir, syncLauncherAppearance: false)
    if case .failure(let err) = initRes {
        requireCheck(false, "Fresh selection.json init failed: \(err.localizedDescription)")
    }
    let validSelURL = validThemesDir.appendingPathComponent("selection.json")
    if let d1 = try? Data(contentsOf: validSelURL),
       let j1 = try? JSONSerialization.jsonObject(with: d1) as? [String: Any] {
        requireCheck((j1["revision"] as? Int) == 1, "Expected initial revision == 1")
        requireCheck((j1["written_by"] as? String) == "uicraft \(UICRAFT_VERSION)", "Expected written_by uicraft \(UICRAFT_VERSION)")
    } else {
        requireCheck(false, "Failed to read initialized selection.json")
    }

    let seededObj: [String: Any] = [
        "schema_version": 2,
        "revision": 7,
        "library_revision": 4,
        "custom_user_key": "preserve_me",
        "suite": [
            "extra_nested": true,
        ],
    ]
    let seededData = try! JSONSerialization.data(withJSONObject: seededObj, options: [.prettyPrinted, .sortedKeys])
    try? seededData.write(to: validSelURL)
    let updateRes = engine.applySuiteThemePreset(preset, themesDir: validThemesDir, syncLauncherAppearance: false)
    if case .failure(let err) = updateRes {
        requireCheck(false, "Valid selection.json update failed: \(err.localizedDescription)")
    }
    if let d2 = try? Data(contentsOf: validSelURL),
       let j2 = try? JSONSerialization.jsonObject(with: d2) as? [String: Any],
       let suite2 = j2["suite"] as? [String: Any],
       let theme2 = suite2["theme"] as? [String: String] {
        requireCheck((j2["revision"] as? Int) == 8, "Expected bumped revision == 8")
        requireCheck((j2["library_revision"] as? Int) == 5, "Expected bumped library_revision == 5")
        requireCheck((j2["custom_user_key"] as? String) == "preserve_me", "Lost unknown top-level key in selection.json")
        requireCheck((suite2["extra_nested"] as? Bool) == true, "Lost unknown nested suite key in selection.json")
        requireCheck(theme2["light"] == preset.config.suiteThemeId, "Theme light mismatch")
        requireCheck(theme2["dark"] == preset.config.suiteThemeId, "Theme dark mismatch")
    } else {
        requireCheck(false, "Failed to parse updated selection.json")
    }

    // 5. P0-2: Launcher quit timeout must abort write without touching app.ron
    let ronDir = tmpRoot.appendingPathComponent("launcher-ron")
    try? fm.createDirectory(at: ronDir, withIntermediateDirectories: true)
    let ronURL = ronDir.appendingPathComponent("app.ron")
    let origRon = "(card_shape_pct:10,spacing_pct:100,card_gap_pct:100,card_colour_hover:false,card_minimal:false,card_look:Modern,compact_density:false,icon_size:Medium,view:Grid,theme:System,theme_source:Suite,card_minimal_by_theme:false,card_look_by_theme:false,spacing_by_theme:false)"
    try? origRon.write(to: ronURL, atomically: true, encoding: .utf8)
    let timeoutRes = engine.writeLauncherAppearance(preset.config, appRonURL: ronURL, quitLauncher: {
        .failure(NSError(domain: "UICraft", code: 20, userInfo: [NSLocalizedDescriptionKey: "ArtCraft Launcher 优雅退出超时，请先手动关闭 ArtCraft Launcher 后重试。"]))
    })
    switch timeoutRes {
    case .success:
        requireCheck(false, "writeLauncherAppearance should fail when Launcher quit times out")
    case .failure(let err):
        requireCheck(err.localizedDescription.contains("请先手动关闭 ArtCraft Launcher 后重试"), "Unexpected quit-timeout message: \(err.localizedDescription)")
    }
    requireCheck((try? String(contentsOf: ronURL, encoding: .utf8)) == origRon, "app.ron was modified after quit timeout")
    requireCheck(!fm.fileExists(atPath: ronDir.appendingPathComponent("app.ron.bak").path), "app.ron.bak should not be created when aborted")

    // 6. P1-1: Single restore cleans override + batch restore trips circuit-breaker on EACCES
    let mockAppsDir = tmpRoot.appendingPathComponent("mock-apps")
    let mockOverridesDir = tmpRoot.appendingPathComponent("mock-overrides")
    try? fm.createDirectory(at: mockAppsDir, withIntermediateDirectories: true)
    try? fm.createDirectory(at: mockOverridesDir, withIntermediateDirectories: true)

    func makeMockApp(_ name: String, withCustomIcon: Bool) -> String {
        let appDir = mockAppsDir.appendingPathComponent("\(name).app")
        try? fm.createDirectory(at: appDir.appendingPathComponent("Contents"), withIntermediateDirectories: true)
        if withCustomIcon {
            let img = NSImage(size: NSSize(width: 64, height: 64))
            img.lockFocus()
            NSColor.systemPink.setFill()
            NSRect(x: 0, y: 0, width: 64, height: 64).fill()
            img.unlockFocus()
            _ = engine.setAppBundleIcon(appPath: appDir.path, iconImage: img)
        }
        return appDir.path
    }

    // Single restore verifies both bundle icon restore and Launcher PNG override deletion
    let singlePath = makeMockApp("MockSingle", withCustomIcon: true)
    let singleTarget = CraftTarget(id: "mocksingle", name: "MockSingle", subtitleZh: "", subtitleEn: "", bundleName: "MockSingle", accentHex: "#EC4899", isOfficialOverride: true, customAppPath: singlePath)
    let singleOverride = mockOverridesDir.appendingPathComponent("mocksingle.png")
    try? Data([0x89, 0x50, 0x4E, 0x47]).write(to: singleOverride)
    let singleRes = engine.restoreCraftTarget(singleTarget, overridesDir: mockOverridesDir)
    requireCheck(singleRes.bundleRestored, "Single restore failed to restore mock bundle")
    requireCheck(singleRes.overrideCleared, "Single restore did not clear Launcher PNG override")
    requireCheck(!fm.fileExists(atPath: singleOverride.path), "Launcher PNG override still exists after single restore")

    // Batch restore with EACCES in the middle must circuit-break and not touch Mock3
    let app1Path = makeMockApp("Mock1", withCustomIcon: true)
    let app2Path = makeMockApp("Mock2", withCustomIcon: true)
    let app3Path = makeMockApp("Mock3", withCustomIcon: true)
    try? Data([1, 2, 3]).write(to: mockOverridesDir.appendingPathComponent("mock1.png"))
    try? Data([1, 2, 3]).write(to: mockOverridesDir.appendingPathComponent("mock2.png"))
    try? Data([1, 2, 3]).write(to: mockOverridesDir.appendingPathComponent("mock3.png"))
    chmodPathsToReset.append(app2Path)
    requireCheck(chmod(app2Path, 0o555) == 0, "chmod 0555 failed on Mock2")

    let batchTargets = [
        CraftTarget(id: "mock1", name: "Mock1", subtitleZh: "", subtitleEn: "", bundleName: "Mock1", accentHex: "#EC4899", isOfficialOverride: true, customAppPath: app1Path),
        CraftTarget(id: "mock2", name: "Mock2", subtitleZh: "", subtitleEn: "", bundleName: "Mock2", accentHex: "#EC4899", isOfficialOverride: true, customAppPath: app2Path),
        CraftTarget(id: "mock3", name: "Mock3", subtitleZh: "", subtitleEn: "", bundleName: "Mock3", accentHex: "#EC4899", isOfficialOverride: true, customAppPath: app3Path),
    ]
    let batchRes = engine.restoreCraftSuite(targets: batchTargets, overridesDir: mockOverridesDir)
    requireCheck(batchRes.restored == 1, "Expected 1 restored before circuit breaker, got \(batchRes.restored)")
    requireCheck(batchRes.failed == ["Mock2"], "Expected failed == [Mock2], got \(batchRes.failed)")
    requireCheck(batchRes.permissionAborted, "Expected permissionAborted == true")
    requireCheck(batchRes.skippedDueToPermission == ["Mock3"], "Expected skippedDueToPermission == [Mock3], got \(batchRes.skippedDueToPermission)")
    requireCheck(fm.fileExists(atPath: app3Path + "/Icon\r"), "Mock3 custom icon should remain untouched after circuit-breaker")
    requireCheck(fm.fileExists(atPath: mockOverridesDir.appendingPathComponent("mock3.png").path), "Mock3 override should remain untouched after circuit-breaker")

    print("SELF-TEST PASS: UICraft v\(UICRAFT_VERSION) (6/6 checks green)")
}

func runCLIIfNeeded() -> Bool {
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
    if args.contains("--self-test") {
        runSelfTests()
        return true
    }
    if args.contains("--list-packs") {
        let packs = UICraftEngine.shared.loadPacks()
        for p in packs {
            print("\(p.id)\t\(p.name_en)\tdefault=\(p.default)")
        }
        return true
    }
    if args.contains("--restore-all") {
        let res = UICraftEngine.shared.restoreCraftSuite()
        let allFailed = res.failed + res.skippedDueToPermission
        if allFailed.isEmpty && !res.permissionAborted {
            print("OK: Restored \(res.restored) ArtCraft apps and cleared \(res.clearedOverrides) Launcher overrides")
        } else {
            let permNote = res.permissionAborted ? " [circuit-breaker: permission denied]" : ""
            fputs("PARTIAL: Restored \(res.restored) ArtCraft apps, cleared \(res.clearedOverrides) Launcher overrides, failed/skipped \(allFailed.count) (\(allFailed.joined(separator: ", ")))\(permNote)\n", stderr)
            if args.contains("--refresh-dock") {
                UICraftEngine.shared.refreshDock(wait: true)
            }
            exit(1)
        }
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
    if let idx = args.firstIndex(of: "--apply-theme") {
        let presetId = (idx + 1 < args.count && !args[idx + 1].hasPrefix("-")) ? args[idx + 1] : "soft-kawaii"
        guard let preset = UICraftEngine.shared.launcherThemePresets.first(where: { $0.id == presetId }) else {
            fputs("Error: theme preset '\(presetId)' not found. Available: \(UICraftEngine.shared.launcherThemePresets.map(\.id).joined(separator: ", "))\n", stderr)
            exit(1)
        }
        switch UICraftEngine.shared.applySuiteThemePreset(preset) {
        case .success:
            print("OK: Applied suite theme '\(preset.id)' -> \(UICraftEngine.shared.suiteThemesDir.path)")
            exit(0)
        case .failure(let e):
            fputs("FAIL: \(e.localizedDescription)\n", stderr)
            exit(1)
        }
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
