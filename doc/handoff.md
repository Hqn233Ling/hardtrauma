# hardtrauma 数据包 · 跨会话交接

> 只记「下一位不看历史记录也能接着干」的信息。规格看 `doc/injury-system.md`，约定看 `doc/conventions.md`。

## 目标

Minecraft Java **26.3** 写实伤情系统数据包（失血 / 内出血 / 感染 / 骨折 / 疼痛 / 成瘾 + 治疗道具）。验收标准：`/reload` 无报错、数据包行为与 `doc/injury-system.md` 描述一致、玩家侧没有「静默不生效」。

## 当前状态（本地已验证）

| 项 | 值 |
| --- | --- |
| 项目根（**唯一权威**） | `D:\Minecraft\.minecraft\versions\26.3-Fabric 0.20.1\saves\hardtrauma_datapack\datapacks\hardtrauma` |
| 版本 / 格式 | MC 26.3；`pack.mcmeta` = `min_format [121,0]` / `max_format 121`（无 `pack_format` 键） |
| 文件数 | 326（不含 `.git`） |
| git | HEAD `8a28422`（26.3 全部改动已提交并推送到 `origin/main`），工作区干净 |
| 远程 | `https://github.com/Hqn233Ling/hardtrauma`（**private**）；版本线见下 |

| 分支 / 标签 | 游戏版本 | 格式 | 状态 |
| --- | --- | --- | --- |
| `main` | **26.3** | 121 | 现行开发线 |
| `legacy/26.2`（标签 `26.2-final`） | 26.2 | 107 | **已停止更新**，仅存档/回滚，README 顶部有归档横幅 |

最近五轮改动（均已本地验证，**服务器 `/reload` 未复验**）：

1. **道具使用判定**：`custom_data` 精确匹配换成 `minecraft:use_cooldown.cooldown_group = hardtrauma:<item>` 标记（13 个物品定义 = 7 loot + 6 recipe，7 个 `use_*` 进度）。
2. **个人总开关**：玩家标签 `hqn.active`（`player/init` 默认给）；`player/off` 摘掉全部 53 个属性修饰器、`player/on` 复算；关闭期间不结算、不记新伤、道具退还。
3. **受伤连锁**：36 个分发函数末尾按档位概率（轻 10% / 中 25% / 重 50% / 致命 90%）**重新掷部位**再施加一次，可连锁；`ht.chain` 上限额外 4 次，`second` 每秒清零。
4. **施治解钳（按部位）**：新增宏函数 `hemostat/release`（`{part,name}`），绷带 6 + 夹板 4 + 剪刀拆包扎 6 共 16 个结算函数在**守卫/疼痛检定之后**调用，只摘该部位的 `ht.hemo.<部位>`，六处都不剩时连汇总 `ht.hemo` 一起摘掉（否则 tick 还每刻比对位置）；`hemostat/clear`（移动即全解）保持不变。剪刀的**切割引流窗口不解钳** —— 钳子正压在这一处，切开不该突然飙血。
5. **全身性伤型（不分部位）**：新增宏函数 `global/add`（`{kind,amount,label,stat}`，六部位同加 + 即时封顶 + `recalc/effect` + 播报）与 5 条进度：`global/infect/zombie`（僵尸类近战 `inf+4`）、`global/infect/venom`（蜘蛛 `inf+3`）、`global/ibl/warden_sonic`（声波 `ibl+20`）、`global/ibl/warden_melee`（守卫近战 `ibl+8`）、`global/ibl/explosion`（`taken≥4` 的爆炸 `ibl+8`）+ 3 条新伤害标签 `tags/damage_type/global/{melee,sonic_boom,explosion}`。**26.3 的字段位置**：`taken`/`dealt` 在 `damage` 下，`tags`/`source_entity`/`direct_entity`/`is_direct` 在 **`damage.type` 里面**（照原版 `adventure/overoverkill` 抄）；实体谓词用组件式映射 `{"minecraft:entity_type": [...]}`（26.2 起 `type` 改名 `entity_type`、键带命名空间）。

