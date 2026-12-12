package de.leon.discordoverlay;

import com.mojang.blaze3d.platform.InputConstants;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keymapping.v1.KeyMappingHelper;
import net.minecraft.client.KeyMapping;
import net.minecraft.client.Minecraft;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;

public final class DiscordOverlayClient implements ClientModInitializer {
    private static final KeyMapping.Category CATEGORY =
            KeyMapping.Category.register(Identifier.fromNamespaceAndPath("discordoverlay", "general"));

    private static KeyMapping openMenuKey;

    @Override
    public void onInitializeClient() {
        DiscordOverlayConfig.load();

        openMenuKey = KeyMappingHelper.registerKeyMapping(new KeyMapping(
                "key.discordoverlay.open_menu",
                InputConstants.Type.KEYBOARD,
                InputConstants.KEY_RIGHT_SHIFT,
                CATEGORY
        ));

        DiscordOverlayHud.register();

        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            while (openMenuKey.consumeClick()) {
                if (client.player != null) {
                    client.gui.setScreen(new DiscordOverlayScreen());
                }
            }
        });

        if (!DiscordOverlayConfig.settings.clientId.isBlank()) {
            DiscordRpcClient.connect(DiscordOverlayConfig.settings.clientId);
        }
    }

    public static void message(String text) {
        Minecraft client = Minecraft.getInstance();
        if (client.player != null) {
            client.player.sendSystemMessage(Component.literal("[Discord Overlay] " + text));
        }
    }
}
