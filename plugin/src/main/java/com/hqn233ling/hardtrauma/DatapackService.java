package com.hqn233ling.hardtrauma;

import org.bukkit.Bukkit;
import org.bukkit.World;
import org.bukkit.plugin.java.JavaPlugin;

import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.nio.file.FileVisitResult;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.SimpleFileVisitor;
import java.nio.file.StandardCopyOption;
import java.nio.file.attribute.BasicFileAttributes;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Enumeration;
import java.util.List;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;
import java.util.stream.Stream;

/**
 * 内置数据包的释放与启用。
 *
 * <p>jar 内的资源以 {@code datapack/} 为前缀（构建时由仓库根目录的 pack.mcmeta + data/ 生成），
 * 这里把它整棵释放成 {@code <world>/datapacks/hardtrauma/}。
 *
 * <p>为什么必须释放成独立目录而不是让插件直接读 jar 里的 JSON：数据包的注册表（damage_type、
 * advancement 等）由服务端在加载世界时扫描磁盘目录，命令与进度都按「文件在 datapacks 下」解析。
 */
public final class DatapackService {

    /** 释放到 datapacks 下的目录名，同时是数据包的文件名标识（file/hardtrauma）。 */
    public static final String PACK_NAME = "hardtrauma";

    private static final String RESOURCE_PREFIX = "datapack/";
    private static final String MARKER = ".hardtrauma-install";

    private final JavaPlugin plugin;

    public DatapackService(JavaPlugin plugin) {
        this.plugin = plugin;
    }

    /** 释放结果；changed=false 表示版本一致、跳过了释放。 */
    public record InstallResult(boolean changed, int files, String version, Path dir) {
    }

    // ── 路径 ────────────────────────────────────────────────────────────────

    /** 解析目标目录；配置里的 world 为 auto 时取第一个世界。 */
    public Path resolveTarget(PluginConfig cfg) {
        String wanted = cfg.world() == null ? "auto" : cfg.world().trim();
        World world = null;
        if (!wanted.isEmpty() && !"auto".equalsIgnoreCase(wanted)) {
            world = Bukkit.getWorld(wanted);
            if (world == null) {
                plugin.getLogger().warning("配置里的世界不存在：" + wanted + "，回退到主世界");
            }
        }
        if (world == null) {
            List<World> worlds = Bukkit.getWorlds();
            if (worlds.isEmpty()) {
                throw new IllegalStateException("服务器还没有加载任何世界，无法确定 datapacks 目录");
            }
            world = worlds.get(0);
        }
        Path levelRoot = findLevelRoot(world.getWorldFolder().toPath().toAbsolutePath().normalize());
        return levelRoot.resolve("datapacks").resolve(PACK_NAME);
    }

    /**
     * 找存档根目录（含 level.dat 的那一层）。
     *
     * <p>不能直接用 {@code World#getWorldFolder()}：26.x 起主世界的世界目录指向
     * {@code <level>/dimensions/minecraft/overworld}，而 datapacks 必须放在**存档根**下才生效。
     * 逐级上溯到有 level.dat 的那一层，跨版本都成立。
     */
    static Path findLevelRoot(Path start) {
        Path p = start;
        for (int depth = 0; depth < 4 && p != null; depth++) {
            if (Files.isRegularFile(p.resolve("level.dat"))) {
                return p;
            }
            p = p.getParent();
        }
        return start;
    }

    public String installedVersion(Path dir) {
        Path marker = dir.resolve(MARKER);
        if (!Files.isRegularFile(marker)) {
            return null;
        }
        try (Stream<String> lines = Files.lines(marker)) {
            return lines.filter(l -> l.startsWith("version="))
                    .map(l -> l.substring("version=".length()).trim())
                    .findFirst()
                    .orElse(null);
        } catch (IOException e) {
            return null;
        }
    }

    public int installedFileCount(Path dir) {
        Path marker = dir.resolve(MARKER);
        if (!Files.isRegularFile(marker)) {
            return -1;
        }
        try (Stream<String> lines = Files.lines(marker)) {
            return lines.filter(l -> l.startsWith("files="))
                    .map(l -> l.substring("files=".length()).trim())
                    .findFirst()
                    .map(Integer::parseInt)
                    .orElse(-1);
        } catch (IOException | NumberFormatException e) {
            return -1;
        }
    }

