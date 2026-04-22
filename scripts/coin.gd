# 金币/收集物品脚本 (coin.gd)
#
# 这个脚本控制可收集物品的行为
# 展示了 Area2D 节点的使用和碰撞检测

extends Area2D
## 金币收集物品
##
## 当玩家接触时自动收集，带有动画效果
## 学习 Area2D 和碰撞检测的好示例

# ============================================================
# 信号定义
# ============================================================

signal coin_picked_up
## 金币被拾取信号
## 通知主场景更新分数

# ============================================================
# 可编辑属性
# ============================================================

@export var coin_value: int = 1
## 金币分值
## 每次收集增加的分数

@export var rotation_speed: float = 2.0
## 旋转速度（弧度/秒）
## 控制金币的旋转动画速度

@export var bob_speed: float = 2.0
## 上下浮动速度
## 控制金币上下浮动的频率

@export var bob_height: float = 5.0
## 浮动高度（像素）
## 控制金币上下浮动的幅度

# ============================================================
# 内部变量
# ============================================================

var _base_y: float = 0.0
## 基础 Y 坐标
## 用于计算浮动偏移

var _time: float = 0.0
## 时间计数器
## 用于动画计算

var _is_collected: bool = false
## 是否已被收集
## 防止重复收集

# ============================================================
# 内置回调函数
# ============================================================

func _ready() -> void:
	# 保存初始位置
	_base_y = position.y
	
	# 连接碰撞检测信号
	# body_entered 当有物体进入区域时触发
	body_entered.connect(_on_body_entered)
	
	# 连接限时器信号（用于销毁）
	# 可以添加一个 Timer 子节点来实现自动消失
	
	print("金币已加载")


func _process(delta: float) -> void:
	# 如果已被收集，不执行动画
	if _is_collected:
		return
	
	# 更新时间
	_time += delta
	
	# 旋转动画
	# 使用 rotation 属性（弧度制）
	rotation += rotation_speed * delta
	
	# 上下浮动动画
	# 使用 sin() 函数创建平滑的上下运动
	var bob_offset := sin(_time * bob_speed) * bob_height
	position.y = _base_y + bob_offset


# ============================================================
# 碰撞检测
# ============================================================

func _on_body_entered(body: Node2D) -> void:
	# 当玩家身体进入金币区域时调用
	# body 参数是进入的物体节点
	
	# 检查是否是玩家（可以通过组名、类型或自定义属性）
	if body is CharacterBody2D:
		# 调用收集逻辑
		collect(body)


func collect(player: CharacterBody2D) -> void:
	# 收集金币
	if _is_collected:
		return  # 防止重复收集
	
	_is_collected = true
	print("金币被收集！")
	
	# 发出拾取信号
	emit_signal("coin_picked_up", coin_value)
	
	# 如果玩家节点有 collect_coin 方法，调用它
	if player.has_method("collect_coin"):
		player.collect_coin()
	
	# 播放收集动画
	play_collect_animation()


# ============================================================
# 动画效果
# ============================================================

func play_collect_animation() -> void:
	# 收集动画：缩放消失 + 向上飘移
	
	# 创建 Tween 节点来实现平滑动画
	var tween := create_tween()
	
	# 并行执行多个动画
	tween.set_parallel(true)
	
	# 缩放动画：从当前大小缩小到 0
	tween.tween_property(self, "scale", Vector2.ZERO, 0.3)
		.set_ease(Tween.EASE_OUT)
		.set_trans(Tween.TRANS_BACK)
	
	# 向上移动
	tween.tween_property(self, "position", position + Vector2(0, -50), 0.3)
		.set_ease(Tween.EASE_OUT)
		.set_trans(Tween.TRANS_QUAD)
	
	# 透明度动画
	var sprite := $ColorRect  # 或者用 $Sprite2D
	if sprite:
		tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	
	# 动画结束后销毁节点
	tween.chain().tween_callback(queue_free)


# ============================================================
# 工具函数
# ============================================================

func reset() -> void:
	# 重置金币状态
	_is_collected = false
	scale = Vector2.ONE
	modulate = Color.WHITE
	position.y = _base_y
	_time = 0.0


# ============================================================
# 高级功能提示（供学习）
# ============================================================

# 以下是可以扩展的功能示例：

# 1. 声音效果
# func play_sound() -> void:
#     var audio := AudioStreamPlayer.new()
#     audio.stream = load("res://sounds/coin.wav")
#     add_child(audio)
#     audio.play()
#     audio.tree_exited.connect(audio.queue_free)

# 2. 粒子效果
# func spawn_particles() -> void:
#     var particles := GPUParticles2D.new()
#     particles.emitting = true
#     add_child(particles)

# 3. 移动金币（巡逻）
# @export var patrol_range := 100.0
# @export var patrol_speed := 50.0
# var patrol_direction := 1
# 
# func patrol(delta: float) -> void:
#     position.x += patrol_speed * patrol_direction * delta
#     if abs(position.x - _base_x) > patrol_range:
#         patrol_direction *= -1
