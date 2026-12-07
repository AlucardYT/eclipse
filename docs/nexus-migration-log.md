# Nexus → Configurações migration log

Branch `nexus-migration`, from `editor-v2`. Decisions: **S** = became a schema entry (`shell/settings/*.json`), **C** = kept as custom UI inside a section or subpage, **D** = dropped because the same option already exists elsewhere (destination says where).

## Deviations from the plan

- **Base commit.** The plan assumed `8ba1341`; HEAD was `7aff6f1` plus uncommitted editor-v2 work (SidePanel gone, part of `nexus/common` already in `components/rows`). That work was committed first as `eb58138` and the migration starts from it.
- **Nexus removed in one step.** The window, NavPane, registries and NexusState went away together with the move of the pages, because the hub pages they referenced were deleted in the same stage. The pages live on as sections through `PageNav`, a NexusState-compatible bridge, so their code barely changed.
- **Section ids.** Ids are unique across categories: the desktop clock is `deskclock` and the bar dock is `bardock`.
- **Subpages** are an array (`subpages: [{id, title, component, legacy}]`) so each keeps its old `[p, s]` for `nexus openPage` and search.
- **`section` on schema entries.** Schema rows are grouped into a section card by a `section` field instead of a separate file per section.
- **Schema-only sections.** Sections without a component (`deskclock`, `visualiser`, bar items) only list their schema rows.
- **Core feature `panels`.** Launcher, sidebar and utilities had no feature; they got a core feature with `settings/panels.json`.
- **Per-monitor target.** `Settings.screenTarget` makes the `shell` store read and save through `GlobalConfig.forScreen()`, so schema rows keep the Nexus target-screen behaviour; the selector shows on Appearance, Desktop, Bar and Panels.
- **Kept on purpose.** `UserConfigPage` keeps `.bak-nexus` and `nexus-hypr-user-check.lua` so existing backups stay found; `Tokens.sizes.nexus.*` and `GlobalConfig.nexus.*` keep their names as asked.
- **Known-bug fixes (phase 7).** Search field padding (text was clipped in the 48 px box); sliders whose range crosses zero now fill from zero (`StyledSlider.origin`); embedded sections use the full card width; the Mídia off switches were checked and use the same control (only the row background differs); empty core cards are hidden.

## Pages

| p/s | Nexus page | destination |
|---|---|---|
| 0/0 | hub page, removed | `appearance (hero + schema)` |
| 0/0 | Wallpaper | `appearance/wallpaper` |
| 0/1 | Select wallpaper | `appearance/wallpaper/all` |
| 0/2 | Wallpaper folder | `appearance/wallpaper/category` |
| 0/3 | Colors | `appearance/wallpaper/colours` |
| 1/0 | hub page, removed | `desktop` |
| 1/1 | Desktop clock | `desktop/deskclock` |
| 1/2 | hub page, removed | `desktop › Lyrics card` |
| 1/3 | Background visualiser | `desktop/visualiser` |
| 1/4 | end-4 clock | `desktop/end4clock` |
| 1/5 | Wallpaper to the beat | `desktop/wallbeat` |
| 1/6 | hub page, removed | `desktop › Parallax card` |
| 2/0 | Shell Tokens | `appearance/tokens` |
| 2/1 | Rounding & Spacing | `appearance/tokens/rounding` |
| 2/2 | Font Sizes | `appearance/tokens/fonts` |
| 2/3 | Bar & Dashboard Sizes | `appearance/tokens/sizes` |
| 2/4 | Window & Lock Sizes | `appearance/tokens/window` |
| 2/5 | Shell Element Sizes | `appearance/tokens/elements` |
| 3/0 | Network | `devices/network` |
| 3/1 | Ethernet | `devices/network/ethernet` |
| 3/2 | Add network | `devices/network/add` |
| 3/3 | Network details | `devices/network/wifi` |
| 3/4 | VPN | `devices/network/vpn` |
| 3/5 | All networks | `devices/network/all` |
| 3/6 | Saved networks | `devices/network/saved` |
| 4/0 | Bluetooth | `devices/bluetooth` |
| 4/1 | Device info | `devices/bluetooth/device` |
| 4/2 | Pair new device | `devices/bluetooth/pair` |
| 5/0 | Audio | `media/audio` |
| 5/1 | App volumes | `media/audio/apps` |
| 5/2 | Sound theme | `media/audio/sounds` |
| 6/0 | hub page, removed | `panels` |
| 6/1 | Dashboard | `panels/dashboard` |
| 6/2 | hub page, removed | `bar` |
| 6/3 | Launcher | `panels/launcher` |
| 6/4 | Sidebar | `panels/sidebar` |
| 6/5 | Utilities | `panels/utilities` |
| 6/6 | Taskbar components | `bar/components` |
| 6/7 | Workspaces | `bar/workspaces` |
| 6/8 | Active window | `bar/activewindow` |
| 6/9 | Tray | `bar/tray` |
| 6/10 | Status icons | `bar/statusicons` |
| 6/11 | Clock | `bar/clock` |
| 6/12 | Dock | `bar/bardock` |
| 6/13 | GitHub | `bar/github` |
| 6/14 | Spotify | `bar/spotify` |
| 6/15 | Dock | `panels/dock` |
| 6/16 | Keybind cheatsheet | `panels/cheatsheet` |
| 7/0 | Apps | `system/apps` |
| 7/1 | All apps | `system/apps/all` |
| 7/2 | App info | `system/apps/info` |
| 8/0 | Startup | `system/startup` |
| 9/0 | Hyprland | `system/hyprland` |
| 9/1 | Variables | `system/hyprland/variables` |
| 9/2 | Keybinds | `system/hyprland/keybinds` |
| 9/3 | User configuration | `system/hyprland/user` |
| 10/0 | Services | `system/services` |
| 10/1 | Notifications | `system/services/notifications` |
| 10/2 | Game mode | `system/services/gamemode` |
| 10/3 | Target windows | `system/services/targets` |
| 10/4 | Discord Rich Presence | `system/discordrpc` |
| 10/5 | Picture in Picture | `system/pip` |
| 10/6 | Quick Share | `devices/quickshare` |
| 11/0 | Displays | `devices/displays` |
| 11/1 | Workspaces | `devices/displays/workspaces` |
| 11/2 | Workspace rule | `devices/displays/rule` |
| 12/0 | Plugins | `system/plugins` |
| 13/0 | Game panel | `system/gamepanel` |
| 14/0 | Language & region | `system/language` |
| 15/0 | About | `system/about` |
| 16/0 | hub page, removed | `home` |

## Controls

