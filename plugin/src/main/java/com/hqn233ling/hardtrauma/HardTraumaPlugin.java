package com.hqn233ling.hardtrauma;

import net.kyori.adventure.text.Component;
import net.kyori.adventure.text.format.NamedTextColor;
import org.bukkit.Bukkit;
import org.bukkit.command.PluginCommand;
import org.bukkit.entity.Player;
import org.bukkit.plugin.java.JavaPlugin;
import org.bukkit.scheduler.BukkitTask;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Consumer;
import java.util.stream.Stream;

/**
 * HardTrauma 插件入口。
 *
 * <p>做三件事：
 * <ol>
 *   <li>把 jar 里内置的数据包释放到世界的 {@code datapacks/hardtrauma}；</li>
 *   <li>确保它在启动后处于启用状态；</li>
 *   <li>异步检查 GitHub Releases，按配置下载新版本。</li>
 * </ol>
 *
 * <p>为什么数据包要内置：服务端只需装一个 jar，升级时不会出现「插件版本与数据包版本错配」。
 * jar 内的数据包由构建任务从仓库根目录生成（见 build.gradle.kts 的 embedDatapack）。
 */
public final class HardTraumaPlugin extends JavaPlugin {

    private PluginConfig settings;
    private DatapackService datapacks;
    private GitHubUpdater updater;
    private Path targetDir;
    private BukkitTask autoCheckTask;

    /** 已下载待应用的更新：key 为 "plugin" / "datapack"。 */
    private final Map<String, Path> staged = new ConcurrentHashMap<>();

    @Override
    public void onEnable() {
        saveDefaultConfig();
        settings = PluginConfig.load(getConfig());
        datapacks = new DatapackService(this);
        updater = new GitHubUpdater(this);

        // ── 1) 释放内置数据包 ──
        boolean freshInstall = false;
        try {
            targetDir = datapacks.resolveTarget(settings);
            freshInstall = !datapacks.hasPack(targetDir);
            DatapackService.InstallResult result =
                    datapacks.install(settings, getPluginMeta().getVersion(), false);
            if (result.changed()) {
                getLogger().info("已释放内置数据包 " + result.files() + " 个文件 → " + result.dir());
            } else {
                getLogger().info("内置数据包已是最新（" + result.version() + "），跳过释放");
            }
        } catch (Exception e) {
            getLogger().severe("释放内置数据包失败：" + e.getMessage());
            e.printStackTrace();
        }

        // ── 2) 启用 ──
        // 首次安装时数据包还没被服务端扫描过（启动扫描发生在插件 enable 之前），
        // 此时任何 enable 都会得到 "Unknown data pack"，所以只提示重启，不去试探。
        if (settings.autoEnable() && targetDir != null && datapacks.hasPack(targetDir)) {
            if (freshInstall) {
                getLogger().info("首次安装：数据包已就位，请重启服务端一次让服务端扫描并自动启用它");
            } else if (!datapacks.tryEnable()) {
                getLogger().warning("未能确认数据包已启用，可手工执行：datapack enable \"file/"
                        + DatapackService.PACK_NAME + "\"");
            }
        }

        // ── 3) 命令 ──
        PluginCommand command = getCommand("hardtrauma");
        if (command == null) {
            getLogger().warning("plugin.yml 里没有 hardtrauma 命令，命令不可用");
        } else {
            HardTraumaCommand executor = new HardTraumaCommand(this);
            command.setExecutor(executor);
            command.setTabCompleter(executor);
        }

        // ── 4) 更新检查 ──
        reloadStagedList();
        scheduleUpdateChecks();
    }

    @Override
    public void onDisable() {
        if (autoCheckTask != null) {
            autoCheckTask.cancel();
            autoCheckTask = null;
        }
        // 只有 SWAP 模式才在停服时尝试替换 jar；Windows 下运行中的 jar 通常换不动，失败会打日志
        if (settings != null && settings.mode() == PluginConfig.UpdateMode.SWAP) {
            Path jar = staged.get("plugin");
            if (jar != null && Files.isRegularFile(jar)) {
                updater.swapPluginJar(jar, datapacks.selfJar());
            }
        }
    }

    // ── 对外给命令用的访问器 ────────────────────────────────────────────────

    public PluginConfig settings() {
        return settings;
    }

    public DatapackService datapacks() {
        return datapacks;
    }

    public GitHubUpdater updater() {
        return updater;
    }

    public Path targetDir() {
        return targetDir;
    }

    public Map<String, Path> stagedFiles() {
        return staged;
    }

    // ── 启用状态查询 ────────────────────────────────────────────────────────

    /** @return null 表示服务端没有 DatapackManager，无法查询 */
    public Boolean isDatapackEnabled() {
        Object manager = datapackManager();
        if (manager == null) {
            return null;
        }
        try {
            Object pack = findPack(manager);
            if (pack == null) {
                return Boolean.FALSE;
            }
            return (boolean) pack.getClass().getMethod("isEnabled").invoke(pack);
        } catch (Exception e) {
            return Boolean.FALSE;
        }
    }

