package de.leon.discordoverlay;

import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.WebSocket;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Base64;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletionStage;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

public final class DiscordRpcClient {
    private static final String RPC_ORIGIN = "https://localhost";
    private static final String REDIRECT_URI = "https://localhost/discord/callback";
    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(6))
            .build();
    private static final ExecutorService EXECUTOR = Executors.newSingleThreadExecutor(task -> {
        Thread thread = new Thread(task, "DiscordOverlay-RPC");
        thread.setDaemon(true);
        return thread;
    });
    private static final Map<String, String> PENDING = new ConcurrentHashMap<>();
    private static final Map<String, VoiceUser> USERS = new ConcurrentHashMap<>();
    private static final SecureRandom RANDOM = new SecureRandom();

    private static volatile WebSocket socket;
    private static volatile String status = "Not connected";
    private static volatile String applicationId = "";
    private static volatile String currentChannelId = "";
    private static volatile String currentChannelName = "";
    private static volatile String guildName = "";
    private static volatile String selfUserId = "";
    private static volatile String selfUserName = "";
    private static volatile boolean authenticated;
    private static volatile boolean selfMuted;
    private static volatile boolean selfDeafened;
    private static volatile String codeVerifier = "";

    private DiscordRpcClient() {}

    public static void connect(String clientId) {
        String id = clientId == null ? "" : clientId.trim();
        if (!id.matches("[0-9]{10,24}")) {
            status = "Enter a valid Discord Application ID";
            return;
        }
        status = "Connecting to Discord…";
        EXECUTOR.execute(() -> connectInternal(id));
    }

    public static void disconnect() {
        EXECUTOR.execute(DiscordRpcClient::disconnectInternal);
    }

    public static Snapshot snapshot() {
        List<VoiceUser> users = new ArrayList<>(USERS.values());
        users.sort(Comparator.comparing(VoiceUser::name, String.CASE_INSENSITIVE_ORDER));
        return new Snapshot(
                authenticated,
                status,
                selfUserName,
                currentChannelName,
                guildName,
                List.copyOf(users),
                selfMuted,
                selfDeafened
        );
    }

    private static void connectInternal(String id) {
        disconnectInternal();
        applicationId = id;
        status = "Looking for Discord desktop…";

        for (int port = 6463; port <= 6472; port++) {
            try {
                URI uri = URI.create("ws://127.0.0.1:" + port
                        + "/?v=1&client_id=" + id + "&encoding=json");
                WebSocket connectedSocket = HTTP.newWebSocketBuilder()
                        .connectTimeout(Duration.ofSeconds(2))
                        .header("Origin", RPC_ORIGIN)
                        .buildAsync(uri, new RpcListener())
                        .get(3, TimeUnit.SECONDS);
                socket = connectedSocket;
                status = "Discord found — authorizing…";
                return;
            } catch (Exception ignored) {
                // Discord tries ports sequentially; continue until its active local RPC port is found.
            }
        }

        status = "Discord desktop not found";
    }

    private static void disconnectInternal() {
        WebSocket oldSocket = socket;
        socket = null;
        authenticated = false;
        PENDING.clear();
        USERS.clear();
        currentChannelId = "";
        currentChannelName = "";
        guildName = "";
        selfUserId = "";
        selfUserName = "";
        selfMuted = false;
        selfDeafened = false;
        codeVerifier = "";
        if (oldSocket != null) {
            try {
                oldSocket.sendClose(WebSocket.NORMAL_CLOSURE, "Discord Overlay disconnected");
            } catch (Exception ignored) {
            }
        }
        status = "Not connected";
    }

    private static void beginAuthorization() {
        codeVerifier = createCodeVerifier();
        String challenge;
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(codeVerifier.getBytes(StandardCharsets.US_ASCII));
            challenge = Base64.getUrlEncoder().withoutPadding().encodeToString(digest);
        } catch (Exception exception) {
            status = "Could not prepare secure Discord authorization";
            return;
        }

        JsonObject args = new JsonObject();
        args.addProperty("client_id", applicationId);
        JsonArray scopes = new JsonArray();
        scopes.add("rpc");
        scopes.add("identify");
        args.add("scopes", scopes);
        args.addProperty("response_type", "code");
        args.addProperty("code_challenge", challenge);
        args.addProperty("code_challenge_method", "S256");
        args.addProperty("state", UUID.randomUUID().toString());
        sendCommand("AUTHORIZE", args, null, "authorize");
        status = "Approve the Discord authorization prompt";
    }

    private static String createCodeVerifier() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private static void exchangeAuthorizationCode(String code) {
        try {
            String body = form("client_id", applicationId)
                    + "&" + form("grant_type", "authorization_code")
                    + "&" + form("code", code)
                    + "&" + form("redirect_uri", REDIRECT_URI)
                    + "&" + form("code_verifier", codeVerifier);

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create("https://discord.com/api/oauth2/token"))
                    .timeout(Duration.ofSeconds(12))
                    .header("Content-Type", "application/x-www-form-urlencoded")
                    .POST(HttpRequest.BodyPublishers.ofString(body))
                    .build();

            HttpResponse<String> response = HTTP.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() < 200 || response.statusCode() >= 300) {
                status = "Discord authorization failed (HTTP " + response.statusCode() + ")";
                return;
            }

            JsonObject tokenData = JsonParser.parseString(response.body()).getAsJsonObject();
            String accessToken = string(tokenData, "access_token", "");
            if (accessToken.isBlank()) {
                status = "Discord did not return an access token";
                return;
            }

            JsonObject args = new JsonObject();
            args.addProperty("access_token", accessToken);
            sendCommand("AUTHENTICATE", args, null, "authenticate");
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
            status = "Discord authorization was interrupted";
        } catch (Exception exception) {
            status = "Discord authorization exchange failed";
        }
    }

    private static String form(String key, String value) {
        return URLEncoder.encode(key, StandardCharsets.UTF_8) + "="
                + URLEncoder.encode(value, StandardCharsets.UTF_8);
    }

    private static void sendCommand(String command, JsonObject args, String event, String purpose) {
        WebSocket current = socket;
        if (current == null) {
            status = "Discord connection closed";
            return;
        }

        String nonce = UUID.randomUUID().toString();
        JsonObject payload = new JsonObject();
        payload.addProperty("cmd", command);
        payload.addProperty("nonce", nonce);
        payload.add("args", args == null ? new JsonObject() : args);
        if (event != null) payload.addProperty("evt", event);
        if (purpose != null) PENDING.put(nonce, purpose);

        current.sendText(payload.toString(), true).exceptionally(error -> {
            PENDING.remove(nonce);
            status = "Discord RPC send failed";
            return null;
        });
    }

    private static void requestSelectedVoiceChannel() {
        sendCommand("GET_SELECTED_VOICE_CHANNEL", new JsonObject(), null, "selected_channel");
    }

    private static void subscribe(String event, JsonObject args) {
        sendCommand("SUBSCRIBE", args, event, null);
    }

    private static void subscribeToChannel(String channelId) {
        JsonObject channelArgs = new JsonObject();
        channelArgs.addProperty("channel_id", channelId);
        subscribe("VOICE_STATE_CREATE", channelArgs);
        subscribe("VOICE_STATE_UPDATE", channelArgs);
        subscribe("VOICE_STATE_DELETE", channelArgs);
        subscribe("SPEAKING_START", channelArgs);
        subscribe("SPEAKING_STOP", channelArgs);
    }

    private static void handleMessage(String message) {
        try {
            JsonObject payload = JsonParser.parseString(message).getAsJsonObject();
            String event = string(payload, "evt", "");
            JsonObject data = object(payload, "data");

            if ("READY".equals(event)) {
                beginAuthorization();
                return;
            }
            if ("ERROR".equals(event)) {
                String errorText = string(data, "message", "Discord RPC returned an error");
                status = "Discord: " + errorText;
            }

            if (payload.has("nonce")) {
                String nonce = string(payload, "nonce", "");
                String purpose = PENDING.remove(nonce);
                if (purpose != null) handleResponse(purpose, data);
            }

            switch (event) {
                case "VOICE_CHANNEL_SELECT" -> {
                    if (authenticated) requestSelectedVoiceChannel();
                }
                case "VOICE_SETTINGS_UPDATE" -> {
                    if (authenticated) {
                        sendCommand("GET_VOICE_SETTINGS", new JsonObject(), null, "voice_settings");
                    }
                }
                case "VOICE_STATE_CREATE", "VOICE_STATE_UPDATE" -> updateVoiceUser(data);
                case "VOICE_STATE_DELETE" -> removeVoiceUser(data);
                case "SPEAKING_START" -> setSpeaking(string(data, "user_id", ""), true);
                case "SPEAKING_STOP" -> setSpeaking(string(data, "user_id", ""), false);
                default -> {
                }
            }
        } catch (Exception exception) {
            status = "Received an unreadable Discord RPC message";
        }
    }

    private static void handleResponse(String purpose, JsonObject data) {
        switch (purpose) {
            case "authorize" -> {
                String code = string(data, "code", "");
                if (code.isBlank()) {
                    status = "Discord authorization did not return a code";
                    return;
                }
                status = "Completing Discord authorization…";
                EXECUTOR.execute(() -> exchangeAuthorizationCode(code));
            }
            case "authenticate" -> {
                authenticated = true;
                JsonObject user = object(data, "user");
                selfUserId = string(user, "id", "");
                selfUserName = string(user, "global_name", string(user, "username", ""));
                status = "Connected to Discord";
                subscribe("VOICE_CHANNEL_SELECT", new JsonObject());
                subscribe("VOICE_SETTINGS_UPDATE", new JsonObject());
                sendCommand("GET_VOICE_SETTINGS", new JsonObject(), null, "voice_settings");
                requestSelectedVoiceChannel();
            }
            case "selected_channel" -> handleSelectedChannel(data);
            case "channel" -> handleChannel(data);
            case "guild" -> guildName = string(data, "name", "");
            case "voice_settings" -> {
                selfMuted = bool(data, "mute", false);
                selfDeafened = bool(data, "deaf", false);
            }
            default -> {
            }
        }
    }

    private static void handleSelectedChannel(JsonObject data) {
        String channelId = string(data, "id", "");
        if (channelId.isBlank()) {
            currentChannelId = "";
            currentChannelName = "";
            guildName = "";
            USERS.clear();
            status = "Connected — not in a voice channel";
            return;
        }

        handleChannel(data);
        JsonObject args = new JsonObject();
        args.addProperty("channel_id", channelId);
        sendCommand("GET_CHANNEL", args, null, "channel");
    }

    private static void handleChannel(JsonObject data) {
        String channelId = string(data, "id", currentChannelId);
        if (channelId.isBlank()) return;

        if (!channelId.equals(currentChannelId)) {
            USERS.clear();
            currentChannelId = channelId;
            subscribeToChannel(channelId);
        }

        currentChannelName = string(data, "name", "Voice Channel");
        String guildId = string(data, "guild_id", "");
        if (!guildId.isBlank()) {
            JsonObject guildArgs = new JsonObject();
            guildArgs.addProperty("guild_id", guildId);
            sendCommand("GET_GUILD", guildArgs, null, "guild");
        }

        JsonElement voiceStates = data.get("voice_states");
        if (voiceStates != null && voiceStates.isJsonArray()) {
            USERS.clear();
            for (JsonElement element : voiceStates.getAsJsonArray()) {
                if (element != null && element.isJsonObject()) {
                    updateVoiceUser(element.getAsJsonObject());
                }
            }
        }
        status = "Connected — " + currentChannelName;
    }

    private static void updateVoiceUser(JsonObject data) {
        JsonObject user = object(data, "user");
        String id = string(user, "id", "");
        if (id.isBlank()) return;

        JsonObject voiceState = object(data, "voice_state");
        String name = string(data, "nick", "");
        if (name.isBlank()) name = string(user, "global_name", string(user, "username", "Discord user"));

        boolean muted = bool(voiceState, "mute", bool(data, "mute", false))
                || bool(voiceState, "self_mute", false);
        boolean deafened = bool(voiceState, "deaf", false)
                || bool(voiceState, "self_deaf", false);

        VoiceUser previous = USERS.get(id);
        boolean speaking = previous != null && previous.speaking();
        USERS.put(id, new VoiceUser(id, name, muted, deafened, speaking));

        if (id.equals(selfUserId)) {
            selfMuted = muted;
            selfDeafened = deafened;
        }
    }

    private static void removeVoiceUser(JsonObject data) {
        JsonObject user = object(data, "user");
        String id = string(user, "id", string(data, "user_id", ""));
        if (!id.isBlank()) USERS.remove(id);
    }

    private static void setSpeaking(String userId, boolean speaking) {
        if (userId.isBlank()) return;
        USERS.computeIfPresent(userId, (id, user) ->
                new VoiceUser(user.id(), user.name(), user.muted(), user.deafened(), speaking));
    }

    private static JsonObject object(JsonObject parent, String key) {
        if (parent == null || !parent.has(key) || !parent.get(key).isJsonObject()) return new JsonObject();
        return parent.getAsJsonObject(key);
    }

    private static String string(JsonObject parent, String key, String fallback) {
        if (parent == null || !parent.has(key) || parent.get(key).isJsonNull()) return fallback;
        try {
            return parent.get(key).getAsString();
        } catch (Exception ignored) {
            return fallback;
        }
    }

    private static boolean bool(JsonObject parent, String key, boolean fallback) {
        if (parent == null || !parent.has(key) || parent.get(key).isJsonNull()) return fallback;
        try {
            return parent.get(key).getAsBoolean();
        } catch (Exception ignored) {
            return fallback;
        }
    }

    public record VoiceUser(String id, String name, boolean muted, boolean deafened, boolean speaking) {}

    public record Snapshot(
            boolean connected,
            String status,
            String selfUserName,
            String channelName,
            String guildName,
            List<VoiceUser> users,
            boolean selfMuted,
            boolean selfDeafened
    ) {}

    private static final class RpcListener implements WebSocket.Listener {
        private final StringBuilder incoming = new StringBuilder();

        @Override
        public void onOpen(WebSocket webSocket) {
            socket = webSocket;
            webSocket.request(1);
            status = "Discord found — authorizing…";
            beginAuthorization();
        }

        @Override
        public CompletionStage<?> onText(WebSocket webSocket, CharSequence data, boolean last) {
            incoming.append(data);
            if (last) {
                String message = incoming.toString();
                incoming.setLength(0);
                handleMessage(message);
            }
            webSocket.request(1);
            return java.util.concurrent.CompletableFuture.completedFuture(null);
        }

        @Override
        public CompletionStage<?> onClose(WebSocket webSocket, int statusCode, String reason) {
            if (socket == webSocket) {
                socket = null;
                authenticated = false;
                USERS.clear();
                currentChannelId = "";
                currentChannelName = "";
                status = "Discord connection closed";
            }
            return java.util.concurrent.CompletableFuture.completedFuture(null);
        }

        @Override
        public void onError(WebSocket webSocket, Throwable error) {
            if (socket == webSocket) {
                socket = null;
                authenticated = false;
                status = "Discord RPC connection error";
            }
        }
    }
}