| page | control | label | decision | destination |
|---|---|---|---|---|
| p0/s0 WallpaperAndStyle | ToggleRow | Display wallpaper | D | appearance.wallpaperEnabled |
| p0/s0 WallpaperAndStyle | ToggleRow | Recolor wallpaper | D | appearance.wallpaperRecolor |
| p0/s0 WallpaperAndStyle | SliderRow | Recolor strength | D | appearance.wallpaperRecolorStrength |
| p0/s0 WallpaperAndStyle | SelectRow | Video Hardware Decoder | D | appearance.hwDecoder (pauser:hwDecoder) |
| p0/s0 WallpaperAndStyle | ToggleRow | Pause animated wallpapers on battery | D | appearance.pauseOnBattery |
| p0/s0 WallpaperAndStyle | ToggleRow | Pause animated wallpapers behind windows | D | appearance.pauseBehindWindows |
| p0/s0 WallpaperAndStyle | ToggleRow | Animate wallpaper transitions | D | appearance.wallpaperTransitions |
| p0/s0 WallpaperAndStyle | ToggleRow | Bezel mode (Pitch black) | D | appearance.pitchBlack |
| p0/s0 WallpaperAndStyle | ToggleRow | Islands | D | appearance.islands |
| p0/s0 WallpaperAndStyle | ToggleRow | Transparency | D | appearance.transparency + Effects card in the hero |
| p0/s0 WallpaperAndStyle | SliderRow | Base transparency level | D | appearance.transparencyBase / Panel opacity fader |
| p0/s0 WallpaperAndStyle | SliderRow | Layer transparency level | D | appearance.transparencyLayers / Card opacity fader |
| p0/s0 WallpaperAndStyle | ToggleRow | Dark theme | D | Mode card in the hero (Light / Dark / Auto) |
| p0/s0 WallpaperAndStyle | ToggleRow | Sunrice style | D | appearance.effects |
| p0/s0 WallpaperAndStyle | ToggleRow | Thin rims | D | appearance.rims |
| p0/s0 WallpaperAndStyle | ToggleRow | Accent glow | D | appearance.accentGlow |
| p0/s0 WallpaperAndStyle | ToggleRow | Keyboard focus ring | D | appearance.focusRings |
| p0/s0 WallpaperAndStyle | ToggleRow | Reduce motion | D | appearance.reducedMotion |
| p0/s0 WallpaperAndStyle | SliderRow | Animation speed | D | appearance schema entry shell:appearance.anim.durations.scale |
| p0/s3 ColourSelect | ToggleRow | Smart color scheme | D | appearance.smartScheme |
| p0/s3 ColourSelect | SelectRow | Color Scheme | C | appearance/wallpaper/colours |
| p0/s3 ColourSelect | SelectRow | Scheme Variant | C | appearance/wallpaper/colours |
| p0/s3 ColourSelect | PaletteSection | PaletteSection | C | appearance/wallpaper/colours |
| p1/s0 BackgroundPage | NavRow | Widgets | D | navigation: the target is a section or subpage now |
| p1/s0 BackgroundPage | NavRow | Desktop clock | D | navigation: the target is a section or subpage now |
| p1/s0 BackgroundPage | NavRow | Desktop lyrics | D | navigation: the target is a section or subpage now |
| p1/s0 BackgroundPage | NavRow | Background visualiser | D | navigation: the target is a section or subpage now |
| p1/s0 BackgroundPage | NavRow | Wallpaper to the beat | D | navigation: the target is a section or subpage now |
| p1/s0 BackgroundPage | NavRow | Parallax | D | navigation: the target is a section or subpage now |
| p1/s1 DesktopClockPage | ToggleRow | Enable desktop clock | S | wallpaper.desktopClockEnabled (desktop/deskclock) |
| p1/s1 DesktopClockPage | SelectRow | Position | S | wallpaper.desktopClockPosition (desktop/deskclock) |
| p1/s1 DesktopClockPage | SliderRow | Scale | S | wallpaper.desktopClockScale (desktop/deskclock) |
| p1/s1 DesktopClockPage | ToggleRow | Invert colors | S | wallpaper.desktopClockInvertColors (desktop/deskclock) |
| p1/s1 DesktopClockPage | ToggleRow | Enable background | S | wallpaper.desktopClockBackgroundEnabled (desktop/deskclock) |
| p1/s1 DesktopClockPage | SliderRow | Opacity | S | wallpaper.desktopClockBackgroundOpacity (desktop/deskclock) |
| p1/s1 DesktopClockPage | ToggleRow | Blur | S | wallpaper.desktopClockBackgroundBlur (desktop/deskclock) |
| p1/s1 DesktopClockPage | ToggleRow | Enable shadow | S | wallpaper.desktopClockShadowEnabled (desktop/deskclock) |
| p1/s1 DesktopClockPage | SliderRow | Opacity | S | wallpaper.desktopClockShadowOpacity (desktop/deskclock) |
| p1/s1 DesktopClockPage | SliderRow | Blur strength | S | wallpaper.desktopClockShadowBlur (desktop/deskclock) |
| p1/s2 DesktopLyricsPage | ToggleRow | Enable desktop lyrics | S | lyrics.desktopLyricsEnabled |
| p1/s2 DesktopLyricsPage | ToggleRow | Overlay lyrics | S | lyrics.desktopLyricsOverlay |
| p1/s2 DesktopLyricsPage | ToggleRow | Auto-hide for fullscreen windows | S | lyrics.desktopLyricsAutoHideFullscreen |
| p1/s2 DesktopLyricsPage | ToggleRow | Auto-hide for tiled windows | S | lyrics.desktopLyricsAutoHideTiled |
| p1/s2 DesktopLyricsPage | SelectRow | Position | S | lyrics.desktopLyricsPosition |
| p1/s2 DesktopLyricsPage | SliderRow | Scale | S | lyrics.desktopLyricsScale |
| p1/s2 DesktopLyricsPage | ToggleRow | Invert colors | S | lyrics.desktopLyricsInvertColors |
| p1/s2 DesktopLyricsPage | ToggleRow | Enable background | S | lyrics.desktopLyricsBackgroundEnabled |
| p1/s2 DesktopLyricsPage | SliderRow | Opacity | S | lyrics.desktopLyricsBackgroundOpacity |
| p1/s2 DesktopLyricsPage | ToggleRow | Blur | S | lyrics.desktopLyricsBackgroundBlur |
| p1/s2 DesktopLyricsPage | ToggleRow | Enable shadow | S | lyrics.desktopLyricsShadowEnabled |
| p1/s2 DesktopLyricsPage | SliderRow | Opacity | S | lyrics.desktopLyricsShadowOpacity |
| p1/s2 DesktopLyricsPage | SliderRow | Blur strength | S | lyrics.desktopLyricsShadowBlur |
| p1/s3 VisualiserPage | ToggleRow | Enable background visualiser | S | wallpaper.visualiserEnabled (desktop/visualiser) |
| p1/s3 VisualiserPage | ToggleRow | Auto-hide visualiser | S | wallpaper.visualiserAutoHide (desktop/visualiser) |
| p1/s3 VisualiserPage | ToggleRow | Blur background | S | wallpaper.visualiserBlur (desktop/visualiser) |
| p1/s3 VisualiserPage | SliderRow | Rounding | S | wallpaper.visualiserRounding (desktop/visualiser) |
| p1/s3 VisualiserPage | SliderRow | Spacing | S | wallpaper.visualiserSpacing (desktop/visualiser) |
| p1/s3 VisualiserPage | StepperRow | Visualiser bars | S | wallpaper.visualiserBars (desktop/visualiser) |
| p1/s4 End4ClockPage | StepperRow | Distance from edge | C | desktop/end4clock |
| p1/s4 End4ClockPage | RowButton | Reset position | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Scale | S | wallpaper.desktopClockScale (desktop/deskclock) |
| p1/s4 End4ClockPage | ToggleRow | Invert colors | S | wallpaper.desktopClockInvertColors (desktop/deskclock) |
| p1/s4 End4ClockPage | ToggleRow | Enable background | S | wallpaper.desktopClockBackgroundEnabled (desktop/deskclock) |
| p1/s4 End4ClockPage | SliderRow | Background opacity | S | wallpaper.desktopClockBackgroundOpacity (desktop/deskclock) |
| p1/s4 End4ClockPage | ToggleRow | Enable shadow | S | wallpaper.desktopClockShadowEnabled (desktop/deskclock) |
| p1/s4 End4ClockPage | SliderRow | Shadow opacity | S | wallpaper.desktopClockShadowOpacity (desktop/deskclock) |
| p1/s4 End4ClockPage | SliderRow | Shadow blur | S | wallpaper.desktopClockShadowBlur (desktop/deskclock) |
| p1/s4 End4ClockPage | StepperRow | Cookie sides | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Shadow size | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Font size | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Font weight | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Rounding | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Width | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Intensity | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Distance | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Blur | C | desktop/end4clock |
| p1/s4 End4ClockPage | SliderRow | Spread | C | desktop/end4clock |
| p1/s4 End4ClockPage | TextFieldRow | Quote text | C | desktop/end4clock |
| p1/s5 WallpaperBeatPage | ToggleRow | Wallpaper to the music beat | D | module switch on its card (Modules) |
| p1/s5 WallpaperBeatPage | ChipRow | Effect | C | system/plugins |
| p1/s5 WallpaperBeatPage | SliderRow | Intensity | C | desktop/end4clock |
| p1/s5 WallpaperBeatPage | ToggleRow | Only while music plays | D | wallbeat.onlyPlaying |
| p1/s5 WallpaperBeatPage | ToggleRow | All apps | C | desktop/wallbeat |
| p1/s6 ParallaxPage | ToggleRow | Wallpaper parallax | D | module switch on its card (Modules) |
| p1/s6 ParallaxPage | SliderRow | Zoom (more zoom = more movement) | D | parallax.json extras:parallaxZoom |
| p1/s6 ParallaxPage | ChipRow | Direction | D | parallax.json extras:parallaxDirection |
| p1/s6 ParallaxPage | ToggleRow | Inverted | D | parallax.invert |
| p1/s6 ParallaxPage | SliderRow | Workspaces to reach the wallpaper's end | D | parallax.json extras:parallaxWorkspaces |
| p1/s6 ParallaxPage | SliderRow | Movement duration | D | parallax.json extras:parallaxDuration |
| p1/s6 ParallaxPage | ToggleRow | Move with the sidebar | D | parallax.sidebar |
| p1/s6 ParallaxPage | ToggleRow | Move the widgets too | D | parallax.widgets |
| p1/s6 ParallaxPage | SliderRow | How much the widgets move (100% = same as the wallpaper) | D | parallax.json extras:parallaxWidgetsFactor |
| p2/s0 TokensPage | NavRow | Rounding & Spacing | C | appearance/tokens |
| p2/s0 TokensPage | NavRow | Font Sizes | C | appearance/tokens |
| p2/s0 TokensPage | NavRow | Bar & Dashboard Sizes | C | appearance/tokens |
| p2/s0 TokensPage | NavRow | Window & Lock Sizes | C | appearance/tokens |
| p2/s0 TokensPage | NavRow | Shell Element Sizes | C | appearance/tokens |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Small | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Small | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Medium | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Large Increased | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Large Increased | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Extra Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Small | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Small | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Medium | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Large Increased | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Large Increased | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Extra Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Small | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Small | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Medium | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Large Increased | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Large | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Large Increased | C | appearance/tokens/rounding |
| p2/s1 RoundingSpacingPage | StepperRow | Extra Extra Large | C | appearance/tokens/rounding |
| p2/s2 FontSizesPage | StepperRow | Small | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Smaller | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Normal | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Larger | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Large | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Extra Large | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Mono Small | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Mono Medium | C | appearance/tokens/fonts |
| p2/s2 FontSizesPage | StepperRow | Mono Large | C | appearance/tokens/fonts |
| p2/s3 BarDashboardPage | StepperRow | Inner Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Window Preview Size | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Tray Menu Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Battery Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Network Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Keyboard Layout Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | User Card Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Logo Size | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Uptime Text Size | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Date/Time Widget Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Weather Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Media Widget Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Media Section Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Media Cover Art Size | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Media Tab Width | C | appearance/tokens/sizes |
| p2/s3 BarDashboardPage | StepperRow | Media Tab Height | C | appearance/tokens/sizes |
| p2/s4 WindowLockPage | SliderRow | Height Multiplier | C | appearance/tokens/window |
| p2/s4 WindowLockPage | SliderRow | Aspect Ratio | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Center Card Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Forecast Item Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Large Logo Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Large Font Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | SliderRow | Height Multiplier | C | appearance/tokens/window |
| p2/s4 WindowLockPage | SliderRow | Aspect Ratio | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Minimum Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Minimum Height | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Max Navigation Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Max Content Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Popup Width | C | appearance/tokens/window |
| p2/s4 WindowLockPage | SliderRow | Height Multiplier | C | appearance/tokens/window |
| p2/s4 WindowLockPage | StepperRow | Details Pane Width | C | appearance/tokens/window |
| p2/s5 ShellElementsPage | StepperRow | Item Width | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Item Height | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Wallpaper Grid Width | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Wallpaper Grid Height | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Notification Width | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | App Image Size | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Badge Indicator Size | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Slider Width | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Slider Height | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Session Menu Button Size | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Sidebar Width | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Utilities Drawer Width | C | appearance/tokens/elements |
| p2/s5 ShellElementsPage | StepperRow | Toast Notification Width | C | appearance/tokens/elements |
| p3/s0 NetworkPage | ToggleRow | Wi-Fi | C | devices/network |
| p3/s0 NetworkPage | RowButton | Show all networks (%1) | C | devices/network |
| p3/s0 NetworkPage | RowButton | Saved networks | C | devices/network |
| p3/s0 NetworkPage | RowButton | Add network | C | devices/network |
| p3/s0 NetworkPage | ToggleRow | VPN | C | devices/network |
| p3/s0 NetworkPage | RowButton | Add provider | C | devices/network |
| p3/s1 EthernetDetailPage | InfoRow | Status | C | devices/network/ethernet |
| p3/s1 EthernetDetailPage | InfoRow | Interface | C | devices/network/ethernet |
| p3/s1 EthernetDetailPage | InfoRow | Speed | C | devices/network/ethernet |
| p3/s1 EthernetDetailPage | InfoRow | IP address | C | devices/network/ethernet |
| p3/s1 EthernetDetailPage | InfoRow | Gateway | C | devices/network/ethernet |
| p3/s1 EthernetDetailPage | InfoRow | MAC address | C | devices/network/ethernet |
| p3/s1 EthernetDetailPage | SelectRow | IP assignment | C | devices/network/ethernet |
| p3/s2 AddNetworkPage | ToggleRow | Hidden network | C | devices/network/add |
| p3/s2 AddNetworkPage | SelectRow | Security | C | devices/network/add |
| p3/s3 NetworkDetailPage | InfoRow | Signal | C | devices/network/wifi |
| p3/s3 NetworkDetailPage | InfoRow | Security | C | devices/network/wifi |
| p3/s3 NetworkDetailPage | InfoRow | Frequency | C | devices/network/wifi |
| p3/s3 NetworkDetailPage | InfoRow | IP address | C | devices/network/wifi |
| p3/s3 NetworkDetailPage | InfoRow | Gateway | C | devices/network/wifi |
| p3/s3 NetworkDetailPage | InfoRow | MAC address | C | devices/network/wifi |
| p3/s3 NetworkDetailPage | ToggleRow | Connect automatically | C | devices/network/wifi |
| p3/s3 NetworkDetailPage | SelectRow | IP assignment | C | devices/network/wifi |
| p4/s0 BluetoothPage | ToggleRow | Bluetooth | C | devices/bluetooth |
| p4/s0 BluetoothPage | RowButton | Pair new device | C | devices/bluetooth |
| p4/s0 BluetoothPage | ToggleRow | Discoverable | C | devices/bluetooth |
| p4/s0 BluetoothPage | ToggleRow | Pairable | C | devices/bluetooth |
| p4/s1 BtDeviceInfo | ToggleRow | Trusted | C | devices/bluetooth/device |
| p4/s1 BtDeviceInfo | ToggleRow | Reconnect on startup | C | devices/bluetooth/device |
| p4/s1 BtDeviceInfo | ToggleRow | Blocked | C | devices/bluetooth/device |
| p4/s1 BtDeviceInfo | ToggleRow | Wake allowed | C | devices/bluetooth/device |
| p5/s0 AudioPage | SliderRow | Output | C | media/audio |
| p5/s0 AudioPage | ToggleRow | Muted | C | media/audio |
| p5/s0 AudioPage | SliderRow | Input | C | media/audio |
| p5/s0 AudioPage | ToggleRow | Muted | C | media/audio |
| p5/s0 AudioPage | NavRow | App volumes | C | media/audio |
| p5/s0 AudioPage | ToggleRow | Enable sound effects | S | media.soundsEnabled (media/audio) |
| p5/s0 AudioPage | NavRow | Sound theme | C | media/audio |
| p5/s0 AudioPage | SliderRow | SFX Volume | C | media/audio |
| p5/s0 AudioPage | SliderRow | Notification Volume | C | media/audio |
| p5/s0 AudioPage | ToggleRow | Notifications | S | media.notifSound (media/audio) |
| p5/s0 AudioPage | ToggleRow | Camera click | S | media.soundsCameraClick (media/audio) |
| p5/s0 AudioPage | ToggleRow | Charging started | S | media.soundsChargingStarted (media/audio) |
| p5/s0 AudioPage | ToggleRow | Volume tick | S | media.soundsEffectTick (media/audio) |
| p5/s0 AudioPage | ToggleRow | Screen lock | S | media.soundsLock (media/audio) |
| p5/s0 AudioPage | ToggleRow | Screen unlock | S | media.soundsUnlock (media/audio) |
| p5/s0 AudioPage | ToggleRow | Low battery | S | media.soundsLowBattery (media/audio) |
| p5/s0 AudioPage | ToggleRow | Screen record | S | media.soundsScreenRecord (media/audio) |
| p5/s2 SoundThemePage | RowButton | Eclipse default | C | media/audio/sounds |
| p5/s2 SoundThemePage | RowButton | RowButton | C | media/audio/sounds |
| p5/s2 SoundThemePage | ToggleRow | Notifications | S | media.notifSound (media/audio) |
| p5/s2 SoundThemePage | ToggleRow | ToggleRow | C | media/audio/sounds |
| p5/s2 SoundThemePage | SelectRow | Timbre | C | media/audio/sounds |
| p5/s2 SoundThemePage | StepperRow | Pitch | C | media/audio/sounds |
| p5/s2 SoundThemePage | SliderRow | Echo | C | media/audio/sounds |
| p5/s2 SoundThemePage | SliderRow | Echo length | C | media/audio/sounds |
| p5/s2 SoundThemePage | SliderRow | Pace | C | media/audio/sounds |
| p5/s2 SoundThemePage | SliderRow | Theme volume | C | media/audio/sounds |
| p5/s2 SoundThemePage | RowButton | Saved to ~/.local/share/sounds/calmo-%1 | C | media/audio/sounds |
| p5/s2 SoundThemePage | RowButton | Reset to defaults | C | media/audio/sounds |
| p6/s0 PanelsPage | NavRow | Dashboard | D | navigation: the target is a section or subpage now |
| p6/s0 PanelsPage | NavRow | Bar and dock | D | navigation: the target is a section or subpage now |
| p6/s0 PanelsPage | NavRow | Launcher | D | navigation: the target is a section or subpage now |
| p6/s0 PanelsPage | NavRow | Sidebar | D | navigation: the target is a section or subpage now |
| p6/s0 PanelsPage | NavRow | Keybind cheatsheet | D | navigation: the target is a section or subpage now |
| p6/s0 PanelsPage | NavRow | Utilities | D | navigation: the target is a section or subpage now |
| p6/s1 DashboardPanel | ToggleRow | Enabled | S | dashboard.enabled |
| p6/s1 DashboardPanel | ToggleRow | Show on hover | S | dashboard.showOnHover |
| p6/s1 DashboardPanel | SelectRow | Dashboard profile picture shape | S | dashboard.profilePicShape |
| p6/s1 DashboardPanel | SelectRow | Lock screen profile picture shape | D | lock.profilePicShape |
| p6/s1 DashboardPanel | ToggleRow | Show clock seconds | S | dashboard.showClockSeconds |
| p6/s1 DashboardPanel | ToggleRow | Dashboard | S | dashboard.showDashboard |
| p6/s1 DashboardPanel | ToggleRow | Media | S | dashboard.showMedia |
| p6/s1 DashboardPanel | ToggleRow | Performance | S | dashboard.showPerformance |
| p6/s1 DashboardPanel | ToggleRow | Elo | S | dashboard.dashElo |
| p6/s1 DashboardPanel | ToggleRow | Weather | S | dashboard.showWeather |
| p6/s1 DashboardPanel | ToggleRow | Terminal | S | dashboard.showTerminal |
| p6/s1 DashboardPanel | ToggleRow | Hyprland splash | S | dashboard.showHyprlandSplash |
| p6/s1 DashboardPanel | ToggleRow | Recolor media GIF | S | dashboard.colorizeMediaGif |
| p6/s1 DashboardPanel | ToggleRow | Use material shapes | S | dashboard.useMediaShapes |
| p6/s1 DashboardPanel | ToggleRow | Randomize shape colors | S | dashboard.randomizeMediaShapeColors |
| p6/s1 DashboardPanel | ToggleRow | Sync with music | S | dashboard.syncMediaShapesToBeat |
| p6/s1 DashboardPanel | ToggleRow | Replace lyrics with visuals | S | dashboard.replaceMediaLyricsWithVisuals |
| p6/s1 DashboardPanel | SelectRow | Preset | C | panels/dashboard |
| p6/s1 DashboardPanel | ToggleRow | Lyrics | S | dashboard.mediaShowLyrics |
| p6/s1 DashboardPanel | ToggleRow | Song alert | C | panels/dashboard |
| p6/s1 DashboardPanel | ToggleRow | Full song title | S | dashboard.mediaFullTitle |
| p6/s1 DashboardPanel | ToggleRow | Visualiser | S | dashboard.mediaVisualiser |
| p6/s1 DashboardPanel | StepperRow | Visualiser bars | S | dashboard.mediaVisualiserBars |
| p6/s1 DashboardPanel | ToggleRow | Rotating cover | S | dashboard.mediaCoverRotate |
| p6/s1 DashboardPanel | ToggleRow | Wavy progress bar | S | dashboard.mediaWavyProgress |
| p6/s1 DashboardPanel | ToggleRow | Current lyric glow | S | dashboard.mediaLyricGlow |
| p6/s1 DashboardPanel | ToggleRow | Background shapes | S | dashboard.mediaBgShapes |
| p6/s1 DashboardPanel | ToggleRow | Weather location | C | panels/dashboard |
| p6/s1 DashboardPanel | ToggleRow | Phone wallpaper | S | dashboard.eloWallpaper |
| p6/s1 DashboardPanel | ToggleRow | Battery | S | dashboard.eloBattery |
| p6/s1 DashboardPanel | ToggleRow | Notifications | S | dashboard.eloNotifs |
| p6/s1 DashboardPanel | StepperRow | Notifications shown | S | dashboard.eloMaxNotifs |
| p6/s1 DashboardPanel | ToggleRow | Send file button | S | dashboard.eloShareButton |
| p6/s1 DashboardPanel | ToggleRow | Cast screen button | S | dashboard.eloMirrorButton |
| p6/s1 DashboardPanel | ToggleRow | Open Elo button | S | dashboard.eloOpenButton |
| p6/s1 DashboardPanel | ToggleRow | Battery | S | dashboard.performanceShowBattery |
| p6/s1 DashboardPanel | ToggleRow | GPU | S | dashboard.performanceShowGpu |
| p6/s1 DashboardPanel | ToggleRow | CPU | S | dashboard.performanceShowCpu |
| p6/s1 DashboardPanel | ToggleRow | Memory | S | dashboard.performanceShowMemory |
| p6/s1 DashboardPanel | ToggleRow | Storage | S | dashboard.performanceShowStorage |
| p6/s1 DashboardPanel | ToggleRow | Network | S | dashboard.performanceShowNetwork |
| p6/s1 DashboardPanel | StepperRow | Drag threshold | S | dashboard.dragThreshold |
| p6/s2 TaskbarPanel | ToggleRow | Persistent | D | bar.persistent |
| p6/s2 TaskbarPanel | SelectRow | Position | D | bar.position |
| p6/s2 TaskbarPanel | ToggleRow | Show on hover | D | bar.showOnHover |
| p6/s2 TaskbarPanel | StepperRow | Drag threshold | S | bar.dragThreshold |
| p6/s2 TaskbarPanel | NavRow | Taskbar components | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | Workspaces | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | Active window | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | Dock | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | Tray | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | Status icons | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | Clock | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | GitHub | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | NavRow | Spotify | D | navigation: the target is a section or subpage now |
| p6/s2 TaskbarPanel | ToggleRow | Workspaces | D | bar.scrollWorkspaces |
| p6/s2 TaskbarPanel | ToggleRow | Volume | D | bar.scrollVolume |
| p6/s2 TaskbarPanel | ToggleRow | Brightness | D | bar.scrollBrightness |
| p6/s3 LauncherPanel | ToggleRow | Enabled | S | panels.launcherEnabled (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Show on hover | S | panels.launcherShowOnHover (panels/launcher) |
| p6/s3 LauncherPanel | TextFieldRow | Action prefix | C | panels/launcher |
| p6/s3 LauncherPanel | StepperRow | Max items shown | S | panels.launcherMaxShown (panels/launcher) |
| p6/s3 LauncherPanel | StepperRow | Max wallpapers | S | panels.launcherMaxWallpapers (panels/launcher) |
| p6/s3 LauncherPanel | StepperRow | Drag threshold | S | panels.launcherDragThreshold (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Category tabs | S | panels.launcherTabs (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Show tab names | C | panels/launcher |
| p6/s3 LauncherPanel | ToggleRow | Vim keybinds | S | panels.launcherVimKeybinds (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Enable dangerous actions | S | panels.launcherEnableDangerousActions (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Apps | S | panels.launcherUseFuzzyApps (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Actions | S | panels.launcherUseFuzzyActions (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Schemes | S | panels.launcherUseFuzzySchemes (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Variants | S | panels.launcherUseFuzzyVariants (panels/launcher) |
| p6/s3 LauncherPanel | ToggleRow | Wallpapers | S | panels.launcherUseFuzzyWallpapers (panels/launcher) |
| p6/s4 SidebarPanel | ToggleRow | Enabled | S | panels.sidebarEnabled (panels/sidebar) |
| p6/s4 SidebarPanel | StepperRow | Drag threshold | S | panels.sidebarDragThreshold (panels/sidebar) |
| p6/s4 SidebarPanel | SelectRow | Wallpaper | C | panels/sidebar |
| p6/s4 SidebarPanel | ToggleRow | Quick controls | S | panels.sidebarQuick (panels/sidebar) |
| p6/s4 SidebarPanel | ToggleRow | Calendar | S | panels.sidebarCalendar (panels/sidebar) |
| p6/s4 SidebarPanel | ToggleRow | Show News Tab | C | panels/sidebar |
| p6/s4 SidebarPanel | ToggleRow | Enable Assistant | S | panels.aiEnableOllama (panels/sidebar) |
| p6/s4 SidebarPanel | ToggleRow | Enable Tool Usage | S | panels.aiEnableCelestialMode (panels/sidebar) |
| p6/s4 SidebarPanel | ToggleRow | Enable OpenRouter | S | panels.aiEnableOpenRouter (panels/sidebar) |
| p6/s4 SidebarPanel | TextFieldRow | OpenRouter API key | C | panels/sidebar |
| p6/s4 SidebarPanel | TextFieldRow | OpenRouter model | C | panels/sidebar |
| p6/s4 SidebarPanel | ToggleRow | Enable OpenClaw | S | panels.aiEnableOpenClaw (panels/sidebar) |
| p6/s4 SidebarPanel | TextFieldRow | OpenClaw gateway URL | C | panels/sidebar |
| p6/s4 SidebarPanel | TextFieldRow | OpenClaw token | C | panels/sidebar |
| p6/s4 SidebarPanel | TextFieldRow | OpenClaw model | C | panels/sidebar |
| p6/s4 SidebarPanel | ToggleRow | Enable Claude | C | panels/sidebar |
| p6/s4 SidebarPanel | SelectRow | Subscription (Claude Code) | C | panels/sidebar |
| p6/s4 SidebarPanel | TextFieldRow | Anthropic API key | C | panels/sidebar |
| p6/s4 SidebarPanel | TextFieldRow | Claude model | C | panels/sidebar |
| p6/s4 SidebarPanel | SelectRow | Low | C | panels/sidebar |
| p6/s5 UtilitiesPanel | ToggleRow | Enabled | S | panels.utilitiesEnabled (panels/utilities) |
| p6/s5 UtilitiesPanel | ToggleRow | Keep awake | S | panels.utilitiesCardsKeepAwake (panels/utilities) |
| p6/s5 UtilitiesPanel | ToggleRow | Screen recorder | S | panels.utilitiesCardsRecorder (panels/utilities) |
| p6/s5 UtilitiesPanel | ToggleRow | Quick toggles | S | panels.utilitiesCardsQuickToggles (panels/utilities) |
| p6/s5 UtilitiesPanel | ToggleRow | Wi-Fi | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Bluetooth | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Microphone | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Settings | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Game mode | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Do not disturb | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | VPN | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Quick Share | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Wallpaper selector | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Pause video wallpaper | C | panels/utilities |
| p6/s5 UtilitiesPanel | ToggleRow | Pause PiP | C | panels/utilities |
| p6/s6 BarComponents | ListEditor | ListEditor | C | bar/components |
| p6/s6 BarComponents | DialogSelectButton | Add entry | C | bar/components |
| p6/s7 BarWorkspaces | StepperRow | Shown | D | bar.workspacesShown (bar/workspaces) |
| p6/s7 BarWorkspaces | ToggleRow | Active indicator | D | bar.activeIndicator (bar/workspaces) |
| p6/s7 BarWorkspaces | ToggleRow | Active trail | D | bar.activeTrail (bar/workspaces) |
| p6/s7 BarWorkspaces | ToggleRow | Occupied background | D | bar.occupiedBg (bar/workspaces) |
| p6/s7 BarWorkspaces | ToggleRow | Use material icons for indicators | S | bar.workspacesUseIcon (bar/workspaces) |
| p6/s7 BarWorkspaces | ToggleRow | Show windows | D | bar.showWindows (bar/workspaces) |
| p6/s7 BarWorkspaces | ToggleRow | Show unoccupied | D | bar.workspacesUnoccupied (bar/workspaces) |
| p6/s7 BarWorkspaces | ToggleRow | Windows on special workspaces | S | bar.workspacesShowWindowsOnSpecialWorkspaces (bar/workspaces) |
| p6/s7 BarWorkspaces | StepperRow | Max window icons | D | bar.maxWindowIcons (bar/workspaces) |
| p6/s8 BarActiveWindow | ToggleRow | Enable component | D | entry switch in bar/components |
| p6/s8 BarActiveWindow | ToggleRow | Compact | D | bar.windowCompact (bar/activewindow) |
| p6/s8 BarActiveWindow | ToggleRow | Inverted | D | bar.windowInverted (bar/activewindow) |
| p6/s8 BarActiveWindow | ToggleRow | Show on hover | D | bar.windowHover (bar/activewindow) |
| p6/s8 BarActiveWindow | ToggleRow | Popout on hover | S | bar.popoutsActiveWindow (bar/activewindow) |
| p6/s9 BarTray | ToggleRow | Background | D | bar.trayBackground (bar/tray) |
| p6/s9 BarTray | ToggleRow | Recolor icons | D | bar.trayRecolour (bar/tray) |
| p6/s9 BarTray | ToggleRow | Compact | D | bar.trayCompact (bar/tray) |
| p6/s9 BarTray | ToggleRow | Popout on hover | D | bar.trayPopout (bar/tray) |
| p6/s10 BarStatusIcons | ListEditor | ListEditor | C | bar/statusicons |
| p6/s10 BarStatusIcons | DialogSelectButton | Add entry | C | bar/statusicons |
| p6/s10 BarStatusIcons | ToggleRow | Popout on hover | D | bar.statusPopout (bar/statusicons) |
| p6/s11 BarClock | ToggleRow | Background | D | bar.clockBackground (bar/clock) |
| p6/s11 BarClock | ToggleRow | Show date | D | bar.clockDate (bar/clock) |
| p6/s11 BarClock | ToggleRow | Show icon | D | bar.clockIcon (bar/clock) |
| p6/s11 BarClock | ToggleRow | Show seconds | D | bar.clockSeconds (bar/clock) |
| p6/s12 BarDock | ToggleRow | Enable component | D | entry switch in bar/components |
| p6/s12 BarDock | ToggleRow | Monitor center | D | bar.dockCenter (bar/bardock) |
| p6/s12 BarDock | ToggleRow | Recolor icons | D | bar.dockRecolour (bar/bardock) |
| p6/s13 BarGithub | ToggleRow | Component background | D | bar.githubBackground (bar/github) |
| p6/s13 BarGithub | ToggleRow | Recolor icons | D | bar.githubRecolour (bar/github) |
| p6/s14 BarSpotify | ToggleRow | Background | D | bar.mediaBackground (bar/spotify) |
| p6/s14 BarSpotify | ToggleRow | Show visualizer | D | bar.mediaVisualiser (bar/spotify) |
| p6/s14 BarSpotify | ToggleRow | Track preview on workspaces | D | module switch on its card (Modules) |
| p6/s14 BarSpotify | ChipRow | Cover shape | D | bar.json extras:barMediaShape |
| p6/s14 BarSpotify | StepperRow | Max title length | D | bar.mediaMaxTitle (bar/spotify) |
| p6/s14 BarSpotify | ToggleRow | Inverted text direction | D | bar.mediaInverted (bar/spotify) |
| p6/s14 BarSpotify | ToggleRow | Auto-hide | D | bar.mediaAutoHide (bar/spotify) |
| p6/s14 BarSpotify | ToggleRow | Horizontal volume slider | D | bar.mediaHorizontalVolume (bar/spotify) |
| p6/s15 DockPanel | ToggleRow | Enabled | D | module switch on its card (Modules) |
| p6/s15 DockPanel | ToggleRow | Show on hover | D | dock.showOnHover |
| p6/s15 DockPanel | ToggleRow | Always visible | D | dock.pinned |
| p6/s15 DockPanel | ToggleRow | Show on empty workspaces | D | dock.showOnEmpty |
| p6/s15 DockPanel | StepperRow | Apps at full size | D | dock.maxSlots |
| p6/s15 DockPanel | StepperRow | Drag threshold | D | dock.dragThreshold |
| p6/s15 DockPanel | ChipRow | Icon pack | C | panels/dock |
| p6/s15 DockPanel | ChipRow | Variant | D | dock.iconVariant |
| p6/s15 DockPanel | ChipRow | Style | C | desktop/end4clock |
| p6/s15 DockPanel | ChipRow | Color | C | desktop/end4clock |
| p6/s15 DockPanel | ToggleRow | Fill the tile | D | dock.iconFill |
| p6/s15 DockPanel | ToggleRow | Use everywhere | D | dock.iconsEverywhere |
| p6/s15 DockPanel | DialogSelectButton | Pin an app | C | panels/dock |
| p6/s16 CheatsheetPanel | ToggleRow | Fit to screen | S | cheatsheet.cheatsheetFit |
| p6/s16 CheatsheetPanel | ToggleRow | Commands tab | S | cheatsheet.cheatsheetCommands |
| p6/s16 CheatsheetPanel | ToggleRow | %1 keybinds | C | panels/cheatsheet |
| p7/s0 AppsPage | NavRow | All apps | C | system/apps |
| p7/s2 AppInfo | ToggleRow | Favourite | C | system/apps/info |
| p7/s2 AppInfo | ToggleRow | Hidden | C | system/apps/info |
| p8/s0 StartupPage | DialogSelectButton | Add app | C | system/startup |
| p8/s0 StartupPage | TextFieldRow | Add command | C | system/startup |
| p8/s0 StartupPage | ToggleRow | Boot screen on first lock | S | settings.firstBootLock (system/startup) |
| p8/s0 StartupPage | ToggleRow | Modern sounds | S | settings.modernSounds (system/startup) |
| p8/s0 StartupPage | ToggleRow | Intro on first boot | S | settings.introEnabled (system/startup) |
| p8/s0 StartupPage | ToggleRow | Boot sounds | S | settings.introSound (system/startup) |
| p8/s0 StartupPage | RowButton | Watch the intro now | C | system/startup |
| p9/s0 HyprlandPage | NavRow | Variables | C | system/hyprland |
| p9/s0 HyprlandPage | NavRow | Keybinds | C | system/hyprland |
| p9/s0 HyprlandPage | NavRow | User configuration | C | system/hyprland |
| p10/s0 ServicesPage | NavRow | Notifications | C | system/services |
| p10/s0 ServicesPage | StepperRow | Media refresh | S | settings.mediaUpdateInterval (system/services) |
| p10/s0 ServicesPage | StepperRow | System stats refresh | C | system/services |
| p10/s0 ServicesPage | StepperRow | Wi-Fi rescan | C | system/services |
| p10/s0 ServicesPage | SelectRow | Lyrics backend | C | system/services |
| p10/s0 ServicesPage | SelectRow | Default player | C | system/services |
| p10/s0 ServicesPage | StepperRow | Volume step | C | system/services |
| p10/s0 ServicesPage | StepperRow | Brightness step | C | system/services |
| p10/s0 ServicesPage | StepperRow | Max volume | C | system/services |
| p10/s0 ServicesPage | NavRow | Game mode | C | system/services |
| p10/s0 ServicesPage | NavRow | Discord Rich Presence | C | system/services |
| p10/s0 ServicesPage | NavRow | Picture in Picture | C | system/services |
| p10/s0 ServicesPage | NavRow | Quick Share | C | system/services |
| p10/s0 ServicesPage | SelectRow | GPU | C | system/services |
| p10/s1 NotificationsPage | SelectRow | Show in fullscreen | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Expire automatically | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Open expanded | C | system/services/notifications |
| p10/s1 NotificationsPage | StepperRow | Default timeout | C | system/services/notifications |
| p10/s1 NotificationsPage | StepperRow | Group preview count | C | system/services/notifications |
| p10/s1 NotificationsPage | SelectRow | Show in fullscreen | C | system/services/notifications |
| p10/s1 NotificationsPage | StepperRow | Visible toasts | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Toast transparency | C | system/services/notifications |
| p10/s1 NotificationsPage | SliderRow | Base transparency | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Event reminders | C | system/services/notifications |
| p10/s1 NotificationsPage | StepperRow | Minutes before | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Notify at start | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Daily summary | C | system/services/notifications |
| p10/s1 NotificationsPage | TextFieldRow | Summary time | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Charging changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Game mode changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Do not disturb changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Audio output changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Audio input changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Caps lock changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Num lock changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Keyboard layout changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | VPN changes | C | system/services/notifications |
| p10/s1 NotificationsPage | ToggleRow | Now playing | C | system/services/notifications |
| p10/s2 GameModePage | ToggleRow | Enable automatically | C | system/services/gamemode |
| p10/s2 GameModePage | NavRow | Target windows | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable animations | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable blur | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable gaps and rounding | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable shadows | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable window transparency | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable shell transparency | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable toast notifications transparency | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable desktop lyrics | C | system/services/gamemode |
| p10/s2 GameModePage | ToggleRow | Disable visualizer | C | system/services/gamemode |
| p10/s4 ArpcPage | ToggleRow | Enable rich presence | S | discordrpc.arpcEnabled |
| p10/s4 ArpcPage | ToggleRow | Auto-detect Steam games | S | discordrpc.arpcSteamAutoDetect |
| p10/s4 ArpcPage | ToggleRow | Broadcast Eclipse info | S | discordrpc.arpcEclipseInfo |
| p10/s4 ArpcPage | ToggleRow | Enable manual override | S | discordrpc.arpcManualOverride |
| p10/s5 PipPage | SelectRow | Position | C | system/pip |
| p10/s5 PipPage | ToggleRow | Follow active focus | S | pip.pipFollowFocus |
| p10/s6 QuickSharePage | ToggleRow | Auto-start on launch | S | quickshare.quickShareAutoStart |
| p10/s6 QuickSharePage | ToggleRow | Enable Quick Share | C | devices/quickshare |
| p11/s0 DisplaysPage | RowButton | Identify displays | C | devices/displays |
| p11/s0 DisplaysPage | ToggleRow | Enabled | C | devices/displays |
| p11/s0 DisplaysPage | SelectRow | Resolution | C | devices/displays |
| p11/s0 DisplaysPage | SelectRow | Refresh rate | C | devices/displays |
| p11/s0 DisplaysPage | SelectRow | VRR (FreeSync / G-Sync) | C | devices/displays |
| p11/s0 DisplaysPage | SelectRow | Mirror | C | devices/displays |
| p11/s0 DisplaysPage | NavRow | Manage workspaces | C | devices/displays |
| p11/s1 WorkspacesPage | TextFieldRow | Workspace %1 name | C | devices/displays/workspaces |
| p11/s1 WorkspacesPage | RowButton | Swap workspaces between displays | C | devices/displays/workspaces |
| p11/s1 WorkspacesPage | RowButton | Add rule | C | devices/displays/workspaces |
| p11/s2 WorkspaceRulePage | StepperRow | Workspace number | C | devices/displays/rule |
| p11/s2 WorkspaceRulePage | SelectRow | Display | C | devices/displays/rule |
| p11/s2 WorkspaceRulePage | ToggleRow | Display default | C | devices/displays/rule |
| p11/s2 WorkspaceRulePage | ToggleRow | Always exists | C | devices/displays/rule |
| p11/s2 WorkspaceRulePage | TextFieldRow | Name | C | devices/displays/rule |
| p11/s2 WorkspaceRulePage | RowButton | Remove rule | C | devices/displays/rule |
| p12/s0 PluginsPage | ToggleRow | Bar icon | S | settings.pluginTailscale (system/plugins) |
| p12/s0 PluginsPage | RowButton | Admin console | C | system/plugins |
| p12/s0 PluginsPage | SelectRow | When opening the terminal | C | system/plugins |
| p12/s0 PluginsPage | ToggleRow | RGB on | C | system/plugins |
| p12/s0 PluginsPage | SliderRow | Brightness | C | system/plugins |
| p12/s0 PluginsPage | SliderRow | Saturation | C | system/plugins |
| p12/s0 PluginsPage | SelectRow | Effect | C | system/plugins |
| p12/s0 PluginsPage | SliderRow | Effect speed | C | system/plugins |
| p12/s0 PluginsPage | SelectRow | Effect color | C | system/plugins |
| p12/s0 PluginsPage | SliderRow | Hue | C | system/plugins |
| p12/s0 PluginsPage | TextFieldRow | Color code | C | system/plugins |
| p12/s0 PluginsPage | SelectRow | Strip colors | C | system/plugins |
| p12/s0 PluginsPage | SelectRow | Preset | C | system/plugins |
| p12/s0 PluginsPage | SliderRow | SliderRow | C | system/plugins |
| p12/s0 PluginsPage | TextFieldRow | Color codes | C | system/plugins |
| p12/s0 PluginsPage | SelectRow | Center ring | C | system/plugins |
| p12/s0 PluginsPage | RowButton | Swap sides | C | system/plugins |
| p12/s0 PluginsPage | RowButton | LED Editor | C | system/plugins |
| p12/s0 PluginsPage | RowButton | Fix RGB | C | system/plugins |
| p13/s0 GamePanelPage | ToggleRow | Game panel | C | system/gamepanel |
| p13/s0 GamePanelPage | ToggleRow | Controller Guide button | C | system/gamepanel |
| p13/s0 GamePanelPage | RowButton | painel-daemon | C | system/gamepanel |
| p13/s0 GamePanelPage | RowButton | Open the panel now | C | system/gamepanel |
| p13/s0 GamePanelPage | SliderRow | Dim the game | C | system/gamepanel |
| p13/s0 GamePanelPage | SliderRow | GIF size | C | system/gamepanel |
| p13/s0 GamePanelPage | InfoRow | Game now | C | system/gamepanel |
| p13/s0 GamePanelPage | ToggleRow | Automatic do not disturb | C | system/gamepanel |
| p13/s0 GamePanelPage | ToggleRow | Automatic clips (Vice) | C | system/gamepanel |
| p13/s0 GamePanelPage | ToggleRow | Stop Vice when the game closes | C | system/gamepanel |
| p13/s0 GamePanelPage | RowButton | Add the focused app now | C | system/gamepanel |
| p13/s0 GamePanelPage | RowButton | Reset positions | C | system/gamepanel |
| p14/s0 LanguageAndRegion | SelectRow | UI language | C | system/language |
| p14/s0 LanguageAndRegion | SelectRow | Region | C | system/language |
| p14/s0 LanguageAndRegion | ListEditor | ListEditor | C | system/language |
| p14/s0 LanguageAndRegion | DialogSelectButton | Add layout | C | system/language |
| p14/s0 LanguageAndRegion | SelectRow | Switch shortcut | C | system/language |
| p14/s0 LanguageAndRegion | RowButton | Current layout | C | system/language |
| p14/s0 LanguageAndRegion | ToggleRow | Automatic location | C | system/language |
| p14/s0 LanguageAndRegion | InfoRow | Current location | C | system/language |
| p14/s0 LanguageAndRegion | TextFieldRow | Search city | C | system/language |
| p14/s0 LanguageAndRegion | RowButton | RowButton | C | system/language |
| p14/s0 LanguageAndRegion | SelectRow | Temperature | C | system/language |
| p14/s0 LanguageAndRegion | SelectRow | System temperatures | C | system/language |
| p14/s0 LanguageAndRegion | SelectRow | Data sizes | C | system/language |
| p14/s0 LanguageAndRegion | SelectRow | Clock format | C | system/language |
| p15/s0 AboutPage | InfoRow | Hostname | C | system/about |
| p15/s0 AboutPage | InfoRow | Device | C | system/about |
| p15/s0 AboutPage | InfoRow | Distro | C | system/about |
| p15/s0 AboutPage | InfoRow | Kernel | C | system/about |
| p15/s0 AboutPage | InfoRow | Firmware | C | system/about |
| p15/s0 AboutPage | InfoRow | Shell | C | system/about |
| p15/s0 AboutPage | InfoRow | CLI | C | system/about |
| p15/s0 AboutPage | InfoRow | InfoRow | C | system/about |
| p15/s0 AboutPage | InfoRow | InfoRow | C | system/about |
| p15/s0 AboutPage | InfoRow | Loaded plugins | C | system/about |
| p16/s0 HomePage | NavRow | Clock | D | navigation: the target is a section or subpage now |
| p16/s0 HomePage | NavRow | Desktop lyrics | D | navigation: the target is a section or subpage now |
| p16/s0 HomePage | NavRow | Background visualiser | D | navigation: the target is a section or subpage now |
| p16/s0 HomePage | NavRow | Wallpaper to the beat | D | navigation: the target is a section or subpage now |
| p16/s0 HomePage | NavRow | Parallax | D | navigation: the target is a section or subpage now |
| p16/s0 HomePage | NavRow | Widgets | D | navigation: the target is a section or subpage now |

## Resultado

- 36 sections, 28 subpages, 551 controls reviewed: 127 S, 317 C, 107 D. Nothing removed without a destination.
- Checks: `tools/test-qml.sh` 925 files, 0 errors; `check-features.py` 0 errors; i18n 0 missing; `gen-settings-index.py` 999 texts.
- Live shell restarted; every route opened through `ipc call config open`, plus `ipc call nexus open` and `nexus openPage 6 7` (Bar › Workspaces): no QML errors in the log.
- Searches checked in the harness: vpn, keybind, atalho, resolução, volume, bluetooth, idioma, plugins. `tokens` gives nothing with developer mode off, as intended; not checked with it on.
- C++ plugin rebuilt (launcher action now runs `eclipse shell config open home`).
- Not tested: clicking through the live window, persistence of each setting type by hand (text and list types are new), the display ConfirmOverlay over the settings window, multi-monitor targets (one screen here).
