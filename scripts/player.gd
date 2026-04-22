# 玩家控制器脚本 (player.gd)
# 
# 这个脚本控制玩家角色的移动、跳跃和碰撞检测
# 它使用了 Godot 4 的 CharacterBody2D 节点，这是 2D 游戏中最常用的玩家控制节点

extends CharacterBody2D
## 玩家角色控制器
##
## 负责处理玩家输入、移动逻辑、跳跃和碰撞检测
## 这是一个很好的学习 CharacterBody2D 的示例

# ============================================================
# 信号定义 (Signals)
# ============================================================
# 信号允许节点之间进行通信，当某个事件发生时通知其他节点

signal coin_collected(amount: int)
## 金币收集信号
## 当玩家收集金币时发出，通知其他系统更新分数

signal player_died
## 玩家死亡信号
## 当玩家碰到障碍物或掉出场景时发出

# ============================================================
# 可编辑属性 (Export Variables)
# ============================================================
# 这些属性可以在编辑器中直接调整，方便快速迭代

@export var speed: float = 300.0
## 移动速度（像素/秒）
## 数值越高，玩家移动越快

@export var jump_velocity: float = -400.0
## 跳跃初速度（负数表示向上）
## 数值越大，跳跃越高

@export var gravity: float = 980.0
## 重力加速度（像素/秒²）
## 数值越高，掉落越快

# ============================================================
# 内置回调函数 (Built-in Callbacks)
# ============================================================

func _ready() -> void:
	# _ready() 在节点首次进入场景树时调用一次
	# 适合进行初始化设置
	
	print("玩家已准备就绪")
	# 连接金币收集信号（这里使用自连接作为示例）
	# 在实际游戏中，你会在主场景中连接这些信号
	coin_collected.connect(_on_coin_collected)
	player_died.connect(_on_player_died)


func _physics_process(delta: float) -> void:
	# _physics_process() 在每个物理帧调用（默认 60 FPS）
	# delta 是上一帧到当前帧的时间间隔（秒）
	# 所有物理相关代码都应该在这里执行
	
	# 处理垂直方向的物理（重力）
	apply_gravity(delta)
	
	# 处理跳跃输入
	handle_jump_input()
	
	# 处理水平移动输入
	handle_horizontal_input()
	
	# 执行物理移动（这是 CharacterBody2D 的核心方法）
	# move_and_slide() 会自动处理碰撞检测和滑动
	var collision = move_and_slide()
	
	# 检查碰撞结果（可选，用于调试）
	check_collisions()
	
	# 检查是否掉出场景
	check_fall_death()


# ============================================================
# 移动和物理逻辑
# ============================================================

func apply_gravity(delta: float) -> void:
	# 如果玩家不在地面上，应用重力
	# is_on_floor() 是 CharacterBody2D 提供的内置方法
	if not is_on_floor():
		# velocity.y 是垂直速度
		# 使用 delta 确保运动与帧率无关（帧率独立的物理）
		velocity.y += gravity * delta
	else:
		# 当接触地面时，将垂直速度重置为 0
		# 这防止速度无限累积
		velocity.y = 0


func handle_jump_input() -> void:
	# 检测跳跃输入
	# Input.is_action_just_pressed() 只在按键刚按下的那一帧返回 true
	# 这样可以防止按住按键时连续跳跃
	if Input.is_action_just_pressed("jump") and is_on_floor():
		# 设置垂直速度为负数（向上）
		# velocity 是 CharacterBody2D 的内置属性
		velocity.y = jump_velocity
		print("跳跃！")


func handle_horizontal_input() -> void:
	# 获取输入方向
	# 返回 -1（向左）、0（无输入）、1（向右）
	var horizontal_direction := Input.get_axis("move_left", "move_right")
	
	# 设置水平速度
	# 使用 sign() 确保方向正确性
	velocity.x = horizontal_direction * speed
	
	# 可选：实现平滑转向动画（简单的缩放效果）
	if horizontal_direction != 0:
		# 让角色面向移动方向
		# scale.x = -1 表示向左，scale.x = 1 表示向右
		scale.x = sign(horizontal_direction)


func check_collisions() -> void:
	# get_slide_collision_count() 返回碰撞次数
	# get_slide_collision(idx) 获取第 idx 个碰撞信息
	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		
		# 检查碰撞对象是否有 hazard 组标签
		# 使用 collision.get_collider().is_in_group() 检查
		if collider and collider.is_in_group("hazard"):
			# 碰到障碍物，玩家死亡
			die()


func check_fall_death() -> void:
	# 检查玩家是否掉出场景底部
	# position 是 CharacterBody2D 的当前位置
	if position.y > 800:  # 场景高度之外
		die()


# ============================================================
# 玩家行为
# ============================================================

func die() -> void:
	# 玩家死亡处理
	# 这里重置玩家位置到起点
	print("玩家死亡！正在重生...")
	emit_signal("player_died")
	
	# 简单重生：回到起始位置
	respawn()


func respawn() -> void:
	# 重生玩家
	# 设置新位置
	position = Vector2(100, 650)  # 起点位置
	# 重置速度
	velocity = Vector2.ZERO
	# 重置缩放（防止翻转）
	scale = Vector2.ONE


func collect_coin() -> void:
	# 收集金币时调用
	# 发出信号让分数系统更新
	emit_signal("coin_collected", 1)
	print("金币 +1")


# ============================================================
# 信号回调函数 (Signal Callbacks)
# ============================================================

func _on_coin_collected(amount: int) -> void:
	# 当金币被收集时（示例回调）
	print("收到信号：金币 +", amount)


func _on_player_died() -> void:
	# 当玩家死亡时（示例回调）
	print("收到信号：玩家死亡")


# ============================================================
# 工具函数
# ============================================================

func get_player_state() -> String:
	# 返回玩家当前状态（用于调试）
	var state := "站立"
	if not is_on_floor():
		if velocity.y < 0:
			state = "上升"
		else:
			state = "下落"
	return state
