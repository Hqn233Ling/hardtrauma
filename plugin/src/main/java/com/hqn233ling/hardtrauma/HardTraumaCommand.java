package com.hqn233ling.hardtrauma;

import net.kyori.adventure.text.Component;
import net.kyori.adventure.text.format.NamedTextColor;
import org.bukkit.command.Command;
import org.bukkit.command.CommandExecutor;
import org.bukkit.command.CommandSender;
import org.bukkit.command.TabCompleter;
import org.jetbrains.annotations.NotNull;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * {@code /hardtrauma}：查看状态、重装数据包、检查更新。
 *
 * <p>子命令：
 * <ul>
 *   <li>{@code status} —— 数据包目录、释放版本、文件数、是否启用</li>
 *   <li>{@code reload} —— 重新释放内置数据包并触发 minecraft:reload</li>
 *   <li>{@code update} —— 立即检查上游 release</li>
 *   <li>{@code update apply} —— 用已下载的文件替换数据包 / 尝试替换插件 jar</li>
 * </ul>
 */
public final class HardTraumaCommand implements CommandExecutor, TabCompleter {

    private final HardTraumaPlugin plugin;

    public HardTraumaCommand(HardTraumaPlugin plugin) {
        this.plugin = plugin;
    }

    @Override
    public boolean onCommand(@NotNull CommandSender sender, @NotNull Command command,
                             @NotNull String label, @NotNull String[] args) {
        if (args.length == 0) {
            info(sender, "用法：/" + label + " <status|reload|update>");
            return true;
        }
        switch (args[0].toLowerCase(Locale.ROOT)) {
            case "status" -> status(sender);
            case "reload" -> reload(sender);
            case "update" -> update(sender, args.length > 1 ? args[1].toLowerCase(Locale.ROOT) : "check");
            default -> info(sender, "未知子命令：" + args[0]);
        }
        return true;
    }

    // ── status ──────────────────────────────────────────────────────────────

    private void status(CommandSender sender) {
        DatapackService dp = plugin.datapacks();
        Path dir = plugin.targetDir();
        info(sender, "插件版本：" + plugin.getPluginMeta().getVersion()
                + "   数据包目录：" + dir);
        if (!Files.isDirectory(dir)) {
            warn(sender, "目录不存在（还没释放过内置数据包）");
            return;
        }
        String installed = dp.installedVersion(dir);
        int files = dp.installedFileCount(dir);
        info(sender, "已释放版本：" + (installed == null ? "未知（无标记文件）" : installed)
                + "   文件数：" + (files < 0 ? "未知" : String.valueOf(files))
                + "   pack.mcmeta：" + (dp.hasPack(dir) ? "有" : "缺失"));
        Boolean enabled = plugin.isDatapackEnabled();
        info(sender, "数据包启用状态：" + (enabled == null ? "无法查询（服务端无 DatapackManager）"
                : enabled ? "已启用" : "未启用"));
        plugin.updater().lastKnown().ifPresent(r ->
                info(sender, "最近一次上游 release：" + r.tag() + "（" + r.htmlUrl() + "）"));
    }

    // ── reload ──────────────────────────────────────────────────────────────

    private void reload(CommandSender sender) {
        info(sender, "重新释放内置数据包…");
        try {
            DatapackService.InstallResult result = plugin.datapacks().install(
                    plugin.settings(), plugin.getPluginMeta().getVersion(), true);
            info(sender, "已释放 " + result.files() + " 个文件到 " + result.dir());
        } catch (IOException e) {
            warn(sender, "释放失败：" + e.getMessage());
            plugin.getLogger().log(java.util.logging.Level.WARNING, "释放数据包失败", e);
            return;
        }
        if (plugin.settings().autoEnable()) {
            plugin.datapacks().tryEnable();
        }
        boolean ok = plugin.datapacks().reloadServer();
        if (ok) {
            info(sender, "已触发 minecraft:reload。若这是首次安装，建议重启服务端让注册表完整加载。");
        } else {
            warn(sender, "触发 reload 失败，请手工执行 /minecraft:reload");
        }
    }

    // ── update ──────────────────────────────────────────────────────────────

    private void update(CommandSender sender, String action) {
        switch (action) {
            case "check" -> {
                info(sender, "正在检查上游 release…");
                plugin.checkForUpdates(manual -> {
                    if (manual.isEmpty()) {
                        info(sender, "没有可用的 release（或检查失败，详见控制台）");
                        return;
                    }
                    String remote = manual.get().tag();
                    boolean newer = GitHubUpdater.isNewer(remote, plugin.getPluginMeta().getVersion());
                    info(sender, "上游最新：" + remote + (newer ? "（有更新）" : "（与当前一致或更旧）")
                            + "  " + manual.get().htmlUrl());
                    if (manual.get().findPluginAsset().isPresent()) {
                        info(sender, "附件：" + manual.get().findPluginAsset().get().name());
                    }
                });
            }
            case "apply" -> applyDownloaded(sender);
            default -> info(sender, "用法：/hardtrauma update [check|apply]");
        }
    }

    private void applyDownloaded(CommandSender sender) {
        Map<String, Path> staged = plugin.stagedFiles();
        if (staged.isEmpty()) {
            info(sender, "没有已下载的更新（先执行 /hardtrauma update 或者等自动检查）");
            return;
        }
        Path datapackZip = staged.get("datapack");
        if (datapackZip != null && Files.isRegularFile(datapackZip)) {
            try {
                int files = plugin.datapacks().installFromZip(datapackZip, plugin.settings(), plugin.getPluginMeta().getVersion());
                info(sender, "已用下载的数据包覆盖：" + files + " 个文件");
                plugin.datapacks().reloadServer();
            } catch (IOException e) {
                warn(sender, "安装下载的数据包失败：" + e.getMessage());
            }
        }
        Path jar = staged.get("plugin");
        if (jar != null && Files.isRegularFile(jar)) {
            boolean swapped = plugin.updater().swapPluginJar(jar, plugin.datapacks().selfJar());
            if (swapped) {
                warn(sender, "插件 jar 已替换，重启后生效");
            } else {
                info(sender, "插件 jar 未替换（运行中通常无法覆盖），新文件："
                        + jar.getFileName() + "，见插件目录 update/");
            }
        }
    }

    // ── 输出 ────────────────────────────────────────────────────────────────

    private static void info(CommandSender sender, String message) {
        sender.sendMessage(Component.text(message, NamedTextColor.GRAY));
    }

    private static void warn(CommandSender sender, String message) {
        sender.sendMessage(Component.text(message, NamedTextColor.YELLOW));
    }

    @Override
    public List<String> onTabComplete(@NotNull CommandSender sender, @NotNull Command command,
                                      @NotNull String alias, @NotNull String[] args) {
        if (args.length == 1) {
            return List.of("status", "reload", "update").stream()
                    .filter(s -> s.startsWith(args[0].toLowerCase(Locale.ROOT)))
                    .toList();
        }
        if (args.length == 2 && "update".equalsIgnoreCase(args[0])) {
            return List.of("check", "apply").stream()
                    .filter(s -> s.startsWith(args[1].toLowerCase(Locale.ROOT)))
                    .toList();
        }
        return List.of();
    }
}
