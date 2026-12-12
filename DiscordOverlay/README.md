# Discord Overlay

Client-side Fabric mod for Minecraft Java 26.3. It reads the current voice channel from the Discord desktop app through Discord's local RPC interface and renders a compact purple overlay in Minecraft.

## First milestone

- Right Shift opens the settings screen.
- Modern dark/violet voice HUD.
- Current Discord voice channel and participants.
- Speaking highlight, mute and deaf status.
- Discord connection status.
- Local config in `.minecraft/config/discordoverlay.json`.

## Discord application setup

Discord RPC requires an application ID and user authorization. The mod does not use a bot token or ask for your Discord password.

1. Create a Discord application in the Discord Developer Portal.
2. Copy its Application ID.
3. In the application's RPC settings, add `https://localhost` as an RPC Origin.
4. Add `https://localhost/discord/callback` as an OAuth2 Redirect URI.
5. In Minecraft, press Right Shift, paste the Application ID and press Connect.
6. Approve the Discord authorization prompt.

The application must be allowed to use RPC. While it is unapproved, Discord restricts RPC access to the application's approved testers. For personal testing, add the Discord account you use for testing to the application's tester list if Discord requires it.

The mod uses OAuth authorization-code flow with PKCE. It does not store the access token; authorization is requested again when you reconnect.

## Build

Requirements: Java 25, Gradle 9.8 or newer.

```bash
gradle --no-daemon clean build
```

The output JAR is in `build/libs/`.

## Notes

- Discord desktop must be running.
- The first build is a connection/HUD milestone. Voice channel membership is read-only; the mod does not move you between channels or change other users' audio settings.
- Discord may change or restrict its RPC API independently of Minecraft.
