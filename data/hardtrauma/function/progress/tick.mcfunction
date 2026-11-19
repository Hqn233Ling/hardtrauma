## 两条进度的累积与消退，每 30 秒结算一次
##
## 累积：钝器伤 → 内出血，速率 = 该部位钝器严重度 / 10
##       烧伤 → 感染，速率 = 该部位烧伤严重度 / 10
##       撕裂 → 感染，速率 = 该部位撕裂严重度 / 20（影响较小）
## 消退：没有治疗手段时，各部位每分钟自然回落，避免永久不可逆
## 两条进度都封顶 100

## ── 内出血累积（钝器）──
scoreboard players operation #p ht.const = @s ht.hd.blunt
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.hd.ibl += #p ht.const

scoreboard players operation #p ht.const = @s ht.ts.blunt
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.ts.ibl += #p ht.const

scoreboard players operation #p ht.const = @s ht.al.blunt
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.al.ibl += #p ht.const

scoreboard players operation #p ht.const = @s ht.ar.blunt
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.ar.ibl += #p ht.const

scoreboard players operation #p ht.const = @s ht.ll.blunt
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.ll.ibl += #p ht.const

scoreboard players operation #p ht.const = @s ht.lr.blunt
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.lr.ibl += #p ht.const

## ── 感染累积（烧伤 / 10 + 撕裂 / 20）──
scoreboard players operation #p ht.const = @s ht.hd.burn
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.hd.inf += #p ht.const
scoreboard players operation #p ht.const = @s ht.hd.lac
scoreboard players operation #p ht.const /= #c20 ht.const
scoreboard players operation @s ht.hd.inf += #p ht.const

scoreboard players operation #p ht.const = @s ht.ts.burn
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.ts.inf += #p ht.const
scoreboard players operation #p ht.const = @s ht.ts.lac
scoreboard players operation #p ht.const /= #c20 ht.const
scoreboard players operation @s ht.ts.inf += #p ht.const

scoreboard players operation #p ht.const = @s ht.al.burn
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.al.inf += #p ht.const
scoreboard players operation #p ht.const = @s ht.al.lac
scoreboard players operation #p ht.const /= #c20 ht.const
scoreboard players operation @s ht.al.inf += #p ht.const

scoreboard players operation #p ht.const = @s ht.ar.burn
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.ar.inf += #p ht.const
scoreboard players operation #p ht.const = @s ht.ar.lac
scoreboard players operation #p ht.const /= #c20 ht.const
scoreboard players operation @s ht.ar.inf += #p ht.const

scoreboard players operation #p ht.const = @s ht.ll.burn
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.ll.inf += #p ht.const
scoreboard players operation #p ht.const = @s ht.ll.lac
scoreboard players operation #p ht.const /= #c20 ht.const
scoreboard players operation @s ht.ll.inf += #p ht.const

scoreboard players operation #p ht.const = @s ht.lr.burn
scoreboard players operation #p ht.const /= #c10 ht.const
scoreboard players operation @s ht.lr.inf += #p ht.const
scoreboard players operation #p ht.const = @s ht.lr.lac
scoreboard players operation #p ht.const /= #c20 ht.const
scoreboard players operation @s ht.lr.inf += #p ht.const

## ── 自然消退：每条进度每 30 秒 −1，最低 0 ──
execute if score @s ht.hd.ibl matches 1.. run scoreboard players remove @s ht.hd.ibl 1
execute if score @s ht.ts.ibl matches 1.. run scoreboard players remove @s ht.ts.ibl 1
execute if score @s ht.al.ibl matches 1.. run scoreboard players remove @s ht.al.ibl 1
execute if score @s ht.ar.ibl matches 1.. run scoreboard players remove @s ht.ar.ibl 1
execute if score @s ht.ll.ibl matches 1.. run scoreboard players remove @s ht.ll.ibl 1
execute if score @s ht.lr.ibl matches 1.. run scoreboard players remove @s ht.lr.ibl 1

execute if score @s ht.hd.inf matches 1.. run scoreboard players remove @s ht.hd.inf 1
execute if score @s ht.ts.inf matches 1.. run scoreboard players remove @s ht.ts.inf 1
execute if score @s ht.al.inf matches 1.. run scoreboard players remove @s ht.al.inf 1
execute if score @s ht.ar.inf matches 1.. run scoreboard players remove @s ht.ar.inf 1
execute if score @s ht.ll.inf matches 1.. run scoreboard players remove @s ht.ll.inf 1
execute if score @s ht.lr.inf matches 1.. run scoreboard players remove @s ht.lr.inf 1

## ── 封顶 100 ──
execute if score @s ht.hd.ibl matches 101.. run scoreboard players set @s ht.hd.ibl 100
execute if score @s ht.ts.ibl matches 101.. run scoreboard players set @s ht.ts.ibl 100
execute if score @s ht.al.ibl matches 101.. run scoreboard players set @s ht.al.ibl 100
execute if score @s ht.ar.ibl matches 101.. run scoreboard players set @s ht.ar.ibl 100
execute if score @s ht.ll.ibl matches 101.. run scoreboard players set @s ht.ll.ibl 100
execute if score @s ht.lr.ibl matches 101.. run scoreboard players set @s ht.lr.ibl 100

execute if score @s ht.hd.inf matches 101.. run scoreboard players set @s ht.hd.inf 100
execute if score @s ht.ts.inf matches 101.. run scoreboard players set @s ht.ts.inf 100
execute if score @s ht.al.inf matches 101.. run scoreboard players set @s ht.al.inf 100
execute if score @s ht.ar.inf matches 101.. run scoreboard players set @s ht.ar.inf 100
execute if score @s ht.ll.inf matches 101.. run scoreboard players set @s ht.ll.inf 100
execute if score @s ht.lr.inf matches 101.. run scoreboard players set @s ht.lr.inf 100