    /**
     * 在 DatapackManager 里找到我们的数据包。
     *
     * <p>不同版本对 id 的写法不一致（{@code file/hardtrauma} / {@code hardtrauma}），
     * 所以先按常见两种 id 查，查不到再遍历 getPacks() 按名字后缀匹配。
     */
    public Object findPack(Object manager) {
        for (String id : new String[]{"file/" + DatapackService.PACK_NAME, DatapackService.PACK_NAME}) {
            try {
                Object pack = manager.getClass().getMethod("getDatapack", String.class).invoke(manager, id);
                if (pack != null) {
                    return pack;
                }
            } catch (Exception ignored) {
                // 换下一个写法
            }
        }
        try {
            Object packs = manager.getClass().getMethod("getPacks").invoke(manager);
            if (packs instanceof Iterable<?> iterable) {
                for (Object pack : iterable) {
                    String name = String.valueOf(pack.getClass().getMethod("getName").invoke(pack));
                    if (name.equals(DatapackService.PACK_NAME) || name.endsWith("/" + DatapackService.PACK_NAME)) {
                        return pack;
                    }
                }
            }
        } catch (Exception ignored) {
            // 没有 getPacks 就到此为止
        }
        return null;
    }

    /** 反射拿 Paper 的 DatapackManager；界面/实现两处都试一遍，拿不到返回 null。 */
    private Object datapackManager() {
        Object server = Bukkit.getServer();
        for (Class<?> c : new Class<?>[]{server.getClass(), org.bukkit.Server.class}) {
            try {
                Object manager = c.getMethod("getDatapackManager").invoke(server);
                if (manager != null) {
                    return manager;
                }
            } catch (NoSuchMethodException ignored) {
                // 换下一个候选
            } catch (Exception e) {
                getLogger().warning("查询 DatapackManager 失败：" + e.getClass().getSimpleName());
            }
        }
        return null;
    }

    // ── 更新 ────────────────────────────────────────────────────────────────

    private void scheduleUpdateChecks() {
        if (!settings.updateEnabled()) {
            getLogger().info("更新检查已关闭（update.enabled=false）");
            return;
        }
        long firstDelay = settings.firstCheckSeconds() * 20L;
        Runnable check = () -> checkForUpdates(null);

        if (settings.intervalMinutes() <= 0) {
            autoCheckTask = Bukkit.getScheduler().runTaskLaterAsynchronously(this, check, firstDelay);
        } else {
            long period = settings.intervalMinutes() * 60L * 20L;
            autoCheckTask = Bukkit.getScheduler()
                    .runTaskTimerAsynchronously(this, check, firstDelay, period);
        }
    }

    /**
     * 检查更新；所有网络动作在异步线程，回调在主线程。
     *
     * @param callback 可为 null
     */
    public void checkForUpdates(Consumer<Optional<GitHubUpdater.Release>> callback) {
        updater.fetchLatest(settings).thenAccept(result -> updater.runOnMain(() -> {
            result.ifPresent(this::handleRelease);
            if (callback != null) {
                callback.accept(result);
            }
        }));
    }

    private void handleRelease(GitHubUpdater.Release release) {
        String current = getPluginMeta().getVersion();
        boolean newer = GitHubUpdater.isNewer(release.tag(), current);
        if (!newer) {
            getLogger().info("已是最新版本（当前 " + current + "，上游 " + release.tag() + "）");
            return;
        }
        getLogger().info("发现新版本 " + release.tag() + "（当前 " + current + "）：" + release.htmlUrl());
        broadcastToAdmins(Component.text("[HardTrauma] 发现新版本 " + release.tag()
                + "（当前 " + current + "），详见 " + release.htmlUrl(), NamedTextColor.YELLOW));

        if (settings.mode() == PluginConfig.UpdateMode.NOTIFY) {
            return;
        }
        release.findPluginAsset().ifPresent(asset -> {
            Path dest = getDataFolder().toPath().resolve("update").resolve(asset.name());
            getLogger().info("开始下载 " + asset.name() + "（" + asset.size() + " 字节）→ " + dest);
            updater.download(asset, dest).thenAccept(path -> updater.runOnMain(() -> {
                if (path == null) {
                    return;
                }
                staged.put("plugin", path);
                getLogger().info("已下载新版本到 " + path
                        + (settings.mode() == PluginConfig.UpdateMode.SWAP
                        ? "（停服时尝试替换插件 jar）"
                        : "（可手工替换，或 /hardtrauma update apply）"));
                broadcastToAdmins(Component.text("[HardTrauma] 新版本已下载到 update/："
                        + asset.name(), NamedTextColor.GREEN));
            }));
        });
    }

    /** 扫描 update/ 目录，找出历史下载的文件（插件重启后仍可应用）。 */
    private void reloadStagedList() {
        Path dir = getDataFolder().toPath().resolve("update");
        if (!Files.isDirectory(dir)) {
            return;
        }
        try (Stream<Path> stream = Files.list(dir)) {
            stream.filter(Files::isRegularFile).forEach(p -> {
                String name = p.getFileName().toString().toLowerCase(java.util.Locale.ROOT);
                if (name.endsWith(".jar")) {
                    staged.put("plugin", p);
                } else if (name.endsWith(".zip")) {
                    staged.put("datapack", p);
                }
            });
        } catch (IOException e) {
            getLogger().warning("扫描 update/ 目录失败：" + e.getMessage());
        }
    }

    private void broadcastToAdmins(Component message) {
        for (Player player : Bukkit.getOnlinePlayers()) {
            if (player.hasPermission("hardtrauma.admin")) {
                player.sendMessage(message);
            }
        }
    }
}
