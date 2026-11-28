# PackShelf

Paper 26.3 服务端插件（作者 Hqn）。做两件事：

1. **内置数据包**：把 `hardtrauma` 数据包打进 jar，启动时释放到 `<存档>/datapacks/`；
2. **第三方数据包**：给一个 GitHub 仓库根链接，抓取、校验、重打包，再由**人工第二步**启用。

> 名字里没有 `hardtrauma`：那是**数据包**的名字，插件叫 PackShelf。

## 构建

```powershell
# 需要 JDK 25 + Gradle 9.x
gradle -p plugin build
# 产物：
#   plugin/build/libs/packshelf-<ver>.jar          插件（内含 hardtrauma 数据包）
#   plugin/build/dist/hardtrauma-datapack-<ver>.zip  纯数据包（release 附件）
```

`embedDatapack` 任务把仓库根目录的 `pack.mcmeta` 与 `data/**` 复制进 `build/generated/datapack/datapack/`，
再打进 jar 的 `datapack/` 前缀下——**数据包只有一份源码**，不会出现「jar 里是旧包」。

## 命令（`/packshelf`，别名 `/ps`）

| 命令 | 执行者 | 作用 |
| --- | --- | --- |
| `status` | 控制台 / RCON / 玩家 | 存档根、内置包状态、登记数量、待重启提示 |
| `pack list` | 同上 | 列出所有登记的数据包（状态 / 是否需重启 / ref） |
| `bundled reload` | 仅控制台 / RCON | 强制重释放内置数据包，并按需 reload |
| `pack fetch <url> [--path 子目录] [--ref sha] [--as id]` | 仅控制台 / RCON | 抓取到 cache，状态 `pending`，**不碰世界** |
| `pack enable <id>` | 仅控制台 / RCON | 写入 `<存档>/datapacks/<id>`，按需启用 |
| `pack disable <id>` | 仅控制台 / RCON | **停用**：移出 datapacks（进 `backup/`），保留 cache 与 state，`list` 里显示 `disabled`，可再 enable |
| `pack remove <id>` | 仅控制台 / RCON | **删除**：世界目录 + cache + state + 历史备份一起清掉，之后 `pack list` 不再出现 |
| `update [check\|apply]` | 仅控制台 / RCON | 插件自身更新 |

「仅控制台 / RCON」是按 **sender 类型**判定的，不依赖权限节点：数据包等价于权限等级 2 的命令执行权，
不该存在「玩家点一下」的入口。

## 抓取流程（`pack fetch`）

```
https://github.com/<owner>/<repo>          ← 只接受仓库根链接
  → 解析默认分支 → 解析 commit sha（--ref 可覆盖，最终冻结成 sha）
  → 下载 codeload.github.com/<owner>/<repo>/zip/<sha>
  → 解压（zipslip / 体积上限 / 条目上限 三重校验）
  → 递归找 pack.mcmeta（深度 ≤3；多个候选要求 --path）
  → 校验格式范围（min_format/max_format 或 pack_format 与 remote.target-pack-format 比对）
  → 白名单重打包：只保留 pack.mcmeta 与 data/**（丢弃 plugin/ doc/ tools/ .github/ 等）
  → 内容哈希 + 「需重启」判定 → 写 state（pending）
```

**抓取阶段完全不碰 `world/datapacks`**，管理员可以先去 `plugins/PackShelf/data/cache/<id>/` 里看文件。

## 启用与「必须重启」

`/reload` 在原版会重新扫描 `datapacks/` 并启用新包，但 **`dialog`、`enchantment` 等注册表不随 reload 生效**。
所以 `pack enable` 会先判定：

| 判定 | 依据 | 行为 |
| --- | --- | --- |
| 需重启 | 包内出现 `data/*/dialog|enchantment|worldgen|dimension|dimension_type`（可在配置里扩展） | 落盘 + 状态置 `staged`，**不调 `/reload`**，明确要求重启 |
| 可热载 | 以上目录都不存在 | 落盘 → `datapack enable` → `minecraft:reload`，状态置 `enabled` |

`hardtrauma` 自带 5 个 dialog，所以它永远走「需重启」这条路。

另外一条与实现相关的事实：服务端在插件 `onEnable` **之前**就扫描完 `datapacks/`，
因此首次释放的内置包当次启动不会被识别（日志 `Unknown data pack`），重启一次即可。

## 状态文件

```
plugins/PackShelf/
  config.yml                  ← 配置文件在数据目录根上（Bukkit 约定）
  data/                       ← 运行期产物统一收在这里，不与其它插件的同名目录混淆
    cache/<id>/               白名单重打包后的包（未进世界）
    state/<id>.json           id/kind/source/ref/sha256/status/needsRestart/…
    backup/<id>-<ts>/         被替换或移除的旧目录（不留在 datapacks 下，避免被当第二个包加载）
    update/                   已下载的插件 jar（插件自更新）
    work/                     预留的临时解压目录
```

> **从旧布局升级**（`cache/ state/ backup/` 曾经直接摊在 `plugins/PackShelf/` 下）：
> 插件**不会自动迁移**，手工把这几目录挪进 `plugins/PackShelf/data/` 即可 —— 它只认 `data/` 下的位置。
> 不迁的后果是「旧 cache/state 被忽略」，表现为 `pack list` 变空、内置包被重新释放一次。

状态机：`pending → staged → enabled`，以及 `disabled`（被 disable，可恢复）。`remove` 会删掉 state 文件，所以它不再是状态机里的一员。

`pack list` 的 `世界` 列表示「该 id 的目录此刻是否真的在 `<存档>/datapacks` 下」——
`disabled`/`pending` 的包这一列是 `否`；`status` 还会单独报告 `world/datapacks` 里未登记的目录（手工拷进去的包）。

## 配置要点（`config.yml`）

- `bundled.id`：内置包的目录名/命名空间（`hardtrauma`）；抓取的包 id 与之相同会被拒绝，需要 `--as`。
- `remote.target-pack-format`：服务端数据包格式（26.3 = `121`），下载的包范围不含它就拒绝。
- `remote.max-megabytes` / `max-entries`：体积与条目上限。
- `remote.restart-registries`：判定「需重启」的注册表目录名。
- `remote.token`：私有仓库或高配额时需要；公开仓库留空即可。

## 测试

两阶段冒烟在仓库外：`D:\Minecraft\.servers\run-smoke.ps1`（本机 Paper 26.3-263 + RCON）。
当前 17 条断言覆盖：内置包释放与状态、抓取（pending / 需重启 / 未触碰世界 / 白名单）、
`--as` id 隔离、enable 的重启要求、remove 移出、非法链接拒绝、日志无 SEVERE / Failed to load / Caused by。

## 已知限制

- 只接受 `https://github.com/<owner>/<repo>`；子目录用 `--path`，其它链接（`/tree/…`、raw、gist）一律拒绝。
- 私有仓库需要 `remote.token`；token 只存本机配置，不进仓库。
- **停用/删除都不会清理数据包留下的记分项与标签**（数据包之间没有隔离），所以 disable / remove 之后建议重启。
- 内置包不能 `disable` / `remove`：它随 jar 发布，下次启动会被重新释放；要停用请改 `bundled.enabled: false`。
- 内置包内容未变时**不替换目录**：启动阶段换掉一个已加载的数据包目录会让服务端认为它未启用（`status` 会显示「未启用」），所以实现里用内容哈希比对，一致就只更新状态文件。
- 不做「自动安装」：抓取与启用是两条命令，中间留给人工确认。
