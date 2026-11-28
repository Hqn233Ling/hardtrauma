package com.hqn233ling.hardtrauma;

import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import org.bukkit.plugin.java.JavaPlugin;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.nio.file.StandardOpenOption;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.Executor;
import java.util.concurrent.atomic.AtomicReference;

/**
 * GitHub Releases 更新检查与下载。
 *
 * <p>只用公开 REST API（{@code /repos/{owner}/{repo}/releases/latest}），不需要 gh CLI。
 * 返回的 release 里按文件名挑两个附件：
 * <ul>
 *   <li>{@code *plugin*.jar} —— 插件本体（{@link #findPluginAsset}）</li>
 *   <li>{@code *datapack*.zip} —— 单独的数据包（{@link #findDatapackAsset}，默认不自动使用）</li>
 * </ul>
 *
 * <p>网络请求全部走异步：调用方拿到 {@link CompletableFuture} 后在主线程回调即可，
 * 绝不要在 onEnable 里同步等网络。
 */
public final class GitHubUpdater {

    private static final String API = "https://api.github.com/repos/%s/%s/releases/latest";

    private final JavaPlugin plugin;
    private final HttpClient http;
    private final Executor mainThread;
    private final AtomicReference<Release> lastKnown = new AtomicReference<>();

    public GitHubUpdater(JavaPlugin plugin) {
        this.plugin = plugin;
        this.http = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(10))
                .followRedirects(HttpClient.Redirect.NORMAL)
                .build();
        this.mainThread = task -> plugin.getServer().getScheduler().runTask(plugin, task);
    }

    /** release 附件。 */
    public record Asset(String name, String url, long size) {
    }

    /** 关心的 release 字段。 */
    public record Release(String tag, String name, String body, String htmlUrl, List<Asset> assets) {

        public Optional<Asset> findPluginAsset() {
            return assets.stream()
                    .filter(a -> a.name().toLowerCase(java.util.Locale.ROOT).endsWith(".jar"))
                    .filter(a -> a.name().toLowerCase(java.util.Locale.ROOT).contains("plugin"))
                    .findFirst()
                    .or(() -> assets.stream()
                            .filter(a -> a.name().toLowerCase(java.util.Locale.ROOT).endsWith(".jar"))
                            .findFirst());
        }

        public Optional<Asset> findDatapackAsset() {
            return assets.stream()
                    .filter(a -> a.name().toLowerCase(java.util.Locale.ROOT).endsWith(".zip"))
                    .filter(a -> a.name().toLowerCase(java.util.Locale.ROOT).contains("datapack"))
                    .findFirst();
        }
    }

    public Optional<Release> lastKnown() {
        return Optional.ofNullable(lastKnown.get());
    }

    // ── 检查 ────────────────────────────────────────────────────────────────

    public CompletableFuture<Optional<Release>> fetchLatest(PluginConfig cfg) {
        URI uri = URI.create(String.format(API, cfg.owner(), cfg.repo()));
        HttpRequest.Builder builder = HttpRequest.newBuilder(uri)
                .timeout(Duration.ofSeconds(30))
                .header("Accept", "application/vnd.github+json")
                .header("User-Agent", "HardTrauma/" + plugin.getPluginMeta().getVersion())
                .GET();
        if (cfg.token() != null && !cfg.token().isBlank()) {
            builder.header("Authorization", "Bearer " + cfg.token().trim());
        }
        return http.sendAsync(builder.build(), HttpResponse.BodyHandlers.ofString())
                .thenApply(resp -> {
                    if (resp.statusCode() == 404) {
                        plugin.getLogger().info("上游仓库暂无 release（" + cfg.owner() + "/" + cfg.repo() + "）");
                        return Optional.<Release>empty();
                    }
                    if (resp.statusCode() == 403) {
                        plugin.getLogger().warning("GitHub API 限流或拒绝访问（403）；可配置 update.token 提升额度");
                        return Optional.<Release>empty();
                    }
                    if (resp.statusCode() != 200) {
                        plugin.getLogger().warning("检查更新失败：HTTP " + resp.statusCode());
                        return Optional.<Release>empty();
                    }
                    Release release = parse(resp.body());
                    if (release != null) {
                        lastKnown.set(release);
                    }
                    return Optional.ofNullable(release);
                })
                .exceptionally(ex -> {
                    plugin.getLogger().warning("检查更新时出错：" + rootCause(ex));
                    return Optional.empty();
                });
    }

    private Release parse(String body) {
        try {
            JsonObject root = JsonParser.parseString(body).getAsJsonObject();
            String tag = optString(root, "tag_name");
            if (tag == null || tag.isBlank()) {
                return null;
            }
            List<Asset> assets = new ArrayList<>();
            JsonArray arr = root.has("assets") && root.get("assets").isJsonArray()
                    ? root.getAsJsonArray("assets")
                    : new JsonArray();
            for (JsonElement element : arr) {
                JsonObject a = element.getAsJsonObject();
                String name = optString(a, "name");
                String url = optString(a, "browser_download_url");
                long size = a.has("size") ? a.get("size").getAsLong() : -1L;
                if (name != null && url != null) {
                    assets.add(new Asset(name, url, size));
                }
            }
            return new Release(
                    tag,
                    optString(root, "name"),
                    optString(root, "body"),
                    optString(root, "html_url"),
                    List.copyOf(assets));
        } catch (RuntimeException e) {
            plugin.getLogger().warning("解析 release JSON 失败：" + rootCause(e));
            return null;
        }
    }

    private static String optString(JsonObject o, String key) {
        return o.has(key) && !o.get(key).isJsonNull() ? o.get(key).getAsString() : null;
    }

    // ── 版本比较 ────────────────────────────────────────────────────────────

    /**
     * 判断 remote 是否比 local 新。tag 允许带 {@code v} 前缀与后缀（如 {@code v0.2.0}、{@code 26.3-0.2.0}），
     * 只取其中的数字段逐个比较。
     */
    public static boolean isNewer(String remote, String local) {
        List<Integer> r = numbers(remote);
        List<Integer> l = numbers(local);
        int n = Math.max(r.size(), l.size());
        for (int i = 0; i < n; i++) {
            int rv = i < r.size() ? r.get(i) : 0;
            int lv = i < l.size() ? l.get(i) : 0;
            if (rv != lv) {
                return rv > lv;
            }
        }
        return false;
    }

    static List<Integer> numbers(String version) {
        List<Integer> out = new ArrayList<>();
        if (version == null) {
            return out;
        }
        for (String part : version.split("[^0-9]+")) {
            if (part.isEmpty()) {
                continue;
            }
            try {
                out.add(Integer.parseInt(part));
            } catch (NumberFormatException ignored) {
                // 超长数字段直接忽略，不影响主版本比较
            }
        }
        return out;
    }

    // ── 下载 ────────────────────────────────────────────────────────────────

    /** 把附件下载到 dest（自动建父目录）；返回写好的文件。 */
    public CompletableFuture<Path> download(Asset asset, Path dest) {
        try {
            Files.createDirectories(dest.getParent());
        } catch (IOException e) {
            return CompletableFuture.failedFuture(e);
        }
        HttpRequest request = HttpRequest.newBuilder(URI.create(asset.url()))
                .timeout(Duration.ofMinutes(5))
                .header("User-Agent", "HardTrauma")
                .GET()
                .build();
        return http.sendAsync(request, HttpResponse.BodyHandlers.ofByteArray())
                .thenApply(resp -> {
                    if (resp.statusCode() != 200) {
                        throw new IllegalStateException("下载失败：HTTP " + resp.statusCode());
                    }
                    try {
                        Files.write(dest, resp.body(),
                                StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING,
                                StandardOpenOption.WRITE);
                        return dest;
                    } catch (IOException e) {
                        throw new IllegalStateException(e);
                    }
                })
                .exceptionally(ex -> {
                    plugin.getLogger().warning("下载 " + asset.name() + " 失败：" + rootCause(ex));
                    return null;
                });
    }

    /**
     * 用已下载的 jar 替换当前插件文件。
     *
     * <p>只在停服阶段调用才有成功希望：Windows 上运行中的 jar 被 JVM 占用，替换会失败并留下日志说明，
     * 这种情形下让管理员手工替换即可（插件已经把新文件放在 update/ 下）。
     */
    public boolean swapPluginJar(Path staged, Path selfJar) {
        if (!Files.isRegularFile(staged)) {
            return false;
        }
        if (Files.isDirectory(selfJar)) {
            plugin.getLogger().warning("当前以解压目录运行，跳过自动替换：" + selfJar);
            return false;
        }
        try {
            Files.copy(staged, selfJar, StandardCopyOption.REPLACE_EXISTING);
            plugin.getLogger().info("插件 jar 已替换为 " + staged.getFileName() + "，下次启动生效");
            return true;
        } catch (IOException e) {
            plugin.getLogger().warning("自动替换插件 jar 失败（" + e.getMessage() + "）；"
                    + "新文件已就位，请停服后手工替换：" + staged);
            return false;
        }
    }

    /** 把回调切到主线程执行。 */
    public void runOnMain(Runnable task) {
        mainThread.execute(task);
    }

    private static String rootCause(Throwable t) {
        Throwable c = t;
        while (c.getCause() != null && c.getCause() != c) {
            c = c.getCause();
        }
        return c.getClass().getSimpleName() + (c.getMessage() == null ? "" : ": " + c.getMessage());
    }
}