## 关键决策

- 道具身份不放 `custom_data` —— 原因：组件谓词只能整值精确比较，`custom_data` 是公共容器，多一个键就静默失灵；改用 `use_cooldown.cooldown_group`（独占标量）。`custom_data` 保留给其它逻辑读，不再参与判定。
- 连锁放在**分发层**（`hurt/<伤型>/<区域>/<档>`）而不是单元层 —— 原因：需求是「重新随机部位」；放单元层会变成同一部位重复叠加，且与「重掷部位」语义不符。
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
& 'C:\Users\Ling\.dsh\skills\datapack-development\scripts\lint-mcfunction.ps1' -Root $root -Quiet  # 期望：OK - no problems found
```

再用 minecode 的 `check_pack_structure`（`version: '26.3'`）应得 `files_scanned 326 / issue_count 0`；改 JSON 后跑一次全树 `JSON.parse`。命令语法用 `validate_command` 逐条验，**不要**用它验 JSON 结构。

## 未完成 / 下一步

1. ~~提交改动~~ —— 已完成：`8a28422` 提交并推送到 `origin/main`；26.2 归档在 `legacy/26.2` + 标签 `26.2-final`。**以后仍未明确要求就不要自动 commit/push。**
2. `doc/github-upload.md` 第 **41**、**145** 行仍是旧路径 `…\26.3\saves\新的世界\…`，迁移后已失效，待改成新根。
3. 服务器复验：把包拷到服务器 `datapacks/` 后 `/reload`，确认无 `Failed to load registries`（上次修的是 36 个 hurt 进度的 `type.tags[].id` 缺 `#`）。
4. 26.2 副本（`…\26.2-Fabric 0.19.3\…`）是**未提交的脏工作树**，内容已归档为 `legacy/26.2`；它是回滚源，暂不动。
5. **实机复验两条行为假设**：① 五个 `global/*` 进度确实触发（`/damage @s 4 minecraft:mob_attack by <僵尸>`）；② 举盾完全格挡时 `taken = 0`、不传染。
6. 可选：连锁上限 4 次（致命 90% 时 2/3 概率触顶）若想更长尾巴，把 36 个分发函数里的 `matches 4..` 调大。
7. 可选：`use_cooldown` 附带 1 刻冷却；若想完全无副作用，可试 `seconds: 0.0`（未验证）。

## 坑

- **静默失败类**：组件谓词/进度条件写错不报错，只是永不匹配。改完必须看「配对/未登记」这类**计数**，不能只看退出码。
- 伤害类型标签引用：进度的 `type.tags[].id` 必须写 `"#hardtrauma:hit/<family>_<part>"`，少了 `#` 整个注册表加载失败（会连带 3 条原版标签报错，属级联）。
- `execute if items … [custom_data~{…}]` 这类命令侧谓词支持部分匹配，但**进度/战利品的组件谓词不支持**，两者不可混用。
- PowerShell 5.1：`Get-Content | ConvertFrom-Json` 会因 ANSI 解码出乱码/报错；写文件用 `[System.IO.File]::WriteAllText(..., UTF8Encoding($false))`，读写保持 LF、无 BOM。
- 宏（`$(…)`）不能交给 `validate_command`，只能靠 `function … with …` 实跑。
- 正则批量改数值前先确认锚点唯一：本会话就曾把分发函数的第一条落点区间误改，靠 `git show HEAD:<file>` 整体重建才修好。

## 用户偏好（硬约束）

- 报告用**简洁技术中文**，先给结论、再给依据（命令与期望输出）。
- **只探测指定范围**，不要为了一处改动重读整个项目。
- 改动后同步 `README.md` / `doc/injury-system.md`（必要时含游戏内《伤情手册》）。
- 未经明确要求**不 commit、不 push、不发布**。
