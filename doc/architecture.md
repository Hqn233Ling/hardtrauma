# 分层契约：数据 / 逻辑

> 目标：**改数据的人不碰逻辑，改逻辑的人不破数据**；同时给「以后要不要移植成插件/模组」留出一条清楚的切割线。
> 机器检查：`node tools/check-layers.mjs`（规则 7 条，带自测）。

## 一、两层

| 层 | 位置 | 内容 | 谁改它 |
| --- | --- | --- | --- |
| **数据** | `data/hardtrauma/{loot_table,recipe,dialog,predicate,tags,damage_type}` + `pack.mcmeta` | 物品定义、配方、界面文案、判定谓词、伤害类型与其标签 | 调数值/做物品/改文案的人 |
| **胶水** | `data/hardtrauma/advancement` | 触发器：事件 → 逻辑入口。**不是数据也不是逻辑**，它只是接线 | 加新事件的人 |
| **逻辑** | `data/hardtrauma/function/{core,event,state,action,view}` | 状态机、派生、结算、表现 | 改机制的人 |

数据层的目录名是**游戏规定**的（1.21 起单数），不能为了分层改路径；能改的只有 `function/` 下的结构。

## 二、逻辑的五个层

| 层 | 职责 | 可以 | 不可以 |
| --- | --- | --- | --- |
| **`core/`** | 引擎骨架：`load` / `unload` / `tick`（每刻分频）/ `second`（每秒结算）/ `regen`；`recalc/` 每秒对账；`player/` 生命周期与个人总开关 | 调度任何层（仅 `tick`、`second`）；创建/删除记分项；调 `state` | 除调度器外调 `event`（事件只能由进度触发） |
| **`event/`** | 事件入口：进度奖励落到这里。`hurt/` 36 个分发（掷部位 + 连锁）、`global/` 5 个全身性触发 + 宏 `add` | 调 `state`；调同层 | 调 `action`（事件不消耗物品）；直接写严重度（那是 `state` 的活） |
| **`state/`** | 状态与派生：72 个致伤单元、失血派生、进度演化、松脱、愈合、成瘾、疼痛、夹持、药水联动 | 读写分数与标签；播报状态变化；调同层 | 调 `action`（状态不能反向驱动道具结算）；创建/删除记分项；发放/消耗物品 |
| **`action/`** | 道具：`use_*`（触发入口）、`give_*`（调试发放）、各道具的部位结算 | 消耗/发放物品；调 `state` 与 `core/recalc` | 创建/删除记分项 |
| **`view/`** | 只读表现：`debug/report` 诊断读数 | 读分数、`tellraw` | **任何写操作**（改分数/标签/属性/物品/实体） |

### 依赖方向

```
core/tick  core/second          调度器，可调所有层
    │
    ├→ event ──→ state
    │              ↑
    ├→ action ─────┘          （action 调 state，反向禁止）
    │
    └→ view                    （view 只读，谁都不调它，它也不改状态）
```

一句话记忆：**事件往下推状态，道具往下推状态，状态只动自己，表现只读**。

## 三、新增东西时放哪

| 我要加 | 放哪 | 说明 |
| --- | --- | --- |
| 一件治疗物品 | `loot_table/items/` + `recipe/` + `dialog/`（要选部位时）+ `action/item/use_*` + `action/item/<物品>/*` | 物品身份标记走 `use_cooldown.cooldown_group`（见 `doc/injury-system.md` §7.1） |
| 一种新伤害类型 | `tags/damage_type/hit/*` 归入现成的伤型 × 区域组合；`minecraft/tags/damage_type/*` 按需 | 不改逻辑 |
| 一条新受伤触发 | `advancement/**`（判据）+ `event/**`（分发或结算） | 奖励函数只能指向 `event/`、`action/`、`core/player/` |
| 一条新的每秒结算 | `core/second.mcfunction` 里加一行，实现在 `state/**` | 要把 `tag=hqn.active` 过滤带上 |
| 一条新的派生/对账 | `core/recalc/**`，并在 `core/second` 或结算处调用 | 只读写分数与属性 |
| 一个新的诊断读数 | `view/debug/report.mcfunction` | 只许 `tellraw` 与读分数 |
| 新的记分项 / 标签 / storage | `core/load`（创建）+ `core/unload`（清理） | 用 `tools/check-unload-coverage.mjs` 验 |

## 四、机器检查（`tools/check-layers.mjs`）

| 规则 | 断言 |
| --- | --- |
| L1 | `view/**` 内不出现任何写命令（分数、标签、属性、物品、实体、效果、进度、`return run`） |
| L2 | `state/**` 与 `event/**` 不调用 `action/**` |
| L3 | `core/**`（`tick` / `second` 除外）不调用 `event/**` |
| L4 | `item modify` / `item replace` / `loot give|spawn|insert|replace` 只出现在 `action/**`（白名单：`core/player/first_join` 首入发书） |
| L5 | `scoreboard objectives add|remove` 只出现在 `core/**` |
| L6 | 进度的 `rewards.function` 只指向 `event/**`、`action/**`、`core/player/**` |
| L7 | `function/` 下只允许 `core` `event` `state` `action` `view` 五个目录，不许有散落文件 |

