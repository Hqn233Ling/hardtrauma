# HardTrauma

一个面向 Minecraft Java 版的数据包，目标是为游戏加入**较真实的医疗系统与损伤管理**。

> **状态：P3 致伤判定已接入。** 六部位 × 三伤型严重度、内出血/感染两条进度、上限派生与伴随效果、真实受击致伤（伤型分派 + 伤害分档 + 部位加权随机）、失血速率派生、绷带弹窗选部位均可用；骨折与其余治疗物品尚未开始。

## 目标玩法（规划中）

- **分部位损伤**：头部、躯干、四肢分别记录伤情，而非单一血条
- **出血与休克**：持续失血累积为失血性休克，视线模糊、行动迟缓直至昏迷
- **感染与化脓**：伤口未处理会感染，随时间恶化
- **三种伤型**：钝器 / 撕裂 / 烧伤，每个部位各自记严重度，互不覆盖
- **两种系统性后果**：内出血按比例压低血量上限并附带虚弱/缓慢，感染按绝对值压低上限并附带反胃/中毒
- **骨折**：由玩家 tag 独立管理，不参与上面的数值系统
- **急救与治疗**：止血带 → 压迫止血 → 夹板固定 → 缝合 → 输血 → 手术

## 环境要求

| 项目 | 值 |
| --- | --- |
| 游戏版本 | 26.2（Java 版） |
| 数据包格式 | `min_format: [107, 1]`，`max_format: 107` |

## 安装

把本仓库整个目录放进存档的 `datapacks/` 下：

```
<存档目录>/datapacks/hardtrauma/
```

然后在游戏内执行 `/reload`。进入世界时会自动运行 `hardtrauma:load`。

## 目录结构

```
pack.mcmeta                                  数据包元信息
data/hardtrauma/function/                    函数
  load.mcfunction                            加载：创建记分板目标
  tick.mcfunction                            每刻：初始化、死亡检测、时间分频
  second.mcfunction                          每秒：出血结算、判死、冷却
  unload.mcfunction                          卸载：清空全部全局状态
  player/  recalc/  bleed/  hurt/  item/  debug/  分组子函数
                                                  hurt/<伤型>/<区域>/<档>：36 个落点分发
                                                  hurt/<部位>/<伤型>/<档>：72 个致伤单元
data/hardtrauma/advancement/                 触发器（受伤分档、物品使用）
data/hardtrauma/advancement/hurt/            致伤进度（伤型 × 区域 × 伤害档，36 个）
data/hardtrauma/damage_type/bleeding.json    失血伤害类型
data/hardtrauma/dialog/bandage.json           绷带的部位选择弹窗（multi_action）
data/hardtrauma/tags/damage_type/hit/        伤型 × 区域归类：<伤型>_<区域>，9 条
data/hardtrauma/loot_table/items/            物品样本（权威定义）
data/hardtrauma/recipe/bandage.json          绷带配方
data/minecraft/tags/function/                挂载 load / tick / unload
data/minecraft/tags/damage_type/             伤害类型标签
doc/                                         设计文档与实现约定
```

## 开发状态

- [x] 数据包骨架与函数入口
- [x] P1：出血与绷带
- [x] P1：死亡重置
- [x] 诊断手册（调试用，需 `ht.diag` 标签）
- [x] P2：六部位 × 三伤型严重度
- [x] P2：内出血 / 感染两条进度与上限派生
- [x] 指标转储与上限预测（`/function hardtrauma:debug/report`）
- [x] P3：致伤判定（伤害来源 → 伤型/伤害档 → 加权随机部位）
- [x] P3：失血速率的部位化派生（`lac ÷ 5` → 部位失血 → Σ 全局，`ht.stop` 可压制）
- [x] 绷带改为消费后弹窗选部位（清空该部位的撕裂伤与失血）
- [ ] P3：骨折与固定
- [ ] P4：抗生素、清创、手术、输血
- [ ] P5：休克与 HUD

## 文档

- [`doc/injury-system.md`](doc/injury-system.md) — 医疗与损伤系统的机制设计规格
- [`doc/conventions.md`](doc/conventions.md) — 实现约定（物品副本、卸载登记等）
- [`doc/github-upload.md`](doc/github-upload.md) — 手动把本项目发布到 GitHub 的完整流程、日常提交推送与常见问题

## 说明

P1 目前是**隐性机制**：不修改 HUD，玩家能感知到的只有血量上限（心数）变化与失血粒子。
