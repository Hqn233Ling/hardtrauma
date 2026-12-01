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
| 止血钳 | `items/hemostat.json` | `recipe/hemostat.json`（铁锭 ×2 对角） |
| 止血带 | `items/tourniquet.json` | `recipe/tourniquet.json`（皮革 + 线 ×2） |
| 诊断手册 | `items/diagnostic.json` | `recipe/diagnostic.json`（下界之星） |
| 金浆果 | `items/golden_berry.json` | `recipe/golden_berry.json` |
| 消毒剂 | `items/antiseptic.json` | `recipe/antiseptic.json`（蜂蜜瓶 + 萤石粉） |
| 吗啡 | `items/morphine.json` | 无（只能从村民购买） |
| 血袋 | `items/blood_bag.json` | 无（只能从村民购买） |
| 抗生素 | `items/antibiotic.json` | 无（只能从村民购买） |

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

改动数据包后跑这五条，均返回 0 才算通过：

```bash
node tools/check-item-sync.mjs        # 第 1 条：recipe 与 loot_table 副本一致
node tools/check-unload-coverage.mjs  # 第 2 条：unload 清理覆盖所有创建点
node tools/check-layers.mjs           # 分层契约（见第 5 条）
node tools/check-balance.mjs          # 数值配置引用完整（见第 5 条）
node tools/check-macros.mjs           # 宏行 `$` 规则（见第 6 条）
```

五者只做静态扫描，不能替代进游戏实测。

---

## 5. 新文件必须落在对应层

`data/hardtrauma/function/` 下只有五个目录：`core/` `event/` `state/` `action/` `view/`，职责与依赖方向见 [`architecture.md`](architecture.md)。加之前的判断顺序：

1. 由**外部事件**触发（进度、道具使用）→ `event/` 或 `action/`；
2. 是**状态或派生**（读写分数/标签、每秒演化）→ `state/`；
3. 是**每刻/每秒骨架、对账、生命周期** → `core/`；
4. **只读并显示** → `view/`。

`node tools/check-layers.mjs --selftest` 会同时验规则本身的正反样例；改规则必须先跑它。

---

## 6. 宏行规则

mcfunction 的宏只有两条规则，违反任何一条都是**整函数加载失败**，而且报错不指向具体行：

| 规则 | 正确 | 错误 |
| --- | --- | --- |
| 以 `$` 开头的行**必须**含 `$(变量)` | `$give @s $(item) 1` | `$say hello` |
| 含 `$(变量)` 的行**必须**以 `$` 开头 | `$say $(x)` | `say $(x)` |

注释行（`##`）不受约束，可以在注释里随便写 `$`。

由 `node tools/check-macros.mjs` 审查（自测 `--selftest`），它还会拦「未闭合的 `$(`」与「`$()` 空变量名」。

**脚本查不到的一点**：宏变量必须在调用点传齐（`function … with entity|storage`），少传就是静默失败。新增宏函数时记得同步调用点。

物资包就是按这套规则写的示例：`action/item/use_kit` 用 `with entity @s SelectedItem.components."minecraft:custom_data"` 把物品里的 `kit`（战利品表路径）喂给 `use_kit_macro`；物资包本体不含任何目标物品组件，所以加一种包不需要新文件。

---

## 7. 物资包与村民交易

村民的 `Offers.Recipes[].sell` 必须内联完整物品组件，而真实组件已经在 `loot_table` 里。为了不产生第三份副本：

- 村民只卖**物资包**：`minecraft:clock` + `item_model: bundle` + `custom_data{hardtrauma:"kit", kit:"<战利品表 id>"}`；
- 物资包**不可合成**，也不在 `loot_table/items` 里留模板；
- 召唤函数由 `tools/gen-medic-villager.mjs` 生成，改价 / 改货改脚本后重跑，**不要手改 `.mcfunction`**；
- `node tools/check-item-sync.mjs` 会校验交易里出现的每个 `kit` 路径都真有对应战利品表。

生成脚本一次产出四个函数（**都不要手改**）：

| 文件 | 作用 |
| --- | --- |
| `core/villager/place_medic` | 裸召唤（在调用者位置） |
| `action/villager/spawn_medic` | 管理员入口，32 格去重 |
| `core/villager/convert_trader` | 把一名流浪商人替换成药剂师 |
| `core/villager/trader_watch` | 每秒扫描：64 格内无药剂师时转换商人（自然生成入口） |

---

## 8. SNBT 与文本组件

实体 NBT 里的文本组件**直接写复合标签，不要在外面套引号**：

