# HardTrauma 插件（Paper 26.3）

把仓库根目录的**数据包内置进 jar**，并提供 GitHub Releases 自动更新。

```
plugin/
├── build.gradle.kts       构建：内置数据包 + datapackZip
├── gradle.properties      版本 / paper-api 坐标
└── src/main/
    ├── java/com/hqn233ling/hardtrauma/
    │   ├── HardTraumaPlugin.java     入口：释放、启用、调度更新检查
    │   ├── DatapackService.java      释放到 <存档>/datapacks/hardtrauma、启用、reload
    │   ├── GitHubUpdater.java        Releases API、版本比较、下载、替换 jar
    │   ├── HardTraumaCommand.java    /hardtrauma status|reload|update
    │   └── PluginConfig.java         配置快照
    └── resources/
        ├── plugin.yml
        └── config.yml
```

## 构建

```powershell
# 需要 JDK 25；Gradle 9.x
gradle -p plugin build
# 产物：
#   plugin/build/libs/hardtrauma-plugin-<ver>.jar    插件（内含数据包）
#   plugin/build/dist/hardtrauma-datapack-<ver>.zip  纯数据包（release 附件）
```

`embedDatapack` 任务把仓库根目录的 `pack.mcmeta` 与 `data/**` 复制到 `build/generated/datapack/datapack/` 再打进 jar，
所以**数据包只有一份源码**，改完数据包重新构建即可，不会出现「jar 里是旧包」。

## 安装与行为

1. 把 `hardtrauma-plugin-<ver>.jar` 放进 `plugins/`。
2. 启动服务端 → 插件把内置数据包释放到 `<存档>/datapacks/hardtrauma`（319 个文件），
   并在 jar 里写一份释放记录 `.hardtrauma-install`（版本 / 文件数 / 时间）。
3. **首次安装需要再重启一次**：服务端在插件 `onEnable` 之前就扫描完 datapacks 目录，
   此时目录是空的，任何 `datapack enable` 都会返回 `Unknown data pack`。
   第二次启动时服务端会自己发现并启用它（日志：`Found new data pack file/hardtrauma`）。
4. 之后每次升级插件都会按版本号判断是否重新释放；`/hardtrauma reload` 可强制重释放并触发 `minecraft:reload`。

路径解析有个坑：26.x 的 `World#getWorldFolder()` 对主世界返回
`<存档>/dimensions/minecraft/overworld`，而 `datapacks/` 必须在**存档根**。
插件用「向上找到含 `level.dat` 的那一层」来定位，跨版本都成立。

## 更新

- 启动后 `update.first-check-seconds` 秒做第一次检查，之后每 `update.interval-minutes` 分钟一次（0 = 只查一次）。
- 数据来自 `https://api.github.com/repos/{owner}/{repo}/releases/latest`，比较 `tag_name` 与插件版本（只比数字段）。
- `update.mode`：
  - `notify` —— 只提示；
  - `download`（默认）—— 下载到 `plugins/HardTrauma/update/`；
  - `swap` —— 下载并在**停服时**尝试替换插件 jar（Windows 下运行中的 jar 被占用，通常替换失败，会打日志提示新文件位置）。
- 手动：`/hardtrauma update`（检查）/ `/hardtrauma update apply`（应用已下载的文件）。
- 公开仓库不需要 token；配 `update.token` 只是提升 API 额度。

## 发布流程（CI 已就绪）

`.github/workflows/build.yml`：

- push / PR → 构建插件与数据包 zip，作为 artifact 上传；
- 打 tag `v*` → 自动创建 GitHub Release，附带
  `hardtrauma-plugin-<ver>.jar` 与 `hardtrauma-datapack-<ver>.zip`。

```bash
git tag v0.1.0 && git push origin v0.1.0
```

发布后，装有上一版的服务器会在下一次检查时看到新版本并按 `update.mode` 处理。

## 测试

`D:\Minecraft\.servers\run-smoke.ps1`（仓库外，仅本机用）两阶段冒烟：

1. 起服 → 插件释放数据包 → 断言路径落在 `<存档>/datapacks`、日志含首次安装提示 → 停服；
2. 再起服 → `/datapack list` 必须出现 `file/hardtrauma`、`/hardtrauma status` 报已启用、
   `/hardtrauma reload` 成功 → 停服；
3. 断言日志里没有 `Failed to load` / `SEVERE` / `Caused by`。

这套冒烟在本次开发中抓到了两个离线检查抓不到的问题：`use_herb` 里
`scoreboard players operation` 丢了 `@s`（整个函数加载失败），以及数据包被释放到了
`dimensions/…` 的错误位置。
