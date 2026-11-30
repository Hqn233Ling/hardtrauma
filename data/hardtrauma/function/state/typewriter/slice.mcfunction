## 宏：把 text 的前 $(n) 个字切进 shown；越界时命令失败（success = 0）
$execute store success score #tw.ok ht.const run data modify storage hardtrauma:type shown set string storage hardtrauma:type text 0 $(n)
