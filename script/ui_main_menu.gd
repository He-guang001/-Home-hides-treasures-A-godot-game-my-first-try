extends Control

# 游戏主场景的路径（根据你的实际场景路径修改！）
@export var game_scene_path: String = "res://scene//demo_03.scn"

# 节点就绪时执行（初始化）
func _ready():
	# 连接「开始游戏」按钮的点击信号到对应函数
	$Btn_StartGame.pressed.connect(_on_start_game_pressed)
	# 连接「退出游戏」按钮的点击信号到对应函数
	$Btn_QuitGame.pressed.connect(_on_quit_game_pressed)

# 点击「开始游戏」触发的函数
func _on_start_game_pressed():
	# 方式1：直接切换场景（简单，适合新手）
	get_tree().change_scene_to_file(game_scene_path)
	
	# 方式2：预加载场景（更流畅，避免卡顿，可选）
	# var game_scene = preload(game_scene_path)
	# get_tree().change_scene_to_packed(game_scene)

# 点击「退出游戏」触发的函数
func _on_quit_game_pressed():
	# 退出游戏（编辑器中会停止运行，打包后会关闭窗口）
	get_tree().quit()
