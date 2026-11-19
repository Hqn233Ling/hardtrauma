## 挂感染修饰器（加型），amount 由 recalc/max 写入 storage
## $(inf) 是 0.1 缩放的加权感染，例如 5.0 表示 −5 HP

$attribute @s minecraft:max_health modifier add hardtrauma:inf -$(inf) add_value
