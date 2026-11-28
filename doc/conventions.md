# 实现约定

本文件记录项目的硬性约定。改动机制前先读这里。

---

## 1. 物品副本冲突：以 `loot_table` 为准

数据包新增的物品可能在两处存在副本：

| 位置 | 角色 |
| --- | --- |
| `data/hardtrauma/loot_table/items/<id>.json` | **权威定义** |
| `data/hardtrauma/recipe/<id>.json` | `result.components` 内联副本 |

配方**无法引用战利品表**，所以只要一个物品既有配方又有模板，组件就必然存在两份。冲突时的处理：

> **以 `loot_table` 为准**，把 `recipe` 里的 `components` 改成与之一致。

发放物品统一走战利品表，不要在命令里内联长组件串：

```mcfunction
loot give @s loot hardtrauma:items/bandage
```

当前受此约定约束的物品：

| 物品 | loot_table | recipe |
| --- | --- | --- |
| 绷带 | `items/bandage.json` | `recipe/bandage.json` |
| 草药 | `items/herb.json` | `recipe/herb.json` |
| 手术剪刀 | `items/scissors.json` | `recipe/scissors.json` |
| 夹板 | `items/splint.json` | `recipe/splint.json` |
| 诊断手册 | `items/diagnostic.json` | 无（不通过合成获取） |

改动任一物品时，先改 `loot_table`，再同步 `recipe`。

一致性由脚本校验，改动后跑一次：

```bash
node tools/check-item-sync.mjs
```

退出码 0 表示全部一致，1 表示存在不一致并会打印差异字段。修改物品配置后应把它当作提交前的例行检查。

---

## 2. 卸载必须登记

新增任何 `objective` / `tag` / `storage` / `team` / `bossbar`，必须同步登记到 `data/hardtrauma/function/core/unload.mcfunction`。

原因：实体标签无法通配匹配，只能逐个写出；漏登记就是永久残留。文件头已写有同样的提醒。

单个实体或方块自身携带的数据不在清理范围内。

由脚本审查，改动后跑一次：

```bash
node tools/check-unload-coverage.mjs
```

它扫描 `data/hardtrauma/function/` 下所有函数的创建点（`scoreboard objectives add`、`tag … add`、`execute store … storage`、`data merge/modify storage`、`team add`、`bossbar add`），与 `core/unload.mcfunction` 的清理点比对。`storage` 路径按前缀覆盖判断——删 `args` 视为覆盖 `args.hp`。

包外授予的标签（例如由管理员手动 `/tag` 加的 `ht.diag`）会列为「包内未创建」提示，不算失败。

---

## 3. 跨刻状态先推演再落盘

涉及「首次 / 后续」或任何跨刻状态时，先用脚本把状态转移跑一遍，再翻译成 mcfunction。

理由：mcfunction 靠肉眼推演递减、累加、重置顺序极不可靠，而错误表现为「静默不生效」，没有行号可查。

---

## 4. 例行检查

改动数据包后跑这三条，均返回 0 才算通过：

```bash
node tools/check-item-sync.mjs        # 第 1 条：recipe 与 loot_table 副本一致
node tools/check-unload-coverage.mjs  # 第 2 条：unload 清理覆盖所有创建点
node tools/check-layers.mjs           # 分层契约（见第 5 条）
node tools/check-balance.mjs          # 数值配置引用完整（见第 5 条）
```

三者只做静态扫描，不能替代进游戏实测。

---

## 5. 新文件必须落在对应层

`data/hardtrauma/function/` 下只有五个目录：`core/` `event/` `state/` `action/` `view/`，职责与依赖方向见 [`architecture.md`](architecture.md)。加之前的判断顺序：

1. 由**外部事件**触发（进度、道具使用）→ `event/` 或 `action/`；
2. 是**状态或派生**（读写分数/标签、每秒演化）→ `state/`；
3. 是**每刻/每秒骨架、对账、生命周期** → `core/`；
4. **只读并显示** → `view/`。

`node tools/check-layers.mjs --selftest` 会同时验规则本身的正反样例；改规则必须先跑它。
