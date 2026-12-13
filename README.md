# Kullanım

A tiny macOS menu bar app that always shows how much of your Claude plan you have used this week, so you don't hit the limit in the middle of something.

![Menu bar and panel](docs/preview.png)

- The ring and the number show the weekly limit for all models. Click it to see every limit (5-hour, weekly, per-model weekly) with its reset time.
- The ring turns orange at 70% and red at 90%, and fades when the last reading is more than 3 hours old.
- Works with any browser: you sign in to claude.ai once inside the app. Chrome users can use a small extension instead.
- One small native app (under 0.5 MB, no Electron), free and open source under the MIT license.

## Install

Paste this into Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/sahintekten/kullanim/main/install.sh | bash
```

Nothing else is needed: no Xcode, no Homebrew, no GitHub account. Works on Apple silicon and Intel Macs with macOS 13 or later. The installer downloads the ready-made app from the [latest release](https://github.com/sahintekten/kullanim/releases/latest), checks its SHA-256 against the value written in [install.sh](install.sh) and only then installs it to `~/Applications`. If you prefer to read the script before running it, open [install.sh](install.sh) first; it is short.

A window opens: sign in to claude.ai there once ("Continue with email" and the code works; Google blocks its own sign-in inside app windows, so use email even if your account is a Google one). From then on the reading refreshes every 3 minutes. You can open the window again any time: click the ring > **Connect to claude.ai…**

### Chrome instead of signing in

If you use Chrome, you can skip the sign-in window and let a small extension read the usage from the claude.ai session you already have:

1. Go to `chrome://extensions`
2. Turn on **Developer mode** (top right)
3. Click **Load unpacked** and choose the folder `~/Applications/Kullanim Chrome`

## Privacy and security

- **Talks only to claude.ai.** The app asks claude.ai for the same usage figures its own Settings > Usage page shows, with your signed-in session. There is no server of mine, no analytics, no telemetry, no update check. The sign-in window only opens claude.ai and anthropic.com pages; any other link opens in your normal browser.
- **Your session stays on your Mac.** The sign-in window is a plain claude.ai page inside the app; its cookies live only in the app's own web storage. **Disconnect claude.ai** in the menu deletes all of it, and so does the uninstaller.
- **The extension never shares your login.** It hands the app only the percentages, reset times and, for troubleshooting, the field names of claude.ai's reply (never values or cookies), through Chrome's native messaging; only that one extension is allowed to talk to the app.
- **What is stored:** the latest reading in `~/.claude/kullanim.json` and the last 30 status lines in `~/.claude/kullanim-tarayici.log` (limit names, field names and error messages), both readable only by your user.
- **Starts at login.** The installer turns this on so the ring is always there; switch it off in the menu (**Start at login**).
- **Verified download:** the installer refuses to install a file whose checksum does not match the one in `install.sh`, and does nothing if the download is cut off. The checksum guards the release file, not this repository itself; if you would rather not trust a prebuilt binary, build it yourself from this source (below).

The usage data claude.ai serves is not a documented API, so a change on their side can break the reading until the app is updated. Kullanım is an independent project and is not affiliated with Anthropic.

Found a security problem? Please see [SECURITY.md](SECURITY.md).

## Optional: Claude Code desktop

If you use Claude Code, the `mod` folder is a Claude Code mod that writes the same file from inside your sessions (it also works when no browser is open). To load it in every new session, add this to `~/.claude/settings.json`, pointing at where you keep the folder:

```json
"env": { "CLAUDE_CODE_PLUGIN_DIRS": "/path/to/kullanim/mod" }
```

## Build from source

```bash
git clone https://github.com/sahintekten/kullanim && cd kullanim && ./install.sh --from-source
```

This needs Apple's Command Line Tools (`xcode-select --install`). `./release.sh` builds the universal release zip.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/sahintekten/kullanim/main/uninstall.sh | bash
```

If you loaded the Chrome extension, also remove "Kullanım göstergesi" at `chrome://extensions`.

## Türkçe

Claude planının bu haftaki kullanımını menü çubuğunda sürekli gösteren küçük bir Mac uygulaması. Halka ve rakam tüm modellerin haftalık sınırıdır; tıklayınca 5 saatlik ve model bazlı sınırlar da sıfırlanma zamanlarıyla görünür. Ücretsiz ve açık kaynak.

Kurmak için Terminal'e yapıştır (Xcode ya da başka bir şey gerekmez; macOS 13 ve üstü, Apple silicon ve Intel):

```bash
curl -fsSL https://raw.githubusercontent.com/sahintekten/kullanim/main/install.sh | bash
```

Kurulumdan sonra açılan pencerede claude.ai'ye bir kez giriş yap (Google hesabıysa "Continue with email" ile e-postana gelen kodla gir). Okuma bundan sonra hangi tarayıcıyı kullanırsan kullan 3 dakikada bir yenilenir. Uygulama yalnız claude.ai ile konuşur; oturum yalnız bu Mac'te, uygulamanın içinde durur; menüdeki **claude.ai bağlantısını kes** ve kaldırma betiği onu siler. Uygulama açılışta kendiliğinden başlar, menüden kapatılabilir.

## License

[MIT](LICENSE)
