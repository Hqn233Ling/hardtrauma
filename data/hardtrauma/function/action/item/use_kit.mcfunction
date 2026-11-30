## 物资包：把「用哪个包」交给物品自己说
##
## 判定只看 use_cooldown.cooldown_group = hardtrauma:kit —— 所有物资包共用一条进度，
## 包里用 custom_data.kit 存**目标战利品表的路径**，真正的发放由宏直接 loot give 那个路径。
## 好处：加一种物资包不用加进度、不用加函数、也不用在 loot_table 里留样本。
##
## 为什么用 using_item 而不是 consume_item：
## consume_item 在「吃完」时触发，那时手里已经没有这个物品，宏读不到 kit；
## using_item 在「开始使用」时触发，物品还在手上，SelectedItem 里能读到 custom_data。
## 包由下面这个宏里的 clear 亲手收走，所以不会出现「触发两次」或「取消使用白拿」。
##
advancement revoke @s only hardtrauma:use_kit

function hardtrauma:action/item/use_kit_macro with entity @s SelectedItem.components."minecraft:custom_data"
