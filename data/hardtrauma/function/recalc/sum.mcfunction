## 把六部位的两条进度加权成全身后果（只计算，不施加）
##
## #sum = 加权内出血 0-100，#q = 加权感染 0-100
## 权重：头 20 / 躯干 30 / 双臂各 10 / 双腿各 15（合计 100）
##
## 只写 ht.const 的临时假玩家，不改玩家分数、不挂效果，可安全用于只读播报。

## 加权内出血 → #sum
scoreboard players set #sum ht.const 0

scoreboard players operation #p ht.const = @s ht.hd.ibl
scoreboard players operation #p ht.const *= #w20 ht.const
scoreboard players operation #sum ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.ts.ibl
scoreboard players operation #p ht.const *= #w30 ht.const
scoreboard players operation #sum ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.al.ibl
scoreboard players operation #p ht.const *= #w10 ht.const
scoreboard players operation #sum ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.ar.ibl
scoreboard players operation #p ht.const *= #w10 ht.const
scoreboard players operation #sum ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.ll.ibl
scoreboard players operation #p ht.const *= #w15 ht.const
scoreboard players operation #sum ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.lr.ibl
scoreboard players operation #p ht.const *= #w15 ht.const
scoreboard players operation #sum ht.const += #p ht.const

scoreboard players operation #sum ht.const /= #100 ht.const

## 加权感染 → #q
scoreboard players set #q ht.const 0

scoreboard players operation #p ht.const = @s ht.hd.inf
scoreboard players operation #p ht.const *= #w20 ht.const
scoreboard players operation #q ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.ts.inf
scoreboard players operation #p ht.const *= #w30 ht.const
scoreboard players operation #q ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.al.inf
scoreboard players operation #p ht.const *= #w10 ht.const
scoreboard players operation #q ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.ar.inf
scoreboard players operation #p ht.const *= #w10 ht.const
scoreboard players operation #q ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.ll.inf
scoreboard players operation #p ht.const *= #w15 ht.const
scoreboard players operation #q ht.const += #p ht.const

scoreboard players operation #p ht.const = @s ht.lr.inf
scoreboard players operation #p ht.const *= #w15 ht.const
scoreboard players operation #q ht.const += #p ht.const

scoreboard players operation #q ht.const /= #100 ht.const
