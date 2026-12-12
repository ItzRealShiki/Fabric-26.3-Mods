package de.leon.discordoverlay;

import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.components.EditBox;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.network.chat.Component;

public final class DiscordOverlayScreen extends Screen {
    private EditBox clientIdField;
    private String notice = "Connect to the Discord desktop app.";

    public DiscordOverlayScreen() {
        super(Component.literal("Discord Overlay"));
    }

    @Override
    protected void init() {
        clearWidgets();

        int panelX = width / 2 - 170;
        int panelY = height / 2 - 112;

        clientIdField = new EditBox(font, panelX + 16, panelY + 72, 306, 20,
                Component.literal("Discord Application ID"));
        clientIdField.setMaxLength(24);
        clientIdField.setValue(DiscordOverlayConfig.settings.clientId);
        addRenderableWidget(clientIdField);

        addRenderableWidget(Button.builder(Component.literal("CONNECT"), button -> connect())
                .bounds(panelX + 16, panelY + 104, 148, 20).build());
        addRenderableWidget(Button.builder(Component.literal("DISCONNECT"), button -> {
            DiscordRpcClient.disconnect();
            notice = "Disconnected from Discord.";
        }).bounds(panelX + 174, panelY + 104, 148, 20).build());

        addRenderableWidget(Button.builder(Component.literal("HUD: " +
                        (DiscordOverlayConfig.settings.overlayEnabled ? "ON" : "OFF")), button -> {
                    DiscordOverlayConfig.settings.overlayEnabled = !DiscordOverlayConfig.settings.overlayEnabled;
                    DiscordOverlayConfig.save();
                    rebuildWidgets();
                }).bounds(panelX + 16, panelY + 132, 148, 20).build());

        addRenderableWidget(Button.builder(Component.literal("POSITION: " +
                        (DiscordOverlayConfig.settings.rightAligned ? "RIGHT" : "LEFT")), button -> {
                    DiscordOverlayConfig.settings.rightAligned = !DiscordOverlayConfig.settings.rightAligned;
                    DiscordOverlayConfig.save();
                    rebuildWidgets();
                }).bounds(panelX + 174, panelY + 132, 148, 20).build());

        addRenderableWidget(Button.builder(Component.literal("SAVE & CLOSE"), button -> {
            saveClientId();
            onClose();
        }).bounds(panelX + 16, panelY + 164, 306, 20).build());
    }

    private void connect() {
        saveClientId();
        if (DiscordOverlayConfig.settings.clientId.isBlank()) {
            notice = "Enter your Discord Application ID first.";
            return;
        }
        DiscordRpcClient.connect(DiscordOverlayConfig.settings.clientId);
        notice = "Approve the Discord authorization prompt.";
    }

    private void saveClientId() {
        if (clientIdField != null) {
            DiscordOverlayConfig.settings.clientId = clientIdField.getValue().trim();
            DiscordOverlayConfig.save();
        }
    }

    @Override
    public void extractRenderState(GuiGraphicsExtractor graphics, int mouseX, int mouseY, float delta) {
        super.extractRenderState(graphics, mouseX, mouseY, delta);

        int panelX = width / 2 - 170;
        int panelY = height / 2 - 112;
        graphics.fill(panelX, panelY, panelX + 340, panelY + 202, 0xEE0D0B17);
        graphics.fill(panelX, panelY, panelX + 340, panelY + 3, 0xFFB18AFF);
        graphics.text(font, Component.literal("DISCORD OVERLAY"), panelX + 16, panelY + 16, 0xFFF4F0FF);
        graphics.text(font, Component.literal("VOICE HUD  /  FABRIC 26.3"), panelX + 16, panelY + 34, 0xFFB18AFF);
        graphics.text(font, Component.literal("Discord Application ID"), panelX + 16, panelY + 58, 0xFFBEB5D0);
        graphics.text(font, Component.literal("Status: " + DiscordRpcClient.snapshot().status()),
                panelX + 16, panelY + 191, 0xFFBEB5D0);
    }

    @Override
    public void render(net.minecraft.client.gui.GuiGraphicsExtractor graphics, int mouseX, int mouseY, float delta) {
        super.render(graphics, mouseX, mouseY, delta);
    }

    @Override
    public boolean isPauseScreen() {
        return false;
    }
}
