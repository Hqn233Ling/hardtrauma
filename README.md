# HardTrauma

一个面向 Minecraft Java 版的数据包，目标是为游戏加入**较真实的医疗系统与损伤管理**。

> **状态：早期骨架。** 目前只有数据包结构与函数入口，具体机制尚未实现。

## 目标玩法（规划中）

- **分部位损伤**：头部、躯干、四肢分别记录伤情，而非单一血条
- **出血与休克**：持续失血累积为失血性休克，视线模糊、行动迟缓直至昏迷
- **感染与化脓**：伤口未处理会感染，随时间恶化
- **创伤类型**：骨折、内出血、烧伤、刺伤等
- **急救与治疗**：止血带 → 压迫止血 → 夹板固定 → 缝合 → 输血 → 手术

## 环境要求

| 项目 | 值 |
| --- | --- |
| 游戏版本 | 1.21.9+ |
| 数据包格式 | `min_format: [107, 1]`，`max_format: 107` |

## 安装

把本仓库整个目录放进存档的 `datapacks/` 下：

```
<存档目录>/datapacks/hardtrauma/
```

然后在游戏内执行 `/reload`。进入世界时会自动运行 `hardtrauma:load`。

## 目录结构

```
pack.mcmeta                                 数据包元信息
data/hardtrauma/function/load.mcfunction    加载入口（当前为空）
data/hardtrauma/function/tick.mcfunction    每刻循环（当前为空）
data/hardtrauma/function/unload.mcfunction  卸载清理（当前为空）
data/minecraft/tags/function/load.json      挂载 load 函数
data/minecraft/tags/function/tick.json      挂载 tick 函数
doc/README                                  设计文档（待填）
```

## 开发状态

- [x] 数据包骨架与函数入口
- [ ] 伤情数据模型（分部位、分损伤类型）
- [ ] 出血与失血性休克
- [ ] 感染与恶化
- [ ] 骨折与固定
- [ ] 治疗物品与手术流程
- [ ] 医疗界面（`dialog` / Boss 栏提示）

## 文档

- [`doc/github-upload.md`](doc/github-upload.md) — 手动把本项目发布到 GitHub 的完整流程、日常提交推送与常见问题

## 说明

机制部分尚未开始，后续补充。
