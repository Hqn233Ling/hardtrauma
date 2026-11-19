## 左臂 · 撕裂 · 重伤（taken 5.0–9.999）：严重度 +25，封顶 100
## 失血速率不在这里写：由 bleed/derive 每秒从 lac 派生（÷5，受 ht.stop 标签压制）
scoreboard players add @s ht.al.lac 25
execute if score @s ht.al.lac matches 101.. run scoreboard players set @s ht.al.lac 100

## 撕裂伤可能扯松该部位的包扎/夹板（各 50% 独立掷点）
function hardtrauma:tear/al
