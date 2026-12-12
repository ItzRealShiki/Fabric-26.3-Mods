package de.leon.discordoverlay;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import net.fabricmc.loader.api.FabricLoader;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public final class DiscordOverlayConfig {
    private static final Gson GSON = new GsonBuilder().setPrettyPrinting().create();
    private static final Path FILE = FabricLoader.getInstance().getConfigDir().resolve("discordoverlay.json");

    public static Settings settings = new Settings();

    private DiscordOverlayConfig() {}

    public static synchronized void load() {
        try {
            if (Files.exists(FILE)) {
                Settings loaded = GSON.fromJson(Files.readString(FILE, StandardCharsets.UTF_8), Settings.class);
                if (loaded != null) settings = loaded;
            }
        } catch (Exception exception) {
            System.err.println("[DiscordOverlay] Could not load config: " + exception.getMessage());
            settings = new Settings();
        }
        normalize();
        save();
    }

    public static synchronized void save() {
        normalize();
        try {
            Files.createDirectories(FILE.getParent());
            Files.writeString(FILE, GSON.toJson(settings), StandardCharsets.UTF_8);
        } catch (IOException exception) {
            System.err.println("[DiscordOverlay] Could not save config: " + exception.getMessage());
        }
    }

    private static void normalize() {
        if (settings == null) settings = new Settings();
        if (settings.clientId == null) settings.clientId = "";
        settings.clientId = settings.clientId.trim();
        settings.maxUsers = Math.max(1, Math.min(10, settings.maxUsers));
    }

    public static final class Settings {
        public String clientId = "";
        public boolean overlayEnabled = true;
        public boolean showWhenNotInVoice = true;
        public boolean rightAligned = true;
        public int maxUsers = 6;
    }
}
