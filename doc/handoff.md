# hardtrauma 数据包 · 跨会话交接

> 只记「下一位不看历史记录也能接着干」的信息。规格看 `doc/injury-system.md`，分层与数值契约看 `doc/architecture.md`，约定看 `doc/conventions.md`。
> **本仓库只有数据包**；配套插件是独立仓库，见下文「配套插件」。

## 目标

Minecraft Java **26.3** 写实伤情系统数据包（失血 / 内出血 / 感染 / 骨折 / 疼痛 / 成瘾 + 治疗道具）。验收标准：`/reload` 无报错、行为与 `doc/injury-system.md` 一致、玩家侧没有「静默不生效」。

## 当前状态

| 项 | 值 |
| --- | --- |
| 项目根（唯一权威） | `D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\datapacks\hardtrauma` |
| 版本 / 格式 | MC 26.3；`pack.mcmeta` = `min_format [121,0]` / `max_format 121`（无 `pack_format` 键） |
| 规模 | git 跟踪 **331** 个文件；`function/` **223** 个 mcfunction；advancement **52**；配置项 **92** |
| git | HEAD `c3eb9b9`，已推送，工作区干净 |
| 远程 | `https://github.com/Hqn233Ling/hardtrauma`（**private**，数据包） |
| 版本线 | `main` = 26.3（现行）；`legacy/26.2` + 标签 `26.2-final` = 26.2（已停止更新，仅存档/回滚） |

## 配套插件（独立仓库，不在此处）

- 本地：`D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\packshelf`
- GitHub：`Hqn233Ling/packshelf`（**public**），首个 Release `v0.1.0`
- 定位：**不内置任何数据包**。`/packshelf pack fetch <仓库链接>` 抓取 → `pack enable` 第二步落盘；
  含 `dialog`/`enchantment` 的包必须**完整重启**（`/reload` 不生效），本包就是这种情况。
- 插件的命令、目录布局、已知限制一律以该仓库 `README.md` 为准，**这里不重复**。

## 数据包改动记录（1–7 轮，均已本地验证）

1. **道具使用判定**：`custom_data` 精确匹配换成 `use_cooldown.cooldown_group = hardtrauma:<item>`（13 个物品定义 + 7 个 `use_*` 进度）。
2. **个人总开关**：玩家标签 `hqn.active`；`core/player/off` 摘掉全部 53 个属性修饰器、`on` 复算；关闭期间不结算、不记新伤、道具退还。
3. **受伤连锁**：36 个分发函数末尾按档位概率（10/25/50/90%）重掷部位再施加，`ht.chain` 上限额外 4 次，每秒清零。
4. **施治解钳（按部位）**：宏 `state/hemostat/release`（`{part,name}`），绷带 6 + 夹板 4 + 剪刀拆包扎 6 共 16 处调用，只摘该部位 `ht.hemo.<部位>`；切割引流窗口不解钳。`hemostat/clear`（一动全解）不变。
5. **全身性伤型**：宏 `event/global/add`（`{kind,amt,label,stat}`）+ 5 条进度（僵尸 `inf+4`、蜘蛛 `+3`、声波 `ibl+20`、守卫近战 `+8`、贴脸爆炸 `+8`）+ 3 条伤害标签。判据字段位置：`taken` 在 `damage` 下，`tags`/`source_entity` 在 **`damage.type` 里**；实体谓词是组件式映射 `{"minecraft:entity_type": [...]}`。
6. **数据/逻辑分层**：`function/` 五层 —— `core/`(24) `event/`(42) `state/`(109) `action/`(47) `view/`(1)；契约 `doc/architecture.md`，护栏 `tools/check-layers.mjs`。
7. **数值配置化**：objective `ht.cfg` + `core/config.mcfunction`（92 项）；逻辑层 895 处引用，玩家分数上的裸增减清零。**有意硬编码**：药水效果、属性修饰器 amount、`/damage` 伤害量、粒子数、骰面。护栏 `tools/check-balance.mjs`。

## 关键决策

- 道具身份不放 `custom_data` —— 组件谓词只能整值精确比较，多一个键就静默失灵；改用独占标量 `cooldown_group`。
- 连锁放**分发层**（`event/hurt/…`）而不是单元层 —— 需求是「重新随机部位」，放单元层会变成同部位重复叠加。
- 总开关用玩家标签 —— 管理员一条命令切换，且不占身体数据字段。
- 26.3 语法：loot table 用 `modifier[].type`（不是 `functions[].function`）；advancement 内联谓词用 `type`，但 loot **condition 对象**仍是 `condition`。**不要全局替换。**
- **数据包与插件解耦**：数据包不依赖插件即可用；插件不内置数据包。二者各自独立仓库、独立发布。

