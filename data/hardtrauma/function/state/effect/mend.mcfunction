## 原版药水联动：生命恢复 → 内出血 / 撕裂，抗性提升 → 钝器，抗火 → 烧伤
##
## 只按「有没有这个 effect」判定，不看等级与剩余时间：喝一瓶就算在治疗。
## 三条互相独立、可同时生效。只降严重度，重算由调用方随后的 recalc/effect 负责。
execute if predicate hardtrauma:effect/regeneration run function hardtrauma:state/effect/regeneration
execute if predicate hardtrauma:effect/resistance run function hardtrauma:state/effect/resistance
execute if predicate hardtrauma:effect/fire_resistance run function hardtrauma:state/effect/fire_resistance