    public boolean hasPack(Path dir) {
        return Files.isRegularFile(dir.resolve("pack.mcmeta"));
    }

    // ── 释放 ────────────────────────────────────────────────────────────────

    /**
     * 把内置数据包释放到目标目录。
     *
     * @param force true = 无论版本是否变化都重写
     */
    public InstallResult install(PluginConfig cfg, String version, boolean force) throws IOException {
        Path dir = resolveTarget(cfg);
        boolean upToDate = !force && !cfg.reinstallOnStart() && version.equals(installedVersion(dir));
        if (upToDate) {
            return new InstallResult(false, installedFileCount(dir), version, dir);
        }
        if (cfg.clean() && Files.isDirectory(dir)) {
            deleteRecursively(dir);
        }
        Files.createDirectories(dir);

        int files = copyResources(dir);
        if (files == 0) {
            throw new IOException("jar 内没有找到 datapack/ 资源——构建时内置数据包任务可能没跑");
        }
        writeMarker(dir, version, files);
        return new InstallResult(true, files, version, dir);
    }

    private int copyResources(Path dir) throws IOException {
        Path self = selfJar();
        if (Files.isDirectory(self)) {
            // 开发环境（gradle runServer / 解压运行）：直接从 build 资源目录复制
            Path src = self.resolve(RESOURCE_PREFIX);
            if (!Files.isDirectory(src)) {
                return 0;
            }
            int[] count = {0};
            try (Stream<Path> walk = Files.walk(src)) {
                for (Path p : (Iterable<Path>) walk::iterator) {
                    if (Files.isDirectory(p)) {
                        continue;
                    }
                    Path rel = src.relativize(p);
                    Path out = dir.resolve(rel.toString());
                    Files.createDirectories(out.getParent());
                    Files.copy(p, out, StandardCopyOption.REPLACE_EXISTING);
                    count[0]++;
                }
            }
            return count[0];
        }

        int count = 0;
        try (JarFile jar = new JarFile(self.toFile())) {
            Enumeration<JarEntry> entries = jar.entries();
            while (entries.hasMoreElements()) {
                JarEntry entry = entries.nextElement();
                String name = entry.getName();
                if (!name.startsWith(RESOURCE_PREFIX) || entry.isDirectory()) {
                    continue;
                }
                Path out = dir.resolve(name.substring(RESOURCE_PREFIX.length()));
                Files.createDirectories(out.getParent());
                try (InputStream in = jar.getInputStream(entry)) {
                    Files.copy(in, out, StandardCopyOption.REPLACE_EXISTING);
                }
                count++;
            }
        }
        return count;
    }

    /**
     * 用下载来的数据包 zip 覆盖目标目录（release 附件里的 hardtrauma-datapack-*.zip）。
     *
     * <p>zip 内是 {@code pack.mcmeta} + {@code data/} 的直属结构，直接解到目标目录即可。
     * 逐条校验解压路径，避免 zip 内带 {@code ../} 写到目录外。
     */
    public int installFromZip(Path zip, PluginConfig cfg, String version) throws IOException {
        Path dir = resolveTarget(cfg);
        if (cfg.clean() && Files.isDirectory(dir)) {
            deleteRecursively(dir);
        }
        Files.createDirectories(dir);
        int count = 0;
        try (java.util.zip.ZipFile zf = new java.util.zip.ZipFile(zip.toFile())) {
            var entries = zf.entries();
            while (entries.hasMoreElements()) {
                java.util.zip.ZipEntry entry = entries.nextElement();
                String name = entry.getName();
                if (entry.isDirectory() || name.startsWith("__MACOSX")) {
                    continue;
                }
                Path out = dir.resolve(name).normalize();
                if (!out.startsWith(dir)) {
                    throw new IOException("zip 内存在越界路径：" + name);
                }
                Files.createDirectories(out.getParent());
                try (InputStream in = zf.getInputStream(entry)) {
                    Files.copy(in, out, StandardCopyOption.REPLACE_EXISTING);
                }
                count++;
            }
        }
        if (!hasPack(dir)) {
            throw new IOException("下载的数据包里没有 pack.mcmeta，拒绝安装：" + zip);
        }
        writeMarker(dir, version + "+remote", count);
        return count;
    }

