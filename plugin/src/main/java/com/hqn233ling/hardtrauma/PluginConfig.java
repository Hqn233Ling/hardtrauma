package com.hqn233ling.hardtrauma;

import org.bukkit.configuration.file.FileConfiguration;

/**
 * 插件配置快照（启动时读一次；{@code /hardtrauma reload} 会重新读）。
 *
 * 有意保持成不可变记录：配置读完之后逻辑里到处传它，避免中途被改。
 */
public record PluginConfig(
        String world,
        boolean reinstallOnStart,
        boolean clean,
        boolean autoEnable,
        boolean updateEnabled,
        String owner,
        String repo,
        int firstCheckSeconds,
        long intervalMinutes,
        UpdateMode mode,
        boolean datapackFromRelease,
        String token) {

    public enum UpdateMode {
        /** 只提示。 */
        NOTIFY,
        /** 下载到插件目录并提示。 */
        DOWNLOAD,
        /** 下载并在停服时尝试替换插件 jar。 */
        SWAP;

        static UpdateMode parse(String raw) {
            if (raw == null) {
                return DOWNLOAD;
            }
            return switch (raw.trim().toLowerCase(java.util.Locale.ROOT)) {
                case "notify" -> NOTIFY;
                case "swap", "download-and-swap" -> SWAP;
                case "download" -> DOWNLOAD;
                default -> DOWNLOAD;
            };
        }
    }

    public static PluginConfig load(FileConfiguration c) {
        return new PluginConfig(
                c.getString("datapack.world", "auto"),
                c.getBoolean("datapack.reinstall-on-start", false),
                c.getBoolean("datapack.clean", true),
                c.getBoolean("datapack.auto-enable", true),
                c.getBoolean("update.enabled", true),
                c.getString("update.owner", "Hqn233Ling"),
                c.getString("update.repo", "hardtrauma"),
                Math.max(5, c.getInt("update.first-check-seconds", 30)),
                Math.max(0L, c.getLong("update.interval-minutes", 360L)),
                UpdateMode.parse(c.getString("update.mode", "download")),
                c.getBoolean("update.datapack-from-release", false),
                c.getString("update.token", ""));
    }
}
