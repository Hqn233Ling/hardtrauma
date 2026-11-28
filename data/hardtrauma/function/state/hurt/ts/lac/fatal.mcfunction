## 躯干 · 撕裂 · 致命伤（taken 10.0 以上）：严重度 +40，封顶 100
## 失血速率不在这里写：由 bleed/derive 每秒从 lac 派生（÷5，受 ht.stop 标签压制）
scoreboard players operation @s ht.ts.lac += #sev.fatal ht.cfg
execute if score @s ht.ts.lac > #cap ht.cfg run scoreboard players operation @s ht.ts.lac = #cap ht.cfg

## 撕裂伤可能扯松该部位的包扎/夹板（各 50% 独立掷点）
function hardtrauma:state/tear/ts
