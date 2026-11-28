## 爆炸冲击波：全身内出血 +8
##
## 只在 taken ≥ 4 时触发（见 advancement/global/ibl/explosion.json）：稍远一点的爆炸只留下部位外伤，
## 贴脸的爆炸才震得到内脏。部位那套钝器/撕裂照旧结算，这里补的是「冲击波」这一份。
advancement revoke @s only hardtrauma:global/ibl/explosion
function hardtrauma:event/global/add {kind:"ibl",amt:"#g.ibl.explosion",label:"冲击波",stat:"内出血"}
