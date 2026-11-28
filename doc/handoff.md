# hardtrauma 数据包 · 跨会话交接

> 只记「下一位不看历史记录也能接着干」的信息。规格看 `doc/injury-system.md`，约定看 `doc/conventions.md`。

## 目标

Minecraft Java **26.3** 写实伤情系统数据包（失血 / 内出血 / 感染 / 骨折 / 疼痛 / 成瘾 + 治疗道具）。验收标准：`/reload` 无报错、数据包行为与 `doc/injury-system.md` 描述一致、玩家侧没有「静默不生效」。

## 当前状态（本地已验证）

| 项 | 值 |
| --- | --- |
| 项目根（**唯一权威**） | `D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\datapacks\hardtrauma` |
| 版本 / 格式 | MC 26.3；`pack.mcmeta` = `min_format [121,0]` / `max_format 121`（无 `pack_format` 键） |
| 文件数 | 330（不含 `.git`） |
| git | HEAD `218e99e`（已推送）；**当前 290 项未提交：分层重构 + 数值配置化，等用户确认后再提交** |
| 远程 | `https://github.com/Hqn233Ling/hardtrauma`（**private**）；版本线见下 |
| 逻辑分层 | `function/` 已拆为 `core/ event/ state/ action/ view/` 五层，契约见 `doc/architecture.md`，护栏 `tools/check-layers.mjs` |
| 插件（已外置） | **PackShelf** 独立仓库，不在本仓库内：`D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\packshelf`；GitHub `Hqn233Ling/packshelf` |
| 测试服 | `D:\Minecraft\.servers\hardtrauma-26.3`（Paper 26.3-263 / JDK 25 / RCON 25577），冒烟脚本 `D:\Minecraft\.servers\run-smoke.ps1`（两阶段，10 条断言） |

| 分支 / 标签 | 游戏版本 | 格式 | 状态 |
| --- | --- | --- | --- |
| `main` | **26.3** | 121 | 现行开发线 |
| `legacy/26.2`（标签 `26.2-final`） | 26.2 | 107 | **已停止更新**，仅存档/回滚，README 顶部有归档横幅 |

最近八轮改动（前七轮已本地验证；第八轮已在真实 Paper 26.3 服务端冒烟通过）：

1. **道具使用判定**：`custom_data` 精确匹配换成 `minecraft:use_cooldown.cooldown_group = hardtrauma:<item>` 标记（13 个物品定义 = 7 loot + 6 recipe，7 个 `use_*` 进度）。
2. **个人总开关**：玩家标签 `hqn.active`（`core/player/init` 默认给）；`core/player/off` 摘掉全部 53 个属性修饰器、`core/player/on` 复算；关闭期间不结算、不记新伤、道具退还。
3. **受伤连锁**：36 个分发函数末尾按档位概率（轻 10% / 中 25% / 重 50% / 致命 90%）**重新掷部位**再施加一次，可连锁；`ht.chain` 上限额外 4 次，`core/second` 每秒清零。
4. **施治解钳（按部位）**：新增宏函数 `state/hemostat/release`（`{part,name}`），绷带 6 + 夹板 4 + 剪刀拆包扎 6 共 16 个结算函数在**守卫/疼痛检定之后**调用，只摘该部位的 `ht.hemo.<部位>`，六处都不剩时连汇总 `ht.hemo` 一起摘掉（否则 tick 还每刻比对位置）；`state/hemostat/clear`（移动即全解）保持不变。剪刀的**切割引流窗口不解钳** —— 钳子正压在这一处，切开不该突然飙血。
5. **全身性伤型（不分部位）**：新增宏函数 `event/global/add`（`{kind,amount,label,stat}`，六部位同加 + 即时封顶 + `core/recalc/effect` + 播报）与 5 条进度：`global/infect/zombie`（僵尸类近战 `inf+4`）、`global/infect/venom`（蜘蛛 `inf+3`）、`global/ibl/warden_sonic`（声波 `ibl+20`）、`global/ibl/warden_melee`（守卫近战 `ibl+8`）、`global/ibl/explosion`（`taken≥4` 的爆炸 `ibl+8`）+ 3 条新伤害标签 `tags/damage_type/global/{melee,sonic_boom,explosion}`。**26.3 的字段位置**：`taken`/`dealt` 在 `damage` 下，`tags`/`source_entity`/`direct_entity`/`is_direct` 在 **`damage.type` 里面**（照原版 `adventure/overoverkill` 抄）；实体谓词用组件式映射 `{"minecraft:entity_type": [...]}`（26.2 起 `type` 改名 `entity_type`、键带命名空间）。
6. **数据/逻辑分层**：`function/` 222 个文件拆成五层 —— `core/` 23（load/unload/tick/second/regen + recalc/ + player/）、`event/` 42（hurt/ 36 分发 + global/ 6）、`state/` 109（hurt/ 72 单元 + bleed/progress/regen/bandage/splint/tear/effect/hemostat/addict/pain/frac）、`action/` 47（item/ 全部）、`view/` 1（debug/report）。引用按「只改 `function <id>` 与 `"function": "<id>"` 两种上下文」重写 505 处，**`advancement … only hardtrauma:<id>` 一律不动**（进度 id 未变，且与函数 id 同名，盲改会炸）。新增 `doc/architecture.md`（契约）与 `tools/check-layers.mjs`（7 条规则 + 正反自测）。
7. **数值配置化**：新增 objective `ht.cfg` 与 `core/config.mcfunction`（92 个配置项），把**原本是记分板量**的数值全部集中：严重度 8/15/25/40、连锁概率 10/25/50/90 + 上限 4、加权权重（`#w.*`）、疼痛权重（`#wp.*`）、落点累计边界（`#cu.*`）、阈值（`#blunt.t*`、`#inf.*`、`#blind.*`）、换算与间隔（`#cap`/`#bleed.*`/`#pain.*`/`#sec.ticks`/`#grow.*`/`#max.*`/`#regen.*`）、治疗与后果（`#bandage.*`/`#cut.*`/`#mend.*`/`#addict.*`/`#hemo.*`）、全身性伤型（`#g.*`）。逻辑层改写 895 处引用，玩家分数上的裸增减清零。**有意保留硬编码**：原版药水效果、属性修饰器 amount、`/damage` 伤害量、粒子数、`random value` 骰面。护栏 `tools/check-balance.mjs`（B1 引用必有定义 / B2 无死配置 / B3 只有 config 能写 ht.cfg / B4 宏传参已定义 / B5 禁止 `matches >=` 这类非法比较，含正反自测）。

