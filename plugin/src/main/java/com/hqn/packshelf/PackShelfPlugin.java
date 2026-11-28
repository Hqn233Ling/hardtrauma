package com.hqn.packshelf;

import net.kyori.adventure.text.Component;
import net.kyori.adventure.text.format.NamedTextColor;
import org.bukkit.Bukkit;
import org.bukkit.command.PluginCommand;
import org.bukkit.plugin.java.JavaPlugin;
import org.bukkit.scheduler.BukkitTask;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicReference;
import java.util.function.Consumer;
import java.util.stream.Stream;

/**
 * PackShelf 入口。
 *
 * <p>两件事：
 * <ol>
 *   <li><b>内置数据包</b>——jar 里带着 hardtrauma 数据包，启动时释放到
 *       {@code <存档>/datapacks/hardtrauma}；</li>
 *   <li><b>第三方数据包</b>——从 GitHub 抓取（{@code pack fetch}），
 *       再由人工第二步启用（{@code pack enable}）。</li>
 * </ol>
 *
 * <p>启用策略受注册表限制：含 {@code dialog}/{@code enchantment} 等目录的包在
 * {@code /reload} 后不生效，只能完整重启——这一判定由 {@link PackInstaller#detectRestart} 给出。
 */
public final class PackShelfPlugin extends JavaPlugin {

    private PluginConfig settings;
    private PackInstaller installer;
    private GitHubSource github;
    private GitHubUpdater updater;
    private BukkitTask autoCheckTask;
    private final AtomicReference<Path> stagedPluginJar = new AtomicReference<>();

    @Override
    public void onEnable() {
        saveDefaultConfig();
        settings = PluginConfig.load(getConfig());
        installer = new PackInstaller(this, settings);
        github = new GitHubSource(this);
        updater = new GitHubUpdater(this);

        if (settings.bundled().enabled()) {
            installBundledAtStartup();
        } else {
            getLogger().info("内置数据包已禁用（bundled.enabled=false）");
        }

        PluginCommand command = getCommand("packshelf");
        if (command == null) {
            getLogger().warning("plugin.yml 里没有 packshelf 命令");
        } else {
            PackShelfCommand executor = new PackShelfCommand(this);
            command.setExecutor(executor);
            command.setTabCompleter(executor);
        }

        scanStagedPluginJar();
        scheduleUpdateChecks();
    }

    private void installBundledAtStartup() {
        String version = getPluginMeta().getVersion();
        String id = settings.bundled().id();
        boolean freshInstall;
        try {
            freshInstall = !Files.isRegularFile(installer.targetDir(id).resolve("pack.mcmeta"));
            PackInstaller.InstallResult result = installer.installBundled(version, false);
            if (result.changed()) {
                getLogger().info("已释放内置数据包 " + id + "：" + result.files()
                        + " 个文件 → " + result.dir() + "（hash " + result.sha256().substring(0, 12) + "）");
                if (result.needsRestart()) {
                    getLogger().info("该包含 " + String.join("/", result.restartReasons())
                            + " 等注册表：本次启动不会生效，请再重启一次服务端");
                }
            } else {
                getLogger().info("内置数据包已是最新（" + version + "），跳过释放");
            }
            // 首次释放时服务端已扫描过 datapacks 目录，此刻 enable 必然 Unknown data pack
            if (freshInstall) {
                getLogger().info("首次安装：数据包已就位，请重启服务端一次让服务端扫描并自动启用它");
            } else if (!result.needsRestart()) {
                installer.tryEnableDatapack(id);
            }
        } catch (IOException e) {
            getLogger().log(java.util.logging.Level.SEVERE, "释放内置数据包失败", e);
        }
    }

    @Override
    public void onDisable() {
        if (autoCheckTask != null) {
            autoCheckTask.cancel();
            autoCheckTask = null;
        }
        Path jar = stagedPluginJar.get();
        if (jar != null && settings != null && settings.update().mode() == PluginConfig.Update.Mode.SWAP) {
            updater.swapPluginJar(jar, installer.selfJar());
        }
    }

