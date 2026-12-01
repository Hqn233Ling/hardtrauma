# HardTrauma

面向 Minecraft Java 版的医疗与损伤数据包：六部位 × 三种伤型、失血、内出血、感染、骨折与急救物品。

> **状态：P1–P4 已实现，反馈层已实现。** 受击致伤、失血派生、上限派生与伴随状态、绷带 / 手术剪刀 / 夹板 / 止血钳 / 止血带 / 消毒剂的部位选择弹窗、骨折与松脱、原版药水联动、诊断 HUD、疼痛与疼痛检定、药物系统（吗啡 / 抗生素 / 血袋 + 物资包 + 随军药剂师）、听觉反馈（心跳 / 呼吸）与自言自语均已可用。**休克 / 意识方向已从计划中删除**（理由见 `doc/injury-system.md` §11）。细节见 [`doc/injury-system.md`](doc/injury-system.md)。

> **版本线**
> | 分支 | 游戏版本 | 数据包格式 | 状态 |
> | --- | --- | --- | --- |
> | [`main`](https://github.com/Hqn233Ling/hardtrauma/tree/main) | **26.3** | 121 | **现行开发线**，新功能只进这里 |
> | [`legacy/26.2`](https://github.com/Hqn233Ling/hardtrauma/tree/legacy/26.2) | 26.2 | 107 | **已停止更新**，仅存档 / 回滚用；26.3 的改动不会回合（对应标签 `26.2-final`） |

## 环境与安装

| 项目 | 值 |
| --- | --- |
| 游戏版本 | 26.3（Java 版） |
| 数据包格式 | `min_format: [121, 0]`，`max_format: 121` |

把整个目录放进存档的 `datapacks/hardtrauma/`，进世界时自动跑 `hardtrauma:load`（或手动 `/reload`）。

## 目录结构

```
pack.mcmeta                          元信息
data/hardtrauma/function/            ← 逻辑层（五层，依赖只能自上而下）
  core/                              引擎骨架：load / unload / tick / second / regen
    recalc/                          每秒对账：sum、max、ibl_attr、blunt(+_apply)、bandage、frac、splint、effect
    player/                          初始化、死亡检测与重置、首入发书、个人总开关 on/off
  event/                             事件入口（由进度触发；不消费物品）
    hurt/<伤型>/<区域>/<档>          36 个落点分发（掷区域内部位 + 连锁）
    global/<伤型>/<事件>             5 个全身性触发结算 + 宏 add
  state/                             状态与派生（写分数/标签，每秒演化）
    hurt/<部位>/<伤型>/<档>          72 个致伤单元（只写一个严重度）
    bleed/                           失血派生、按档扣血、施加伤害
    progress/  regen/                30 秒推进的两条进度、伤口自愈
    bandage/  splint/                包扎收口、夹板退钝器
    tear/                            撕裂扯松包扎、钝器震松夹板
    effect/                          原版药水联动
    hemostat/                        夹持锚点、每刻比对、移动解除、施治时按部位解钳
    addict/  pain/  frac/            成瘾、疼痛派生与检定、骨折触发与愈合
  action/                            道具层（唯一可消耗 / 发放物品）
    item/                            use_*（触发）、give_*（调试发放）、bandage/、scissors/、scissors/cut/、splint/、hemostat/（结算）
  view/                              只读表现
    debug/report                     诊断读数
data/hardtrauma/advancement/         触发器（数据↔逻辑的胶水）：hurt/ 36 + global/ 5 + 物品使用 + 首次进入
data/hardtrauma/tags/damage_type/    伤型 × 区域组合标签（9 条）+ 全身触发 3 条（melee / sonic_boom / explosion）
data/hardtrauma/dialog/              部位选择弹窗（bandage / scissors / scissors_cut / splint / hemostat）
data/hardtrauma/predicate/effect/    药水在场判定（3 条）
data/hardtrauma/predicate/player/    下蹲判定（1 条，剪刀切窗用）
data/hardtrauma/damage_type/         失血伤害类型
data/hardtrauma/loot_table/items/    物品权威定义（8 个）
data/hardtrauma/recipe/              物品配方（10 个：9 件道具 + 羊毛→线）
data/minecraft/tags/                 挂载 core 的 load / tick / unload 与伤害类型标签
doc/                                 设计规格、分层契约与实现约定
tools/                               五个检查脚本 + 村民交易生成脚本（gen-medic-villager）
```

分层契约与新增文件的落位规则见 [`doc/architecture.md`](doc/architecture.md)；机器检查为 `node tools/check-layers.mjs`。**所有记分板数值（严重度 / 概率 / 权重 / 阈值 / 间隔）只在 [`core/config.mcfunction`](data/hardtrauma/function/core/config.mcfunction) 写一次**，逻辑层只引用 `#名字 ht.cfg`，护栏为 `node tools/check-balance.mjs`（契约见 architecture.md §七）。

## 已实现的功能

- **受击致伤**：伤害类型 → 伤型 + 落点区域 → 伤害分档 → 区域内部位加权掷点；爆炸同时造成钝器与撕裂。
- **受伤连锁**：一次受伤分发完后按档位概率（轻 10% / 中 25% / 重 50% / 致命 90%）**再分发一次** —— 部位重新随机，可能多伤一处；命中还能继续连锁，单次受伤事件最多额外 4 次（`ht.chain`，每秒清零）。
- **全身性伤型**：不分部位的一次性伤害直接给六个部位加同一个值 —— 僵尸类近战命中全身感染 +4、蜘蛛命中 +3；监守者声波全身内出血 +20、监守者近战 +8、贴脸爆炸（`taken ≥ 4`）+8。与按部位结算的部位伤并存（一口僵尸咬同时留下「左臂撕裂伤 +8」和「六部位感染 +4」）。
- **失血**：`撕裂伤 ÷ 5` → 部位速率 → 全局速率，每 5 秒分档扣血；包扎压制速率。
- **内出血 / 感染**：每 30 秒累积，按比例 / 绝对值压低血量上限，并挂对应减益；两条都会自增长（每 5 秒 >0 时 ×1.5 / ×1.1，封顶 100），不治疗只会越来越重。
- **部位后果**：腿钝器降移速，臂钝器降攻速与触及，头钝器间歇失明；四肢骨折压到三成。
- **急救**：绷带（止血 + 烧伤 −10 + 撕裂伤每秒 −1 收口）、手术剪刀（站立拆绷带与夹板；下蹲切开引流：该部位内出血清零、撕裂伤 +60）、夹板（固定骨折，120 秒痊愈）、止血钳（夹住一处，该部位暂不计失血伤害，位置一变全部解除；用绷带 / 夹板 / 剪刀处理某部位时会先取下该部位的夹钳）。
- **状态会掉**：包扎遇撕裂伤、夹板遇钝器伤，各有 50% 概率松脱。
- **原版联动**：生命恢复退内出血与撕裂伤、抗性提升退钝器伤、抗火退烧伤，各每秒 1 点。
- **成瘾**：`ht.addict` 取值 −100 ~ 100；> 0 每秒 +2、≤ 0 每秒 −1，出界钳回。> 0 每秒视角随机偏移（左右 ±2°、上下 ±1°），> 40 反胃，> 80 凋零 I。
- **伤害吸收**：带 `absorption` 的玩家不受钝器伤减益影响 —— 受击结算末尾立即清掉钝器修饰器，吸收期间每秒对账也不重挂；吸收消失后自动恢复。
- **金浆果**：甜浆果 + 金粒（原型发光浆果）。食用给伤害吸收 I 300 秒并 ht.addict +80（封顶 100）；喝牛奶 ht.addict −50（原版牛奶同时清空全部效果）。
- **疼痛**：`ht.pain` 取值 0 ~ 100，由 6 部位 × 3 伤型共 18 个伤情单元加权求和派生（部位权重与上限同一套，伤型 钝器 1 / 撕裂 2 / 烧伤 2，加权和 ÷250 上取整），每秒随伤口重算，不是累积量。疼痛越高越容易失手：手术剪刀的两套窗口（拆包扎、下蹲切割）都在选定部位后过一次检定，失败率 = 疼痛 ÷ 2（%），失手则这一处什么都不做，可以立刻重试。
- **随军药剂师**：卖物资包与原版成品药水，物资包右键拆开才是真实道具。生成方式有两条：管理员 `/function hardtrauma:action/villager/spawn_medic`（32 格去重），或**流浪商人出现时自动替换**（以商人为中心 64 格内没有药剂师才换）。
- **自言自语**：受伤、感染、戒断、濒死时会冒出一两句内心话（actionbar 逐字），台词库在 `core/voice/library`，改台词只改那一个文件。
- **测试面板**（op）：`/function hardtrauma:core/debug/panel` 打开分页对话框 —— 一键发全套道具、切换健康状态（失血 / 内出血 / 感染 / 疼痛 / 濒死 / 戒断 / 全拉满）、清空基线、查看诊断。
- **诊断**：`/function hardtrauma:view/debug/report` 或诊断手册，只读列出六部位读数、疼痛与当前状态。
- **上手引导**：首次进入自动发一本《伤情手册》（20 页，tick 进度触发，只发一次）与一本诊断手册；手册每页控制在约 200 半角单位内，保证书里能整页显示。
- **个人总开关**：只有带玩家标签 `hqn.active` 的人参与状态计算（新玩家默认带上）。`tag @s remove hqn.active` 即冻结该玩家：伤情数据全部保留、属性修饰器一次性摘掉、不再新记伤、用掉的道具**照常消耗但不生效**；`execute as <玩家> run function hardtrauma:core/player/on` 恢复。详见文档 §12。

## 调试入口

| 命令 | 作用 |
| --- | --- |
| `/function hardtrauma:view/debug/report` | 打印六部位读数（需 `ht.diag` 标签，手册会自己加） |
| `/function hardtrauma:action/item/give_bandage` | 给一份绷带 |
| `/function hardtrauma:action/item/give_diagnostic` | 给一本诊断手册 |
| `/function hardtrauma:core/player/first_join` | 手动补发一本《伤情手册》 |
| `/scoreboard players set @s ht.addict 60` | 直接设成瘾值（测阈值：>40 反胃、>80 凋零） |
| `/scoreboard players set @s ht.pain 60` | 直接设疼痛值（测剪刀失手与 HUD 读数，下一秒会被重算覆盖） |
| /function hardtrauma:action/item/give_golden_berry | 给一颗金浆果（伤害吸收 + 成瘾 +80） |
| `/function hardtrauma:action/item/give_hemostat` | 给一把止血钳（测夹持与移动解除） |
| `/execute as <玩家> run function hardtrauma:core/player/off` | 冻结该玩家的伤情系统（数据保留，摘掉全部修饰器） |
| `/execute as <玩家> run function hardtrauma:core/player/on` | 解冻并按现有伤情立刻复算 |

## 配套插件（另一个仓库）

数据包本身**不需要插件**：直接放进存档的 `datapacks/` 就能用。

如果想让服务端「按链接抓取数据包」，用配套插件 **PackShelf**（Paper 26.3，作者 Hqn）：
[`Hqn233Ling/packshelf`](https://github.com/Hqn233Ling/packshelf)。安装方式是

```
/packshelf pack fetch https://github.com/Hqn233Ling/hardtrauma --as hardtrauma
/packshelf pack enable hardtrauma      # 第二步才写入世界
```

注意：本包含 `dialog` 等注册表，安装/更新后**必须完整重启**服务端（`/reload` 不会让它们生效）。

## 文档

- [`doc/injury-system.md`](doc/injury-system.md) — 机制设计规格（数值、修饰器、判定链）
- [`doc/conventions.md`](doc/conventions.md) — 实现约定（物品副本以 loot_table 为准、卸载登记、例行检查）
- [`doc/github-upload.md`](doc/github-upload.md) — 发布到 GitHub 的流程

## 说明

系统整体是**隐性机制**：不接管 HUD，玩家能直接感知的只有血量上限（心数）、移速 / 攻速 / 触及的细微变化、间歇失明与失血粒子；具体数值要靠诊断手册查。
