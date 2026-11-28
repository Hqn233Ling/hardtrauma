## 挂内出血修饰器（总乘型），amount 由 recalc/max 写入 storage
## $(ibl) 是 0.01 缩放的加权内出血，例如 0.5 表示 −50%

$attribute @s minecraft:max_health modifier add hardtrauma:ibl -$(ibl) add_multiplied_total
