## 疼痛值：由「全部位 × 全伤型」的 18 个伤情单元加权求和派生（每玩家每秒覆写）
##
## pain = Σ(伤值 × 部位权重 × 伤型权重) ÷ 250，上取整，封顶 100
##   部位权重沿用生命上限那一套（合计 100）：头 20 / 躯干 30 / 双臂各 10 / 双腿各 15
##   伤型权重：钝器 1 / 撕裂 2 / 烧伤 2（撕裂与烧伤更疼）
##   每个单元的系数 = 部位权重 × 伤型权重，18 项相加后除 250
##   ⇒ 所有单元都是 50 时正好 100；只疼一两处时读数是个位数，符合「局部伤不等于全身疼」
##   上取整（先加 249 再整除）⇒ 只要还有伤，疼痛至少 1 点，读数不会永远停在 0
##
## 只读伤情本体：内出血与感染不进这里 —— 它们已经各自压上限、给伴随减益，再计一次是重复收费。
## 结果写 @s ht.pain，调用方必须以玩家身份执行（second 里是 execute as @a）。

scoreboard players set #sum ht.const 0

## 头：部位权重 #w50
scoreboard players operation #p ht.const = @s ht.hd.blunt
scoreboard players operation #q ht.const = @s ht.hd.lac
scoreboard players operation #q ht.const += @s ht.hd.lac
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #q ht.const = @s ht.hd.burn
scoreboard players operation #q ht.const += @s ht.hd.burn
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #p ht.const *= #wp.hd ht.cfg
scoreboard players operation #sum ht.const += #p ht.const

## 躯干：部位权重 #w30
scoreboard players operation #p ht.const = @s ht.ts.blunt
scoreboard players operation #q ht.const = @s ht.ts.lac
scoreboard players operation #q ht.const += @s ht.ts.lac
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #q ht.const = @s ht.ts.burn
scoreboard players operation #q ht.const += @s ht.ts.burn
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #p ht.const *= #wp.ts ht.cfg
scoreboard players operation #sum ht.const += #p ht.const

## 左臂：部位权重 #w10
scoreboard players operation #p ht.const = @s ht.al.blunt
scoreboard players operation #q ht.const = @s ht.al.lac
scoreboard players operation #q ht.const += @s ht.al.lac
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #q ht.const = @s ht.al.burn
scoreboard players operation #q ht.const += @s ht.al.burn
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #p ht.const *= #wp.al ht.cfg
scoreboard players operation #sum ht.const += #p ht.const

## 右臂：部位权重 #w10
scoreboard players operation #p ht.const = @s ht.ar.blunt
scoreboard players operation #q ht.const = @s ht.ar.lac
scoreboard players operation #q ht.const += @s ht.ar.lac
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #q ht.const = @s ht.ar.burn
scoreboard players operation #q ht.const += @s ht.ar.burn
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #p ht.const *= #wp.ar ht.cfg
scoreboard players operation #sum ht.const += #p ht.const

## 左腿：部位权重 #w15
scoreboard players operation #p ht.const = @s ht.ll.blunt
scoreboard players operation #q ht.const = @s ht.ll.lac
scoreboard players operation #q ht.const += @s ht.ll.lac
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #q ht.const = @s ht.ll.burn
scoreboard players operation #q ht.const += @s ht.ll.burn
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #p ht.const *= #wp.ll ht.cfg
scoreboard players operation #sum ht.const += #p ht.const

## 右腿：部位权重 #w15
scoreboard players operation #p ht.const = @s ht.lr.blunt
scoreboard players operation #q ht.const = @s ht.lr.lac
scoreboard players operation #q ht.const += @s ht.lr.lac
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #q ht.const = @s ht.lr.burn
scoreboard players operation #q ht.const += @s ht.lr.burn
scoreboard players operation #p ht.const += #q ht.const
scoreboard players operation #p ht.const *= #wp.lr ht.cfg
scoreboard players operation #sum ht.const += #p ht.const

## 汇总：上取整（+249）后除 250，再封顶
scoreboard players operation #sum ht.const += #pain.round ht.cfg
scoreboard players operation @s ht.pain = #sum ht.const
scoreboard players operation @s ht.pain /= #pain.div ht.cfg
execute if score @s ht.pain > #cap ht.cfg run scoreboard players operation @s ht.pain = #cap ht.cfg

## 药物修正：ht.pain.relief 正值 = 减痛（吗啡），负值 = 加痛（消毒剂的刺激）。
## 每次 recalc 都从伤情重新算起，所以这里的相减是幂等的，重复调用不会叠加。
## 该分数由 state/drug/* 写入、core/second 每秒向 0 衰减，死亡清零。
scoreboard players operation @s ht.pain -= @s ht.pain.relief
execute if score @s ht.pain matches ..-1 run scoreboard players set @s ht.pain 0
execute if score @s ht.pain > #cap ht.cfg run scoreboard players operation @s ht.pain = #cap ht.cfg