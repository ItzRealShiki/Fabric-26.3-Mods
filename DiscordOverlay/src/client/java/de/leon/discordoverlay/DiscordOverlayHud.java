package de.leon.discordoverlay;

import net.fabricmc.fabric.api.client.rendering.v1.hud.HudElementRegistry;
import net.minecraft.client.Minecraft;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;

import java.util.List;

public final class DiscordOverlayHud {
    private static final int BACKGROUND = 0xD90D0B17;
    private static final int PANEL = 0xE8171424;
    private static final int ACCENT = 0xFFB18AFF;
    private static final int TEXT = 0xFFF4F0FF;
    private static final int MUTED = 0xFFFF858F;
    private static final int SOFT = 0xFFBEB5D0;

    private DiscordOverlayHud() {}

    public static void register() {
        HudElementRegistry.addLast(
                Identifier.fromNamespaceAndPath("discordoverlay", "voice_overlay"),
                (graphics, delta) -> render(graphics)
        );
    }

    private static void render(net.minecraft.client.gui.GuiGraphicsExtractor graphics) {
        DiscordOverlayConfig.Settings settings = DiscordOverlayConfig.settings;
        if (!settings.overlayEnabled) return;

        Minecraft client = Minecraft.getInstance();
        if (client.player == null || client.gui.hud.isHidden()) return;

        DiscordRpcClient.Snapshot snapshot = DiscordRpcClient.snapshot();
        if (!snapshot.connected() && !settings.showWhenNotInVoice) return;

        List<DiscordRpcClient.VoiceUser> users = snapshot.users();
        int visibleUsers = Math.min(settings.maxUsers, users.size());
        int cardWidth = 184;
        int headerHeight = 34;
        int rowHeight = 15;
        int cardHeight = headerHeight + Math.max(1, visibleUsers) * rowHeight + 9;
        int screenWidth = graphics.guiWidth();
        int x = settings.rightAligned ? screenWidth - cardWidth - 12 : 12;
        int y = 16;

        graphics.fill(x, y, x + cardWidth, y + cardHeight, BACKGROUND);
        graphics.fill(x, y, x + 3, y + cardHeight, ACCENT);
        graphics.fill(x + 4, y + 4, x + cardWidth - 4, y + headerHeight, PANEL);

        graphics.text(client.font, Component.literal("DISCORD  /  VOICE"), x + 12, y + 9, ACCENT);
        String channel = snapshot.channelName().isBlank()
                ? (snapshot.connected() ? "Not in a voice channel" : "Not connected")
                : snapshot.channelName();
        graphics.text(client.font, Component.literal(trim(channel, 24)), x + 12, y + 21, SOFT);

        int lineY = y + headerHeight + 3;
        if (users.isEmpty()) {
            String hint = snapshot.connected() ? "Waiting for voice activity" : snapshot.status();
            graphics.text(client.font, Component.literal(trim(hint, 25)), x + 12, lineY + 2, SOFT);
            return;
        }

        for (int i = 0; i < visibleUsers; i++) {
            DiscordRpcClient.VoiceUser user = users.get(i);
            int rowY = lineY + i * rowHeight;
            if (user.speaking()) {
                graphics.fill(x + 7, rowY - 1, x + cardWidth - 7, rowY + rowHeight - 1, 0x663B2857);
            }

            String initial = user.name().isBlank() ? "?" : user.name().substring(0, 1).toUpperCase();
            graphics.fill(x + 10, rowY + 1, x + 21, rowY + 12, user.speaking() ? ACCENT : 0xFF51456A);
            graphics.centeredText(client.font, Component.literal(initial), x + 15, rowY + 3, 0xFFFFFFFF);

            String prefix = user.speaking() ? "● " : "  ";
            graphics.text(client.font, Component.literal(prefix + trim(user.name(), 15)),
                    x + 27, rowY + 2, user.speaking() ? ACCENT : TEXT);

            String state = user.deafened() ? "DEAF" : user.muted() ? "MUTED" : "";
            if (!state.isEmpty()) {
                int stateWidth = client.font.width(state);
                graphics.text(client.font, Component.literal(state), x + cardWidth - stateWidth - 11,
                        rowY + 2, MUTED);
            }
        }

        if (users.size() > visibleUsers) {
            String more = "+" + (users.size() - visibleUsers) + " more";
            graphics.text(client.font, Component.literal(more), x + 12,
                    y + cardHeight - 12, SOFT);
        }
    }

    private static String trim(String value, int maxLength) {
        if (value == null) return "";
        if (value.length() <= maxLength) return value;
        return value.substring(0, Math.max(1, maxLength - 1)) + "…";
    }
}
