## 监守者近身重击：重拳震伤 —— 全身内出血 +8
##
## 和声波分成两条，而不是合成一条：近战走 mob_attack、声波走 sonic_boom，
## 同一只守卫两种打法对身体的伤害方式不同，数值也不该相同（声波 +20 / 重拳 +8）。
## 近战本身的钝器伤照旧由 hurt/* 按部位结算，这里只是额外补一份「震伤内脏」。
advancement revoke @s only hardtrauma:global/ibl/warden_melee
function hardtrauma:event/global/add {kind:"ibl",amt:"#g.ibl.melee",label:"重拳震伤",stat:"内出血"}