```mcfunction
# 对
summon minecraft:villager ~ ~ ~ {CustomName:{"text":"随军药剂师","color":"gold"}}

# 错（把整个组件当成一个字符串）
summon minecraft:villager ~ ~ ~ {CustomName:'{"text":"随军药剂师","color":"gold"}'}
```

套引号不会报错，但会变成「字符串形式的 JSON」，颜色之类全部失效、还容易在引号里二次转义出错。
同理，物品侧的 `minecraft:item_name` / `minecraft:custom_name` 在组件语法里也是直接写复合标签（`{text:"…",color:"gold"}`），不要写成字符串。

## 9. 逐字显示工具（actionbar 打字机）

给「自言自语」这类文字表现用的前置件：传一段**纯文本**，在 actionbar 上逐字弹出。

```mcfunction
data modify storage hardtrauma:type pending set value "左臂：包扎被扯松了。"
execute as @s run function hardtrauma:state/typewriter/start
```

之后 `core/tick` 会自动按 `#tw.speed`（默认 4 tick/字，约每秒 5 字）推进，
结束自动收尾；收到一半被新台词顶掉、或玩家退出，`unload` 会清掉 storage。

实现要点：

- 切片用 `data modify … set string <源> <路径> 0 <n>`，**按字符**（不是字节）切，中文安全；
- `n` 由 `#tw.n` 计数，通过 `execute store result storage … n int 1` 写进 storage 供宏 `$(n)` 使用；
- **越界会报错**（success = 0），这就是「文本结束」的判据，不需要单独算长度；
- ⚠️ 每步必须先 `data remove storage … shown`：`data modify` 只在**值真的改变**时才算 success，
  否则文本里出现重复字（「啊啊啊」）时第二次切片值没变，会被误判成结束；
- ⚠️ 推进必须门控在「有人正在说话」上（`if entity @a[tag=ht.tw.show]`），
  否则打字机在没有接收者时也会空转，外部手动调用会看到 `#tw.n` 每次跳 2；
- **渲染方式**：不要用 `{"nbt":"shown","storage":…}` —— 它对 StringTag 按 SNBT 渲染，
  会显示成「带引号的绿色值」，且颜色不受组件样式控制。
  正确做法是宏替换后拼成普通 text 组件：
  `$execute as @e[tag=ht.tw.show,type=minecraft:player] run title @s actionbar {"text":"$(shown)","color":"gray","italic":true}`
  代价：台词不能含 ASCII 双引号或反斜杠（会破坏命令 JSON），由 `check-balance` 的 **B14** 拦。
- **作用域与防串台**：同一时间只播一段。`start` 里先判归属 ——
  正在播别人的台词就整句丢弃（**pending 不提交，text 不会被覆盖**），正在播自己的才替换。
  这也是「必须先写 pending、由 start 提交」的原因：若调用方直接写 text，被拒的那句话已经把
  正在播的人的台词换掉了，等于串台。

文件：`state/typewriter/{start,step,slice,finish}.mcfunction`（放在 `state` 层而不是 `view`，
因为它要写分数、标签与 storage，`view` 层按 L1 只读）。

---

## 10. 音效与反馈约定

反馈分三层，**不要只写文字**：动作有声音、状态有感官、危险有语言。

| 层 | 手段 | 约定 |
| --- | --- | --- |
| 动作反馈 | `playsound <id> player @s ~ ~ ~` | 只在动作**真的成功**时响（放在 `return fail` 之后或成功分支里）；音量 0.3–0.8，别盖过环境音 |
| 状态反馈 | 心跳 / 呼吸（injury-system §9.5） | 只写给本人（`@s`），不用 actionbar 数字 |
| 语言反馈 | 自言自语（injury-system §9.6） | 台词库在 `core/voice/library`，一句一行 |

常用音效（均已在 26.3 `sound_event` 注册表核对）：

| 场景 | 音效 |
| --- | --- |
| 包扎 | `block.wool.place` |
| 夹板 | `block.wood.place` |
| 止血钳 | `block.metal.place` |
| 剪刀拆包扎 | `entity.sheep.shear` |
| 剪刀切开引流 | `entity.player.hurt`（低音量、低音高） |
| 止血带 / 解带 | `item.armor.equip_leather` |
| 吗啡（抽药液） | `item.bottle.fill` + 完成时 `entity.player.breath`（松一口气） |
| 消毒剂（倒出来） | `item.bottle.empty` + 结算时 `block.wool.place`（棉球擦） |
| 抗生素（吞药片） | `entity.generic.drink`（配水送服），不再加完成音 |
| 血袋（输液） | `block.brewing_stand.brew` + 完成时 `entity.warden.heartbeat` 0.25/1.4（低音量，别盖过健康反馈的心跳） |
| 拆物资包 | `item.bundle.drop_contents` |
| 诊断手册 | `item.book.page_turn` |
| 骨折 | `block.bone_block.break` |
| 愈合 | `block.amethyst_block.chime` |
| 施治失败（手抖） | `block.vault.insert_item_fail` |
| 药物使用 | `consumable.sound`（给药方式）+ 函数里再补一个**不同的**完成音；两者重复会听起来像卡带 |
| 松动 / 扯松 | `block.wool.break` / `block.wood.break`（**只在 `ht.loosen` 存在时响**） |

