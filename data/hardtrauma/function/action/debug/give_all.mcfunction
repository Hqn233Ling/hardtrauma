## 测试面板 · 一键发全套道具
##
## 全部走 loot_table 模板，避免在命令里内联长组件串（副本漂移的根源）。
## `loot give` 没有数量参数，要几份就写几行。

loot give @s loot hardtrauma:items/bandage
loot give @s loot hardtrauma:items/bandage
loot give @s loot hardtrauma:items/bandage
loot give @s loot hardtrauma:items/splint
loot give @s loot hardtrauma:items/splint
loot give @s loot hardtrauma:items/splint
loot give @s loot hardtrauma:items/tourniquet
loot give @s loot hardtrauma:items/tourniquet
loot give @s loot hardtrauma:items/tourniquet
loot give @s loot hardtrauma:items/hemostat
loot give @s loot hardtrauma:items/scissors
loot give @s loot hardtrauma:items/diagnostic
loot give @s loot hardtrauma:items/herb
loot give @s loot hardtrauma:items/herb
loot give @s loot hardtrauma:items/herb
loot give @s loot hardtrauma:items/golden_berry
loot give @s loot hardtrauma:items/golden_berry
loot give @s loot hardtrauma:items/golden_berry
loot give @s loot hardtrauma:items/antiseptic
loot give @s loot hardtrauma:items/antiseptic
loot give @s loot hardtrauma:items/antiseptic
loot give @s loot hardtrauma:items/morphine
loot give @s loot hardtrauma:items/morphine
loot give @s loot hardtrauma:items/antibiotic
loot give @s loot hardtrauma:items/antibiotic
loot give @s loot hardtrauma:items/blood_bag
loot give @s loot hardtrauma:items/blood_bag

tellraw @s [{"text":"[测试]","color":"aqua"},{"text":" 已发放全套道具（绷带/夹板/止血带各 3，草药/消毒剂/金浆果各 3，药各 2，剪刀/诊断各 1）","color":"gray"}]
