# 平台脚本 (platform.gd)
#
# 这个脚本控制平台的行为
# 虽然 StaticBody2D 通常不需要脚本，但这个示例展示了如何添加交互

extends StaticBody2D
## 可交互平台
##
## StaticBody2D 通常用于不需要移动的物体
## 这个脚本展示了平台的基础功能

# ============================================================
# 属性
# ============================================================

@export var platform_type: String = "normal"
## 平台类型
## 可选值: "normal"（普通）, "bouncy"（弹跳）, "crumbling"（破碎）

@export var bounce_strength: float = 1.5
## 弹跳力量
## 当 platform_type 为 "bouncy" 时生效

# ============================================================
# 内置回调
# ============================================================

func _ready() -> void:
	print("平台加载完成")


func _interact(player: CharacterBody2D) -> void:
	# 与玩家交互
	match platform_type:
		"bouncy":
			# 弹跳效果
			player.velocity.y = -abs(player.velocity.y) * bounce_strength
		"crumbling":
			# 破碎效果（延迟掉落）
			start_crumble()
		_:
			pass


func start_crumble() -> void:
	# 平台破碎动画
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.chain().tween_callback(queue_free)