## 环境与关键路径

| 项 | 值 |
| --- | --- |
| 冻结的 26.2 副本（回滚源，勿混用） | `D:\Minecraft\.minecraft\versions\26.2-Fabric 0.19.3\saves\hardtrauma_datapack\datapacks\hardtrauma` |
| 26.3 测试服 | `D:\Minecraft\.servers\hardtrauma-26.3`（Paper 26.3-263，JDK 25，RCON 25577） |
| 工具链 | JDK 25 + Gradle 9.8.2，装在 `D:\Minecraft\.tools` |

## 验证清单

```powershell
$root = 'D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\datapacks\hardtrauma'
node "$root\tools\check-item-sync.mjs"        # 期望：配对 6 组，不一致 0 组
node "$root\tools\check-unload-coverage.mjs"  # 期望：未登记 0 项
node "$root\tools\check-layers.mjs"           # 期望：自测通过 + 分层规则全部通过
node "$root\tools\check-balance.mjs"          # 期望：自测通过 + 92 项配置 / 895 处引用 / 引用完整
& 'C:\Users\Ling\.dsh\skills\datapack-development\scripts\lint-mcfunction.ps1' -Root $root -Quiet  # 期望：OK
```

再用 minecode 的 `check_pack_structure`（`version: '26.3'`）应得 `files_scanned 331 / issue_count 0`；改 JSON 后跑一次全树 `JSON.parse`。命令语法用 `validate_command` 逐条验，**不要**用它验 JSON 结构。

## 未完成 / 下一步

1. **服务端实机功能验收**（目前只验过「加载无错」）：诊断报告 → 受伤 → 绷带 → 止血钳（夹持/走动解除/施治解钳）→ 剪刀 → 含 `dialog` 的弹窗是否正常。
2. **两条行为假设待验**：① 五个 `global/*` 进度确实触发；② 举盾完全格挡（`taken=0`）时不传染。
3. `doc/github-upload.md` 旧绝对路径已在本次清理中修正；若再迁移目录记得同步。
4. 26.2 副本（`…\26.2-Fabric 0.19.3\…`）是回滚源，内容已归档为 `legacy/26.2`，**不再同步新功能**。
5. 可选：`lint-mcfunction.ps1` 属于 DSH skill，不在仓库内 → CI 只跑四个 `tools/*.mjs`；若想让 CI 也查语法，把该脚本的逻辑内联进 `tools/`。
6. 可选：平衡参数（`#chain.max`、`#p.do` 类阈值）改 `core/config` 一处即可。

## 坑

- **静默失败类**：组件谓词/进度条件写错不报错，只是永不匹配。改完必须看「配对/未登记」这类**计数**，不能只看退出码。
- 伤害类型标签：进度的 `type.tags[].id` 必须写 `"#hardtrauma:hit/<family>_<part>"`，少 `#` 会让整个注册表加载失败（连带 3 条原版标签报错，属级联）。
- `execute if items … [custom_data~{…}]` 支持部分匹配，但**进度/战利品的组件谓词不支持**，两者不可混用。
- 宏（`$(…)`）不能交给 `validate_command`，只能 `function … with …` 实跑；且带 `$` 的行必须含变量、含变量的行必须带 `$`。
- 批量改引用要用「一个正则一个回调」：共用回调在捕获组数不足时会把 `offset` 拼进 id（曾把 `blunt_apply` 改成 `blunt_apply1504`）。改完立刻断言「每条 `function <id>` 都能落到文件」。
- **进度 id 与函数 id 同名**（`hurt/…`、`global/…`）：重命名函数时 `advancement revoke @s only hardtrauma:<id>` 里的同一个串**不能动**，只改 `function <id>` / `"function": "<id>"` 两种上下文。
- 批量改写命令时 `matches 1..N` 要按语义拆：同一个 `1..50` 在落点权重、松脱概率、连锁概率里都出现，只能按文件+上下文改。
- **疼痛权重 ≠ 加权权重**：疼痛 `#wp.hd = 50`（旧实现），生命上限/内出血/感染 `#w.hd = 20`；`doc/injury-system.md` §10 已标注不一致，未擅自统一。
- PowerShell 5.1：读 `.ps1` 按 ANSI，写脚本要带 BOM（`New-Object System.Text.UTF8Encoding($true)`）；数据文件保持 UTF-8 无 BOM、LF。

## 用户偏好（硬约束）

- 报告用**简洁技术中文**：先结论、再依据（命令与期望输出）。
- **只探测指定范围**，不要为了一处改动重读整个项目。
- 改动后同步 `README.md` / `doc/injury-system.md`（必要时含游戏内《伤情手册》）。
- 未经明确要求**不 commit、不 push、不发布**。