## 关键决策

- 道具身份不放 `custom_data` —— 原因：组件谓词只能整值精确比较，`custom_data` 是公共容器，多一个键就静默失灵；改用 `use_cooldown.cooldown_group`（独占标量）。`custom_data` 保留给其它逻辑读，不再参与判定。
- 连锁放在**分发层**（`event/hurt/<伤型>/<区域>/<档>`）而不是单元层 —— 原因：需求是「重新随机部位」；放单元层会变成同一部位重复叠加，且与「重掷部位」语义不符。
- 总开关用玩家标签而不是分数/组件 —— 原因：标签可由管理员一条命令切换，且不占用身体数据字段。
- 26.3 语法：loot table 用 `modifier[].type`（不是 `functions[].function`）；advancement 内联谓词用 `type`（不是 `condition`），但 loot **condition 对象**仍是 `condition`。**不要全局替换。**

## 环境与关键路径

| 项 | 值 |
| --- | --- |
| 冻结的 26.2 副本（回滚源，勿混用） | `D:\Minecraft\.minecraft\versions\26.2-Fabric 0.19.3\saves\hardtrauma_datapack\datapacks\hardtrauma` |
| 旧 26.3 目录（已迁移，仅作对照） | `D:\Minecraft\.minecraft\versions\26.3\saves\新的世界\datapacks\hardtrauma` |
| 26.3 服务端 jar / 世界 | 同版本目录下；世界 `level.dat` 里 `hardtrauma` 不在 `Disabled` 即自动启用 |
| DSH profile | `web` 已不再加载 premiere MCP；视频用 `dsh premiere`（`dsh premiere --port 3081` 可与 web 并存） |
| DSH profile 配置 | `C:\Users\Ling\.dsh\profiles\web\cordis.patch.yml`、`...\profiles\premiere\cordis.patch.yml` |

## 验证清单

```powershell
$root = 'D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\datapacks\hardtrauma'
node "$root\tools\check-item-sync.mjs"        # 期望：配对 6 组，不一致 0 组
node "$root\tools\check-unload-coverage.mjs"  # 期望：未登记 0 项
node "$root\tools\check-layers.mjs"           # 期望：自测通过 + 分层规则全部通过（223 个函数 / 52 条奖励）
node "$root\tools\check-balance.mjs"          # 期望：自测通过 + 92 项配置 / 895 处引用 / 引用完整
& 'C:\Users\Ling\.dsh\skills\datapack-development\scripts\lint-mcfunction.ps1' -Root $root -Quiet  # 期望：OK - no problems found
```

