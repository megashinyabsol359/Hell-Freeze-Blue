extends CanvasLayer

var max_hp: int = 100

@onready var player: CharacterBody2D = get_parent().get_node("Player")
@onready var healthbar: TextureProgressBar = $Control/HealthBar
@onready var health_label = $Control/HealthBar/Label
@onready var kills_counter = $KillsCounter

var healthbar_tween

func _ready():
	# signal connected to player
	SignalManager.connect("hp_changed", _on_Player_hp_changed)
	SignalManager.connect("ammo_changed", _on_Player_ammo_changed)
	SignalManager.connect("enemy_killed", _on_enemy_killed)
	SignalManager.connect("player_die", _on_player_die)
	SignalManager.connect("weapon_changed", _on_weapon_changed)
	healthbar.value = player.hp
	healthbar.max_value = player.hp_max
	health_label.text = str(player.hp) + " / " + str(player.hp_max)
	visible = true

func _on_Player_hp_changed(new_hp):
	healthbar.value = player.hp
	health_label.text = str(player.hp) + " / " + str(player.hp_max)

func _on_Player_ammo_changed():
	if Globals.current_weapon == "Blaster":
		$Control/Ammo.text = str(Globals.ammo_blaster)
	if Globals.current_weapon == "MachineGun":
		$Control/Ammo.text = str(Globals.ammo_machinegun)

func _on_weapon_changed():
	if Globals.current_weapon == "Blaster":
		$Control/Ammo.text = str(Globals.ammo_blaster)
		$Weapons.animation = "blaster"
	if Globals.current_weapon == "MachineGun":
		$Control/Ammo.text = str(Globals.ammo_machinegun)
		$Weapons.animation = "machine_gun"
		
func _on_enemy_killed():
	kills_counter.text = "kills " + str(Globals.enemies_killed) + "/" + str(Globals.enemies_total)

func _on_player_die():
	visible = false