    private void writeMarker(Path dir, String version, int files) throws IOException {        List<String> lines = new ArrayList<>();
        lines.add("# HardTrauma 内置数据包释放记录（删除本文件可强制重新释放）");
        lines.add("version=" + version);
        lines.add("files=" + files);
        lines.add("at=" + Instant.now());
        Files.write(dir.resolve(MARKER), lines);
    }

    /** 插件自身路径；在 jar 内运行时是 jar 文件，开发环境是 classes 目录。 */
    public Path selfJar() {
        try {
            URI uri = getClass().getProtectionDomain().getCodeSource().getLocation().toURI();
            return Path.of(uri);
        } catch (Exception e) {
            return Path.of(".");
        }
    }

    // ── 启用 / 重载 ─────────────────────────────────────────────────────────

    /**
     * 确保数据包处于启用状态。
     *
     * <p>优先用 Paper 的 DatapackManager（1.20.5+）；拿不到就退回原版 {@code /datapack enable}。
     * 两种情况都返回「是否确认已启用」——注意启用是延迟生效的，调用方应随后 reload。
     */
    public boolean tryEnable() {
        try {
            Object server = Bukkit.getServer();
            Object manager = null;
            for (Class<?> c : new Class<?>[]{server.getClass(), org.bukkit.Server.class}) {
                try {
                    manager = c.getMethod("getDatapackManager").invoke(server);
                    if (manager != null) {
                        break;
                    }
                } catch (NoSuchMethodException ignored) {
                    // 换下一个候选
                }
            }
            if (manager == null) {
                // 老版本没有 DatapackManager：退回命令
                return Bukkit.getServer().dispatchCommand(
                        Bukkit.getConsoleSender(), "datapack enable \"file/" + PACK_NAME + "\"");
            }
            Object datapack = findPack(manager);
            if (datapack == null) {
                plugin.getLogger().warning("DatapackManager 里找不到数据包 " + PACK_NAME + "（目录可能还没被扫描）");
                return false;
            }
            boolean enabled = (boolean) datapack.getClass().getMethod("isEnabled").invoke(datapack);
            if (!enabled) {
                datapack.getClass().getMethod("enable").invoke(datapack);
            }
            return true;
        } catch (Exception e) {
            plugin.getLogger().warning("启用数据包失败：" + e.getClass().getSimpleName() + " " + e.getMessage());
            return false;
        }
    }

    /** 在 DatapackManager 里按 常见 id → 遍历 getPacks() 的顺序找数据包。 */
    private static Object findPack(Object manager) {
        for (String id : new String[]{"file/" + PACK_NAME, PACK_NAME}) {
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
                    if (name.equals(PACK_NAME) || name.endsWith("/" + PACK_NAME)) {
                        return pack;
                    }
                }
            }
        } catch (Exception ignored) {
            // 没有 getPacks 就到此为止
        }
        return null;
    }

    /** 触发一次原版 reload（重读数据包与资源）。 */
    public boolean reloadServer() {
        return Bukkit.getServer().dispatchCommand(Bukkit.getConsoleSender(), "minecraft:reload");
    }

    // ── 工具 ────────────────────────────────────────────────────────────────

    public static void deleteRecursively(Path dir) throws IOException {
        if (!Files.exists(dir)) {
            return;
        }
        Files.walkFileTree(dir, new SimpleFileVisitor<>() {
            @Override
            public FileVisitResult visitFile(Path file, BasicFileAttributes attrs) throws IOException {
                Files.delete(file);
                return FileVisitResult.CONTINUE;
            }

            @Override
            public FileVisitResult postVisitDirectory(Path d, IOException exc) throws IOException {
                Files.delete(d);
                return FileVisitResult.CONTINUE;
            }
        });
    }
}
