extends CharacterBody3D

@onready var animation_player = $final/AnimationPlayer # 引用动画播放器
var is_walking = false

# ===================== 可自定义参数（在编辑器中直接调整） =====================
# 移动速度（建议值：4.0-6.0）
@export var move_speed: float = 5.0
# 跳跃力度（建议值：4.0-5.0）
@export var jump_force: float = 4.5
# 鼠标灵敏度（建议值：0.1-0.2，数值越大越灵敏）
@export var mouse_sensitivity: float = 0.15
# 重力加速度（建议值：9.8-12.0）
@export var gravity: float = 10.0
# 冲刺倍数（按住Shift加速）
@export var sprint_multiplier: float = 1.8

# ===================== 内部变量 =====================
# 相机节点（自动获取子节点Camera3D）
var camera: Camera3D
# 临时存储移动方向
var current_move_dir: Vector3 = Vector3.ZERO

# ===================== 初始化（游戏启动时执行） =====================
func _ready():
	# 自动获取子节点Camera3D（确保Player节点下有命名为Camera3D的相机）
	camera = $Camera3D
	if not camera:
		print("⚠️ 警告：Player节点下未找到Camera3D子节点！")
		return
	
	# 锁定鼠标到屏幕中心（游戏模式下隐藏鼠标）
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# 打印调试信息（确认脚本加载成功）
	print("✅ Player脚本加载完成，碰撞层：", collision_layer, " 碰撞掩码：", collision_mask)

# ===================== 物理帧更新（固定60帧/秒，处理移动/重力） =====================
func _physics_process(delta: float):
	# 1. 处理重力（核心：只有不在地面时才累加重力）
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		# 地面吸附：站在地面时重置垂直速度（避免微小抖动）
		velocity.y = -0.1
	
	# 2. 处理跳跃（只有在地面时才能跳跃）
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force
		print("🚀 触发跳跃，Y速度：", velocity.y)
	
	# 3. 处理键盘移动（WASD）
	get_move_input()
	# 应用冲刺（按住Shift加速）
	var final_speed = move_speed * (sprint_multiplier if Input.is_key_pressed(KEY_SHIFT) else 1.0)
	# 给玩家赋值移动速度
	velocity.x = current_move_dir.x * final_speed
	velocity.z = current_move_dir.z * final_speed	
	
	# 4. 执行移动（Godot核心物理函数，自动处理碰撞）
	move_and_slide()

	# ========== 新增：动画控制逻辑 ==========
	# 判断是否有移动输入（且在地面）
	var has_move_input = not current_move_dir.is_zero_approx()
	var can_play_walk = has_move_input and is_on_floor()
	
	# 播放walk动画
	if can_play_walk and not is_walking:
		animation_player.play("walk")
		is_walking = true
		print("🎬 开始播放walk动画")
	# 停止walk动画（切回静止状态）
	elif not can_play_walk and is_walking:
		animation_player.stop()  # 停止walk动画（如果有idle动画，可替换为animation_player.play("idle")）
		is_walking = false
		print("🎬 停止walk动画")

# ===================== 处理鼠标视角旋转 =====================
func _input(event: InputEvent):
	# 只在鼠标锁定时处理视角
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# 水平旋转（玩家自身，绕Y轴转）
		rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))
		# 垂直旋转（相机，绕X轴转，限制角度避免翻转）
		camera.rotate_x(deg_to_rad(-event.relative.y * mouse_sensitivity))
		# 限制相机垂直视角（-89°到89°，避免360°翻转）
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-89), deg_to_rad(89))
	
	# 按ESC解锁鼠标（方便调试）
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

# ===================== 辅助函数：获取WASD移动输入 =====================
func get_move_input():
	# 获取水平/垂直输入（-1到1之间）
	var input_x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var input_z = Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	
	# 归一化输入（避免斜向移动更快）
	var input_dir = Vector2(input_x, input_z).normalized()
	
	# 将2D输入转换为3D世界方向（跟随相机视角）
	current_move_dir = (camera.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# 锁定Y轴（只在水平方向移动）
	current_move_dir.y = 0
