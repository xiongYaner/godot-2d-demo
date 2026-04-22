# Godot 4 2D 游戏开发示例

> 平台跳跃收集游戏 - 适合零基础学习 Godot 4 游戏开发

## 🎮 游戏简介

这是一个简单的 2D 平台跳跃游戏，玩家控制一个蓝色方块在平台上跳跃，收集场景中的金色金币。

### 游戏玩法
- **移动**: 使用 `WASD` 或 `方向键` 左右移动
- **跳跃**: 按 `空格键`、`W` 或 `上方向键` 跳跃
- **目标**: 收集所有金币获得分数
- **注意**: 避开红色尖刺障碍物，碰到会重生

### 运行游戏
1. 下载并安装 [Godot 4.x](https://godotengine.org/download)
2. 打开 Godot 引擎
3. 点击 "Import" 导入项目，选择 `project.godot` 文件
4. 点击 ▶️ 运行按钮开始游戏

---

## 📚 核心概念讲解

### 1. 场景和节点 (Scene & Node)

**概念解释:**
- **节点 (Node)**: Godot 中最基本的构建单元，每个节点都有自己的功能
- **场景 (Scene)**: 由多个节点组成的可复用单元，类似 Unity 的 Prefab
- **场景树 (Scene Tree)**: 所有场景按层级结构组织

**常用节点类型:**
| 节点类型 | 用途 | 示例 |
|---------|------|------|
| Node2D | 2D 空间中的节点 | 位置、旋转、缩放 |
| Sprite2D | 显示 2D 图片 | 角色、道具 |
| CharacterBody2D | 可受控的物理角色 | 玩家、NPC |
| StaticBody2D | 静止物理体 | 地面、墙壁 |
| Area2D | 检测区域 | 碰撞触发、收集物 |
| Label | 显示文本 | UI 文字 |

**项目中的节点结构:**
```
Main (Node2D)
├── Player (CharacterBody2D)        # 玩家角色
│   ├── CollisionShape2D            # 碰撞形状
│   └── ColorRect                   # 可视化显示
├── Ground (StaticBody2D)           # 地面
├── Platform1~4 (StaticBody2D)      # 平台
├── Coin1~4 (Area2D)                # 金币
├── Hazard1~2 (Area2D)               # 障碍物
└── CanvasLayer                     # UI 层
    ├── ScoreLabel                  # 分数显示
    └── Instructions                # 操作提示
```

### 2. CharacterBody2D 基础

**什么是 CharacterBody2D?**
CharacterBody2D 是 Godot 中用于创建可控制角色的节点。它内置了物理系统，支持：
- 速度设置
- 重力应用
- 碰撞检测
- 滑动处理

**核心属性:**
```gdscript
velocity: Vector2       # 当前速度向量 (x, y)
speed: float            # 移动速度
jump_velocity: float    # 跳跃初速度
gravity: float          # 重力加速度
```

**核心方法:**
```gdscript
move_and_slide()        # 执行移动并处理碰撞
is_on_floor()           # 是否接触地面
is_on_ceiling()         # 是否碰到天花板
is_on_wall()             # 是否接触墙壁
```

### 3. 碰撞检测

**Collision Layers (碰撞层) 和 Collision Masks (碰撞掩码):**

| 层 (Layer) | 名称 | 用途 |
|-----------|------|------|
| Layer 1 | player | 玩家角色 |
| Layer 2 | platform | 地面和平台 |
| Layer 3 | coin | 可收集物品 |
| Layer 4 | hazard | 危险物/障碍物 |

**碰撞规则:**
- `collision_layer`: 当前物体所在的层
- `collision_mask`: 当前物体能检测哪些层的物体

**检测碰撞的方式:**

1. **Area2D 信号方式 (推荐用于收集物):**
```gdscript
# 连接到 body_entered 信号
body_entered.connect(_on_body_entered)

# 回调函数
func _on_body_entered(body: Node2D) -> void:
    if body is CharacterBody2D:
        print("玩家进入了区域！")
```

2. **move_and_slide() 返回值方式 (推荐用于角色):**
```gdscript
# 检查滑动物理碰撞
for i in range(get_slide_collision_count()):
    var collision := get_slide_collision(i)
    var collider := collision.get_collider()
```

3. **RayCast2D 方式 (用于射线检测):**
```gdscript
$RayCast2D.force_raycast_update()  # 更新射线
if $RayCast2D.is_colliding():       # 是否击中
    var collider = $RayCast2D.get_collider()
```

### 4. 信号系统 (Signal)

**什么是信号?**
信号是 Godot 的事件通知机制，类似于事件监听/订阅模式。当某个事件发生时，信号会被"发射"，所有监听该信号的节点都会收到通知。

**常见内置信号:**
```gdscript
# CharacterBody2D
jumped                    # 跳跃时
body_entered(body)       # 物体进入 Area 时

# Node
ready                     # 节点准备完成
tree_entered              # 进入场景树时
tree_exited               # 离开场景树时
```

**自定义信号:**
```gdscript
# 定义信号
signal coin_collected(amount: int)
signal player_died

# 发射信号
emit_signal("coin_collected", 1)

# 连接信号（在另一个脚本中）
player.coin_collected.connect(_on_coin_collected)
```

**连接信号的方式:**

1. **编辑器中连接:** 在节点的 Node 面板中连接
2. **代码中连接:**
```gdscript
# 方式1: 使用 connect()
player.coin_collected.connect(_on_coin_collected)

# 方式2: 使用 @onready 和信号装饰器
@onready var player: CharacterBody2D = $Player
```

### 5. UI 和 HUD

**CanvasLayer:**
CanvasLayer 创建一个独立的 2D 层，始终显示在游戏画面最上层，适合放 UI。

**常用 UI 节点:**
| 节点 | 用途 |
|------|------|
| Label | 显示文本 |
| Button | 按钮 |
| TextureRect | 显示图片 |
| ProgressBar | 进度条 |
| ColorRect | 纯色矩形（调试用） |

**修改 UI 内容:**
```gdscript
@onready var score_label: Label = $CanvasLayer/ScoreLabel

# 更新文本
score_label.text = "分数: " + str(score)

# 样式设置
score_label.add_theme_font_size_override("font_size", 24)
```

---

## 💻 代码详解

### player.gd - 玩家控制

```gdscript
# ============================================================
# 玩家控制器脚本
# ============================================================

extends CharacterBody2D
## 玩家角色控制器
## 负责处理玩家输入、移动逻辑、跳跃和碰撞检测

# --- 信号定义 ---
signal coin_collected(amount: int)    # 金币收集信号
signal player_died                    # 玩家死亡信号

# --- 可编辑属性 ---
@export var speed: float = 300.0      # 移动速度（像素/秒）
@export var jump_velocity: float = -400.0  # 跳跃初速度（负=向上）
@export var gravity: float = 980.0   # 重力加速度

# --- 内置回调函数 ---

func _ready() -> void:
    # _ready() 在节点首次进入场景树时调用一次
    # 适合进行初始化设置
    print("玩家已准备就绪")

func _physics_process(delta: float) -> void:
    # _physics_process() 在每个物理帧调用（默认 60 FPS）
    # delta 是上一帧到当前帧的时间间隔（秒）
    # 所有物理相关代码都应该在这里执行
    
    # 1. 处理重力
    if not is_on_floor():
        velocity.y += gravity * delta
    else:
        velocity.y = 0  # 落地时重置垂直速度
    
    # 2. 处理跳跃输入
    # Input.is_action_just_pressed() 只在按键刚按下的那一帧返回 true
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity  # 设置向上速度
    
    # 3. 处理水平移动
    # Input.get_axis() 返回 -1（左）、0（无）、1（右）
    var direction := Input.get_axis("move_left", "move_right")
    velocity.x = direction * speed
    
    # 4. 执行物理移动（核心方法！）
    # move_and_slide() 会自动处理碰撞和滑动
    move_and_slide()
    
    # 5. 检查是否掉出场景
    if position.y > 800:
        die()

func die() -> void:
    # 玩家死亡，重生到起点
    position = Vector2(100, 650)
    velocity = Vector2.ZERO
```

### coin.gd - 收集物品

```gdscript
# ============================================================
# 金币/收集物品脚本
# ============================================================

extends Area2D
## 金币收集物品
## 当玩家接触时自动收集，带有动画效果

signal coin_picked_up              # 被拾取信号

@export var coin_value: int = 1   # 金币分值
@export var rotation_speed: float = 2.0   # 旋转速度
@export var bob_height: float = 5.0       # 浮动高度

var _is_collected: bool = false    # 是否已被收集
var _time: float = 0.0             # 时间计数器

func _ready() -> void:
    # 连接碰撞检测信号
    # body_entered 当有物体进入区域时触发
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    if _is_collected:
        return
    
    _time += delta
    
    # 旋转动画
    rotation += rotation_speed * delta
    
    # 上下浮动（sin 函数创建平滑运动）
    var bob_offset := sin(_time * 2.0) * bob_height
    position.y = _base_y + bob_offset

func _on_body_entered(body: Node2D) -> void:
    # 当玩家身体进入金币区域时调用
    if body is CharacterBody2D:
        collect(body)

func collect(player: CharacterBody2D) -> void:
    if _is_collected:
        return
    
    _is_collected = true
    emit_signal("coin_picked_up", coin_value)
    
    # 播放收集动画
    var tween := create_tween()
    tween.set_parallel(true)
    tween.tween_property(self, "scale", Vector2.ZERO, 0.3)
    tween.tween_property(self, "position", position + Vector2(0, -50), 0.3)
    
    # 动画结束后销毁
    tween.chain().tween_callback(queue_free)
```

### main.gd - 主场景逻辑

```gdscript
# ============================================================
# 主游戏逻辑脚本
# ============================================================

extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var score_label: Label = $CanvasLayer/ScoreLabel

var score: int = 0              # 当前分数
var coins_remaining: int = 0   # 剩余金币数
var is_game_over: bool = false # 游戏是否结束

func _ready() -> void:
    # 连接玩家信号
    player.coin_collected.connect(_on_player_coin_collected)
    player.player_died.connect(_on_player_died)
    
    # 统计场景中的金币数量
    var coins := get_tree().get_nodes_in_group("coins")
    coins_remaining = coins.size()

func _on_player_coin_collected(amount: int) -> void:
    # 玩家收集金币时的回调
    score += amount
    coins_remaining -= 1
    score_label.text = "分数: " + str(score)

func _input(event: InputEvent) -> void:
    # R 键重新开始
    if event.is_action_pressed("restart"):
        restart_game()

func restart_game() -> void:
    score = 0
    is_game_over = false
    player.respawn()
    score_label.text = "分数: 0"
```

---

## 🗺️ 学习路径

### 第一步：理解场景结构
1. 在 Godot 编辑器中打开项目
2. 点击 "Main" 节点，查看场景树结构
3. 选中各个节点，了解它们的功能
4. 查看 "Inspector" 面板中的属性

### 第二步：阅读代码注释
1. 打开 `scripts/player.gd`
2. 从 `_ready()` 开始阅读
3. 理解 `_physics_process()` 中的物理逻辑
4. 注意中文注释解释的"为什么"

### 第三步：运行游戏体验
1. 点击 ▶️ 运行按钮
2. 用方向键/WASD 移动角色
3. 按空格/W/上 跳跃
4. 收集金币，观察分数变化
5. 碰到红色尖刺，观察重生效果

### 第四步：修改参数观察变化

**修改 player.gd 中的数值：**
```gdscript
@export var speed: float = 300.0  # 改成 500.0 或 150.0
@export var jump_velocity: float = -400.0  # 改成 -600.0 或 -200.0
@export var gravity: float = 980.0  # 改成 500.0 或 1500.0
```

**观察效果：**
- 速度改变 → 移动变快/变慢
- 跳跃力改变 → 跳得更高/更低
- 重力改变 → 掉落更快/更慢

### 第五步：尝试添加新功能

**建议的扩展练习见下方**

---

## 🎯 扩展练习

### 初级练习

1. **修改角色外观**
   - 将 ColorRect 替换为 Sprite2D
   - 使用自己的图片作为角色

2. **添加更多金币**
   - 在场景中复制 Coin 节点
   - 调整位置到不同平台

3. **修改游戏难度**
   - 调整玩家速度、重力
   - 添加更多障碍物

4. **添加分数动画**
   - 当分数变化时播放缩放动画
   - 使用 Tween 实现

### 中级练习

5. **添加移动平台**
   - 创建会左右移动的平台
   - 使用 `@export var move_range: float = 100.0`
   - 在 `_process()` 中改变 position

6. **添加敌人**
   - 创建 Enemy 节点（可使用 CharacterBody2D 或 RigidBody2D）
   - 让敌人在平台上左右巡逻
   - 碰到敌人时玩家死亡

7. **添加音效**
   ```gdscript
   # 添加 AudioStreamPlayer 节点
   # 加载音效文件
   var jump_sound = load("res://sounds/jump.wav")
   $AudioStreamPlayer.stream = jump_sound
   $AudioStreamPlayer.play()
   ```

8. **添加粒子效果**
   - 当收集金币时生成粒子
   - 使用 CPUParticles2D 或 GPUParticles2D

### 高级练习

9. **添加第二关卡**
   - 创建 `level2.tscn` 场景
   - 设计更复杂的关卡布局
   - 使用 `get_tree().change_scene_to_file()` 切换

10. **添加存档系统**
    ```gdscript
    # 使用 FileAccess 保存数据
    var file = FileAccess.open("user://savegame.dat", FileAccess.WRITE)
    file.store_var(score)
    file.close()
    ```

11. **添加双跳能力**
    - 记录跳跃次数
    - 允许在空中再跳一次
    - 消耗跳跃次数

12. **添加冲刺技能**
    - 按住 Shift 加速移动
    - 添加冷却时间显示

---

## 📁 项目文件结构

```
godot-2d-demo/
├── project.godot              # 项目配置文件
├── icon.svg                   # 项目图标
├── README.md                  # 本文档
├── scenes/
│   ├── main.tscn              # 主场景（包含所有游戏元素）
│   ├── player.tscn            # 玩家角色场景
│   ├── platform.tscn          # 平台场景
│   ├── coin.tscn              # 金币场景
│   └── ui/
│       └── hud.tscn           # UI 界面
└── scripts/
    ├── player.gd              # 玩家控制脚本
    ├── coin.gd                # 金币逻辑脚本
    ├── main.gd                # 主游戏逻辑脚本
    └── platform.gd            # 平台脚本
```

---

## 🔧 常见问题

### Q: 游戏无法运行怎么办？
**A:** 
1. 确认已安装 Godot 4.x 版本
2. 检查控制台是否有错误信息
3. 确认 `project.godot` 文件存在
4. 尝试重新导入项目

### Q: 玩家穿墙了怎么办？
**A:**
1. 检查 CollisionShape2D 的形状和大小
2. 确保 collision_mask 设置正确
3. 降低移动速度或提升物理帧率

### Q: 如何调试代码？
**A:**
1. 使用 `print()` 输出调试信息
2. 在编辑器底部查看 Output 面板
3. 使用 `@tool` 装饰器在编辑器中运行脚本

### Q: 信号不生效怎么办？
**A:**
1. 确认信号已正确连接
2. 检查连接语法是否正确
3. 确认回调函数名称匹配

---

## 📖 推荐学习资源

- [Godot 官方文档](https://docs.godotengine.org/)
- [Godot 入门教程](https://docs.godotengine.org/stable/getting_started/first_2d_game/index.html)
- [GDQuest 教程](https://www.gdquest.com/tutorial/godot/learning-paths/)

---

祝你学习愉快！🎮