文案约定：前缀用物品名（`[绷带]` 而不是 `[伤情]`）；负号统一 `−`（U+2212）；数量词统一「六处」「四颗心」；不要在提示里写死会变的数值（改了配置就会漂移），能不带数字就不带。

---

## 11. 交互 / 效果 / 表现 三层拆分（进行中）

**目的**：把「谁被治疗」收敛到一处。效果函数只认 `@s`，换人 = 换执行者；
这样加「互相救治」只需在交互层插一次执行者转换，效果与文案都不动。

| 层 | 文件 | 允许 | 禁止 |
| --- | --- | --- | --- |
| 交互 | `action/item/<物品>/<部位>` | 守卫、调用效果与表现、目标解析 | 直接改伤情 |
| 效果 | `state/<域>/effect*.mcfunction` | 分数 / 标签 / 属性 / 效果 / damage | **任何播报与音效**（L8 强制） |
| 表现 | `view/<域>/say*.mcfunction` | tellraw / title / playsound / particle | 改状态（L1 强制） |

已拆：**绷带**（`state/bandage/effect` + `view/bandage/say`，六个部位文件只剩两行调用）。
待拆：夹板、剪刀（拆/切两套）、止血钳、止血带、消毒剂、吗啡、血袋。

拆的时候**行为必须完全不变**：先只搬迁、不修逻辑，用盔甲架验证一次再提交。

将来加「对他人施治」只改交互层：

```mcfunction
## 自用：目标 = 自己
function hardtrauma:state/bandage/effect {part:"al",name:"左臂"}
## 救别人：目标 = 配对出来的那个人
execute as @a[tag=ht.treat.target] run function hardtrauma:state/bandage/effect {part:"al",name:"左臂"}
```

> **运维提示**：`/reload` 会重读函数、进度、战利品表，但**不会重读 dialog 注册表**——
> 新增或改名 `data/<ns>/dialog/*.json` 之后必须重启服务端，否则 `dialog show` 会报
> `Can't find element ... in registry 'minecraft:dialog'`。改已有 dialog 的内容则 reload 即可。

### 物品外观约定（§1 补充）

- **所有自定义物品都带 `minecraft:enchantment_glint_override: true`**（附魔光效），用来和同底物的原版物品区分；
  例外：`intro_book`（成书加光效会被误认成附魔书）。
- 底物与展示：
  | 物品 | 底物 | 额外 |
  | --- | --- | --- |
  | 绷带 | paper | — |
  | 夹板 | stick | — |
  | 手术剪刀 | iron_axe | **`item_model`: shears**（原版没有 scissors 这个物品 id） |
  | 止血钳 | iron_axe | **`item_model`: shears** + `unbreakable`（和剪刀同款外观，靠名字区分） |
  | 止血带 | leather | — |
  | 草药 | slime_ball | — |
  | 金浆果 | glow_berries | — |
  | 诊断手册 | book | — |
  | 消毒剂/吗啡/抗生素/血袋 | potion | 自带水和瓶 |
  | 物资包 | clock | `item_model`: bundle |

**纯医疗工具**：剪刀与止血钳都写 `"!minecraft:tool": {}`、`"!minecraft:weapon": {}`、
`"minecraft:attribute_modifiers": []` —— 删掉铁斧自带的挖掘与攻击属性，只保留右键使用。
（`!组件名` 是补丁里的删除语法；`attribute_modifiers` 清空后就没有 +9 攻击力了。）

- **`use_remainder` 不可打补丁，别在模板里写它**：它来自物品定义（`item_definition`），
  `loot_table` 的 `set_components` / 配方 `result.components` / `item replace` 都不会生效——
  实测写了之后 `Item.components` 里根本不出现，且**没有任何报错**。
  药物喝完返还玻璃瓶是 `potion` 底物的默认行为，不需要声明；要改返还物只能改物品定义或写函数。
  `check-item-sync` 第 5 条会拦「写了 use_remainder」的模板。
- 配方里的 `result.components` 必须与战利品表逐字段一致（`check-item-sync` 会比对），加组件时两处一起改。