再用 minecode 的 `check_pack_structure`（`version: '26.3'`）应得 `files_scanned 330 / issue_count 0`；改 JSON 后跑一次全树 `JSON.parse`。命令语法用 `validate_command` 逐条验，**不要**用它验 JSON 结构。

## 未完成 / 下一步

1. ~~提交改动~~ —— 已完成：`8a28422` 提交并推送到 `origin/main`；26.2 归档在 `legacy/26.2` + 标签 `26.2-final`。**以后仍未明确要求就不要自动 commit/push。**
2. `doc/github-upload.md` 第 **41**、**145** 行仍是旧路径 `…\26.3\saves\新的世界\…`，迁移后已失效，待改成新根。
3. 服务器复验：把包拷到服务器 `datapacks/` 后 `/reload`，确认无 `Failed to load registries`（上次修的是 36 个 hurt 进度的 `type.tags[].id` 缺 `#`）。
4. 26.2 副本（`…\26.2-Fabric 0.19.3\…`）是**未提交的脏工作树**，内容已归档为 `legacy/26.2`；它是回滚源，暂不动。
5. **实机复验两条行为假设**：① 五个 `global/*` 进度确实触发（`/damage @s 4 minecraft:mob_attack by <僵尸>`）；② 举盾完全格挡时 `taken = 0`、不传染。
6. 可选：连锁上限 `#chain.max`（默认 4）若想更长尾巴，改 `core/config` 一处即可（不必再动 36 个分发函数）。
7. 可选：`use_cooldown` 附带 1 刻冷却；若想完全无副作用，可试 `seconds: 0.0`（未验证）。
8. **插件 + CI（本轮）**：`plugin/`（Paper 26.3 / Java 25 / Gradle 9），把仓库根目录 `pack.mcmeta` + `data/**` 打进 jar 的 `datapack/` 前缀，启动释放到 `<存档>/datapacks/hardtrauma`；`GitHubUpdater` 查 Releases、比较 tag、下载、按 `update.mode` 通知/下载/停服替换；命令 `/hardtrauma status|reload|update`。CI `.github/workflows/build.yml`：push 出 artifact，`v*` tag 自动发 Release（插件 jar + 数据包 zip）。
9. **PackShelf（本轮，未提交）**：插件改名（id `packshelf`、包 `com.hqn.packshelf`、数据目录 `plugins/PackShelf`、jar `packshelf-<ver>.jar`）；新增通用抓取：`pack fetch <仓库根链接> [--path][--ref][--as]` → 解析 sha → codeload zip → 定位 pack.mcmeta → 校验格式范围 → 白名单重打包到 cache（状态 pending，**不碰世界**）→ `pack enable` 才落盘，命中 `dialog/enchantment/worldgen/dimension/dimension_type` 时只置 staged 并要求完整重启。所有改动世界的命令仅接受 `ConsoleCommandSender`/`RemoteConsoleCommandSender`；URL 只认 `https://github.com/<owner>/<repo>`。冒烟 17 条断言全过（含抓取、白名单、需重启判定、enable/remove、非法链接）。
10. **disable / remove 语义分开（本轮）**：原先 `pack remove` 只「移出世界 + 状态置 disabled」，state 与 cache 都留着，而 `pack list` 读 state 目录 → remove 之后仍能看到它（用户报的「仍被 list 检测到」）。改法：`pack disable` = 停用（保留，可恢复）；`pack remove` = 彻底删（世界目录 + cache + state + 该 id 的 backup 全清，list 不再出现）；内置包两者都拒绝（提示改 `bundled.enabled`）。`pack list` 增 `世界` 列，`status` 报告 `world/datapacks` 里未登记的目录。顺带修：内置包内容哈希一致时**不替换目录**（启动时替换已加载的数据包目录会让 `DatapackManager` 认为它未启用）。
11. **运行期目录收进 `data/`（本轮）**：`cache/ state/ backup/ update/ work/` 全部移到 `plugins/PackShelf/data/` 下，数据目录根上只保留 `config.yml`。**按要求不做自动迁移**：升级时手动把旧目录挪进 `data/`（README 已注明）。测试服已手工迁移，冒烟 22 条断言全过。
12. **插件外置（本轮）**：PackShelf 拆成独立项目，**不再内置数据包**（bundled 配置、embedDatapack 任务、`bundled reload` 全部删除；jar 从 287 KB 降到 58 KB，无 `datapack/` 条目）。本仓库只剩数据包 + 校验工具；CI 改成只跑数据包静态检查（JSON / 4 个 tools 脚本）。独立仓库路径见上表，冒烟 20 条断言全过。
13. **本机测试环境**'@.TrimEnd('`n'))
$t2 = $t2.Replace('- **盲替换会命中重复片段**', @'
- **PowerShell 5.1 读 .ps1 按 ANSI**：本会话写的测试脚本两次因「UTF-8 无 BOM」被当 GBK 解码，中文变乱码后整脚本语法错。写 `.ps1` 一律 `[System.IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($true)))`（带 BOM）。同理 `eula.txt` 必须 ASCII 无 BOM，否则服务端读不到 `eula=true`。
- **盲替换会命中重复片段**'@.TrimEnd('`n'))
$t2 = $t2.Replace('- **疼痛权重 ≠ 加权权重**', @'
- **盲替换会命中重复片段**：本轮把 `sanitizeId` 的实现换成 `return sanitizeId(raw)`（因为两处代码文本完全相同），编译通过、运行即 StackOverflowError。改写 Java 时先确认锚点在文件里唯一；改完对源码跑一次「方法体内 `return <同名>(`」的自递归扫描。
- **疼痛权重 ≠ 加权权重**：JDK 25 与 Gradle 9.8.2 已装到 `D:\Minecraft\.tools`；Paper 26.3-263 在 `D:\Minecraft\.servers\hardtrauma-26.3`；冒烟脚本两阶段 + RCON，10 条断言全过。

## 坑

- **静默失败类**：组件谓词/进度条件写错不报错，只是永不匹配。改完必须看「配对/未登记」这类**计数**，不能只看退出码。
- 伤害类型标签引用：进度的 `type.tags[].id` 必须写 `"#hardtrauma:hit/<family>_<part>"`，少了 `#` 整个注册表加载失败（会连带 3 条原版标签报错，属级联）。
- `execute if items … [custom_data~{…}]` 这类命令侧谓词支持部分匹配，但**进度/战利品的组件谓词不支持**，两者不可混用。
- PowerShell 5.1：`Get-Content | ConvertFrom-Json` 会因 ANSI 解码出乱码/报错；写文件用 `[System.IO.File]::WriteAllText(..., UTF8Encoding($false))`，读写保持 LF、无 BOM。
- 宏（`$(…)`）不能交给 `validate_command`，只能靠 `function … with …` 实跑。
- 正则批量改数值前先确认锚点唯一：本会话就曾把分发函数的第一条落点区间误改，靠 `git show HEAD:<file>` 整体重建才修好。
- **批量改引用时，别用一个回调处理不同捕获组数的正则**：回调实参在组数不足时会退化成 `offset`，于是把数字拼进 id（本轮把 `core/recalc/blunt_apply` 改成了 `blunt_apply1504`）。正解是每个正则配一个独立、只读自己组的回调；改完立刻做「所有 `function <id>` 都能落到文件」的全量校验。
- **疼痛权重 ≠ 加权权重**：疼痛用 `#wp.hd = 50`（旧实现），生命上限/内出血/感染用 `#w.hd = 20`。文档原写「头 20」与实现不符，已在 §10 标注，未擅自统一。改数值前先确认改的是哪一张表，`check-balance.mjs` 会抓「改了却没引用」的死配置。
- **批量改写命令时，`matches 1..N` 要按语义拆**：同一个 `1..50` 在落点权重（左腿 50%）、松脱概率（50%）、连锁概率里都出现，只能按文件 + 上下文改写，不能全局替换。本轮每条替换都带「期望出现次数」断言，不符就整条跳过而不是猜。
- **进度 id 与函数 id 同名**（`hurt/…`、`global/…` 两边都有）：批量重命名函数时，`advancement revoke @s only hardtrauma:<id>` 里的同一个串**不能动**。只按 `function <id>` / `"function": "<id>"` 两种上下文改写，别对裸 `hardtrauma:` 做全局替换。

## 用户偏好（硬约束）

- 报告用**简洁技术中文**，先给结论、再给依据（命令与期望输出）。
- **只探测指定范围**，不要为了一处改动重读整个项目。
- 改动后同步 `README.md` / `doc/injury-system.md`（必要时含游戏内《伤情手册》）。
- 未经明确要求**不 commit、不 push、不发布**。