所有规则都写成「纯函数 + 正反样例自测」（`--selftest`）。**这是刻意的**：分层规则写错时最常见的表现是「匹配不上 → 全放行 → 打印 OK」，自测里每条规则都有必须报错的样例和必须放行的样例。

运行：

```powershell
node tools/check-layers.mjs --selftest
```

## 五、移植到插件 / 模组时的对应关系

数据侧原样保留（独立数据包），逻辑侧按层替换 —— 配套插件 `Hqn233Ling/packshelf` 走的就是「数据包独立、插件只负责安装」这条路：

| 本包 | Paper 插件 | Fabric / NeoForge 模组 |
| --- | --- | --- |
| `event/**`（进度 → 分发） | `EntityDamageEvent` / 物品事件 | `ServerLivingEntityEvents.AFTER_DAMAGE` / `UseItemCallback` |
| `state/**`（分数与派生） | 内存对象 + PDC 持久化 | `AttachmentType` + `ServerTickEvents` |
| `core/recalc/**`（属性对账） | `AttributeInstance` 修饰器 | `AttributeModifier(Identifier)` |
| `core/tick` / `core/second` | `runTaskTimer` | `ServerTickEvents.END_SERVER_TICK` + 秒级任务 |
| `action/**` | 物品事件 + `PersistentDataContainer` | 自定义 `Item` + 数据组件 |
| `view/**` | bossbar / actionbar / GUI | 服端 HUD 或客户端渲染 |
| 数据层的 `dialog` | 版本支持时用 dialog API，否则 inventory GUI | 原版 dialog 或自定义屏幕 |

移植时**不要**保留「每刻全量重算 + 记分板」这套实现细节；要保留的是它背后的不变式：**派生值只在 `state` 里算一次，其它层只读**。

## 六、不做的事

- 不为分层再拆命名空间（`hardtrauma` 保持单一命名空间：拆了只会让所有 `function` 调用变长，且游戏不认「包依赖」）。
- 不拆成两个数据包（跨包只靠同世界共存，加载顺序、版本同步、`load/tick` 归属都会变成新问题）。
- 不在 `action/**` 里写伤情规则 —— 道具只做「校核 + 调 `state` + 播报」。
- 不在 `state/**` 里播报与道具相关的提示（那属于 `action`），也不在 `state/**` 里发物品。

## 七、数值配置（`core/config`）

所有**记分板量**的可调数值只有一处来源：`function/core/config.mcfunction` 把它们写进 objective `ht.cfg`，逻辑层只引用 `#名字 ht.cfg`，不写裸数字。

| 类别 | 例子 | 在哪 |
| --- | --- | --- |
| 致伤严重度 | `#sev.light/medium/heavy/fatal` = 8/15/25/40 | config |
| 连锁概率与上限 | `#p.chain.*` = 10/25/50/90、`#chain.max` = 4 | config |
| 部位权重（加权和） | `#w.hd…#w.lr` = 20/30/10/10/15/15、`#w.total` | config |
| 疼痛权重 | `#wp.*` = **50**/30/10/10/15/15 | config |
| 落点累计边界 | `#cu.u.*` 20/60/80/100、`#cu.l.*` 50/100、`#cu.f.*` 16/44/54/64/82/100 | config |
| 阈值 | `#blunt.t1/t2` 30/70、`#inf.mild/severe` 30/70、`#blind.p1/p2` 5/15 | config |
| 换算 / 间隔 / 上限 | `#cap`、`#bleed.div`、`#pain.div`、`#sec.ticks`、`#grow.*`、`#max.base/div` | config |
| 治疗与后果 | `#bandage.burn`、`#cut.lac/ibl`、`#mend.*`、`#regen.wound`、`#addict.*` | config |
| 全身性伤型 | `#g.inf.zombie`… `#g.ibl.explosion` | config |
| **原版药水效果** | `effect give @s minecraft:poison 3 1 true` | **硬编码** |
| **属性修饰器 amount** | `attribute … modifier add … -0.1 add_multiplied_total` | **硬编码** |
| `/damage` 伤害量、粒子数、骰面 | `damage @s 1.25`、`{d:1.25,n:8}`、`random value 1..100` | **硬编码** |

两条注意：

1. **疼痛权重与加权权重不是同一张表**。`#wp.hd = 50`（疼痛，沿用旧实现）而 `#w.hd = 20`（生命上限 / 内出血 / 感染）。两处都保留原值，改的时候别混。
2. 骰面固定 `1..100`：`random value` 只吃字面量，所以概率一律写成「百分数」。

护栏：

```powershell
node tools/check-balance.mjs --selftest
```

B1 引用的必须有定义 / B2 定义的必须被引用 / B3 除 `core/config` 外不得写 `ht.cfg` / B4 宏参数里传的 holder 也必须已定义。四条都有正反样例自测。