    // ── 对外 ────────────────────────────────────────────────────────────────

    public PluginConfig settings() {
        return settings;
    }

    public PackInstaller installer() {
        return installer;
    }

    public GitHubSource github() {
        return github;
    }

    public GitHubUpdater updater() {
        return updater;
    }

    public Path stagedPluginJar() {
        return stagedPluginJar.get();
    }

    public void runOnMainThread(Runnable task) {
        if (Bukkit.isPrimaryThread()) {
            task.run();
        } else {
            getServer().getScheduler().runTask(this, task);
        }
    }

    // ── 插件自身更新 ────────────────────────────────────────────────────────

    private void scheduleUpdateChecks() {
        PluginConfig.Update cfg = settings.update();
        if (!cfg.enabled()) {
            getLogger().info("插件更新检查已关闭（update.enabled=false）");
            return;
        }
        long firstDelay = cfg.firstCheckSeconds() * 20L;
        Runnable check = () -> checkForUpdates(null);
        if (cfg.intervalMinutes() <= 0) {
            autoCheckTask = Bukkit.getScheduler().runTaskLaterAsynchronously(this, check, firstDelay);
        } else {
            autoCheckTask = Bukkit.getScheduler().runTaskTimerAsynchronously(this, check,
                    firstDelay, cfg.intervalMinutes() * 60L * 20L);
        }
    }

    public void checkForUpdates(Consumer<Optional<GitHubUpdater.Release>> callback) {
        updater.fetchLatest(settings.update()).thenAccept(result -> runOnMainThread(() -> {
            result.ifPresent(this::handleRelease);
            if (callback != null) {
                callback.accept(result);
            }
        }));
    }

    private void handleRelease(GitHubUpdater.Release release) {
        String current = getPluginMeta().getVersion();
        if (!GitHubUpdater.isNewer(release.tag(), current)) {
            getLogger().info("已是最新版本（当前 " + current + "，上游 " + release.tag() + "）");
            return;
        }
        getLogger().info("发现新版本 " + release.tag() + "（当前 " + current + "）：" + release.htmlUrl());
        broadcastToAdmins(Component.text("[PackShelf] 发现新版本 " + release.tag()
                + "（当前 " + current + "）：" + release.htmlUrl(), NamedTextColor.YELLOW));

        if (settings.update().mode() == PluginConfig.Update.Mode.NOTIFY) {
            return;
        }
        release.findPluginAsset().ifPresent(asset -> {
            Path dest = getDataFolder().toPath().resolve("update").resolve(asset.name());
            getLogger().info("下载 " + asset.name() + " → " + dest);
            updater.download(asset, dest).thenAccept(path -> runOnMainThread(() -> {
                if (path == null) {
                    return;
                }
                stagedPluginJar.set(path);
                getLogger().info("新版本已下载：" + path
                        + (settings.update().mode() == PluginConfig.Update.Mode.SWAP
                        ? "（停服时尝试替换 jar）" : "（/packshelf update apply 或手工替换）"));
            }));
        });
    }

    private void scanStagedPluginJar() {
        Path dir = getDataFolder().toPath().resolve("update");
        if (!Files.isDirectory(dir)) {
            return;
        }
        try (Stream<Path> stream = Files.list(dir)) {
            stream.filter(Files::isRegularFile)
                    .filter(p -> p.getFileName().toString().toLowerCase(java.util.Locale.ROOT).endsWith(".jar"))
                    .findFirst()
                    .ifPresent(stagedPluginJar::set);
        } catch (IOException e) {
            getLogger().warning("扫描 update/ 失败：" + e.getMessage());
        }
    }

    private void broadcastToAdmins(Component message) {
        Bukkit.getOnlinePlayers().stream()
                .filter(p -> p.hasPermission("packshelf.admin"))
                .forEach(p -> p.sendMessage(message));
    }
}
