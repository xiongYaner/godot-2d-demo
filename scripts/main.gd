# 主游戏逻辑脚本 (main.gd)
#
# 这个脚本管理游戏的主场景逻辑
# 包括分数系统、UI 更新和游戏状态管理

extends Node2D
## 主游戏场景控制器
##
## 管理游戏分数、UI 更新和整体游戏状态
## 连接各个子系统的信号，协调游戏流程

# ============================================================
# 引用声明
# ============================================================

@onready var player: CharacterBody2D = $Player
## 玩家节点引用
## 使用 @onready 在 _ready() 时自动获取节点

@onready var score_label: Label = $CanvasLayer/ScoreLabel
## 分数显示标签
## 引用 UI 层的分数文本

# ============================================================
# 游戏状态变量
# ============================================================

var score: int = 0
## 当前分数
## 当收集金币时增加

var coins_remaining: int = 0
## 剩余金币数量
## 用于判断是否通关

var is_game_over: bool = false
## 游戏是否结束
## 防止在游戏结束后继续处理逻辑

# ============================================================
# 内置回调函数
# ============================================================

func _ready() -> void:
	# 初始化游戏
	print("游戏开始！")
	
	# 连接玩家信号
	if player:
		player.coin_collected.connect(_on_player_coin_collected)
		player.player_died.connect(_on_player_died)
		print("玩家信号已连接")
	
	# 统计场景中的金币数量
	count_coins()
	
	# 更新 UI
	update_score_display()


func _process(delta: float) -> void:
	# 检查是否通关（所有金币收集完毕）
	if coins_remaining <= 0 and not is_game_over:
		win_game()


# ============================================================
# 分数系统
# ============================================================

func count_coins() -> void:
	# 统计场景中的金币数量
	# 使用 get_tree().get_nodes_in_group() 获取同组节点
	var coins := get_tree().get_nodes_in_group("coins")
	coins_remaining = coins.size()
	print("场景中有 ", coins_remaining, " 个金币")


func add_score(amount: int) -> void:
	# 增加分数
	score += amount
	update_score_display()
	print("分数更新: ", score)


func _on_player_coin_collected(amount: int) -> void:
	# 玩家收集金币时的回调
	add_score(amount)
	coins_remaining -= 1
	print("剩余金币: ", coins_remaining)


# ============================================================
# 游戏状态管理
# ============================================================

func _on_player_died() -> void:
	# 玩家死亡处理
	print("游戏结束！")
	is_game_over = true
	
	# 可以显示游戏结束界面
	show_game_over()


func show_game_over() -> void:
	# 显示游戏结束信息
	# 这里只是简单打印，可以扩展为 UI 界面
	print("=== 游戏结束 ===")
	print("最终分数: ", score)
	print("按 R 键重新开始")
	
	# 更新提示文字
	if score_label:
		score_label.text = "游戏结束！分数: " + str(score) + "\n按 R 键重新开始"


func win_game() -> void:
	# 通关处理
	print("=== 恭喜通关！===")
	print("最终分数: ", score)
	
	if score_label:
		score_label.text = "🎉 恭喜通关！🎉\n最终分数: " + str(score) + "\n按 R 键重新开始"
	
	is_game_over = true


func restart_game() -> void:
	# 重新开始游戏
	print("重新开始游戏...")
	
	# 重置分数
	score = 0
	is_game_over = false
	
	# 重置玩家
	if player:
		player.respawn()
	
	# 重新统计金币（实际上需要重新加载场景）
	# 这里简化处理，实际项目中可能需要重新实例化场景
	count_coins()
	update_score_display()


func update_score_display() -> void:
	# 更新分数显示
	if score_label:
		score_label.text = "分数: " + str(score)


# ============================================================
# 输入处理
# ============================================================

func _input(event: InputEvent) -> void:
	# 检测重新开始按键
	if event.is_action_pressed("ui_cancel"):
		# ESC 键：暂停游戏
		print("游戏暂停")
	
	if event.is_action_pressed("ui_accept") and is_game_over:
		# 回车键：重新开始
		restart_game()
	
	if event.is_action_pressed("restart"):
		# R 键：重新开始
		restart_game()


# ============================================================
# 扩展功能提示
# ============================================================

# 1. 保存最高分
# func save_high_score() -> void:
#     var high_score = FileAccess.open_encrypted_with_pass("user://highscore.dat", FileAccess.WRITE, "secret")
#     high_score.store_32(score)
#     high_score.close()

# 2. 关卡切换
# func load_next_level() -> void:
#     get_tree().change_scene_to_file("res://scenes/level2.tscn")

# 3. 暂停菜单
# func pause_game() -> void:
#     get_tree().paused = true
#     show_pause_menu()
