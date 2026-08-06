extends Node2D

@onready var player = $Player
@onready var npc_zhang = $NPC_Zhang
@onready var npc_li = $NPC_Li
@onready var npc_wang = $NPC_Wang
@onready var dialogue_ui = $DialogueUI
@onready var npc_name_label = $DialogueUI/Panel/NPCName
@onready var dialogue_text = $DialogueUI/Panel/DialogueText
@onready var input_field = $DialogueUI/Panel/PlayerInput
@onready var send_button = $DialogueUI/Panel/SendButton
@onready var close_button = $DialogueUI/Panel/CloseButton
@onready var api_client = $APIClient

var current_npc_name: String = ""
var nearby_npc: Node = null
var is_interacting: bool = false

func _ready():
	# 连接API
	if api_client:
		api_client.chat_response_received.connect(_on_chat_response)
		print("✅ API客户端已连接")

	# 加入组
	player.add_to_group("player")
	npc_zhang.add_to_group("npcs")
	npc_li.add_to_group("npcs")
	npc_wang.add_to_group("npcs")

	# 设置NPC名字
	$NPC_Zhang/ZhangName.text = "张三"
	$NPC_Li/LiName.text = "李四"
	$NPC_Wang/WangName.text = "王五"

	dialogue_ui.visible = false

	send_button.pressed.connect(_on_send)
	close_button.pressed.connect(_on_close)
	input_field.text_submitted.connect(_on_send)

	$NPC_Zhang/ZhangArea.body_entered.connect(_on_zhang_enter)
	$NPC_Zhang/ZhangArea.body_exited.connect(_on_zhang_exit)
	$NPC_Li/LiArea.body_entered.connect(_on_li_enter)
	$NPC_Li/LiArea.body_exited.connect(_on_li_exit)
	$NPC_Wang/WangArea.body_entered.connect(_on_wang_enter)
	$NPC_Wang/WangArea.body_exited.connect(_on_wang_exit)

	$Player/Camera2D.enabled = true

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E and nearby_npc:
			start_dialogue(nearby_npc.npc_name)

func _on_zhang_enter(body):
	if body.is_in_group("player"): nearby_npc = npc_zhang
func _on_zhang_exit(body):
	if body.is_in_group("player") and nearby_npc == npc_zhang: nearby_npc = null
func _on_li_enter(body):
	if body.is_in_group("player"): nearby_npc = npc_li
func _on_li_exit(body):
	if body.is_in_group("player") and nearby_npc == npc_li: nearby_npc = null
func _on_wang_enter(body):
	if body.is_in_group("player"): nearby_npc = npc_wang
func _on_wang_exit(body):
	if body.is_in_group("player") and nearby_npc == npc_wang: nearby_npc = null

func start_dialogue(npc_name: String):
	current_npc_name = npc_name
	npc_name_label.text = npc_name
	dialogue_text.clear()
	dialogue_text.append_text("[color=gray]与 " + npc_name + " 的对话开始...[/color]\n")
	input_field.text = ""
	dialogue_ui.visible = true
	is_interacting = true
	input_field.grab_focus()

func _on_close():
	dialogue_ui.visible = false
	is_interacting = false

func _on_send():
	var msg = input_field.text.strip_edges()
	if msg.is_empty() or current_npc_name.is_empty():
		return
	dialogue_text.append_text("\n[color=cyan]玩家:[/color] " + msg + "\n")
	input_field.text = ""
	input_field.editable = false
	send_button.disabled = true
	if api_client:
		api_client.send_chat_request(current_npc_name, msg)

func _on_chat_response(npc_name: String, response: String):
	if npc_name == current_npc_name:
		dialogue_text.append_text("[color=yellow]" + npc_name + ":[/color] " + response + "\n")
		input_field.editable = true
		send_button.disabled = false
		input_field.grab_focus()
