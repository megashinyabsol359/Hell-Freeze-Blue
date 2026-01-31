extends Control

func _ready():
	$CanvasLayer/FishBtn.button_pressed = false
	$CanvasLayer/EyesBtn.button_pressed = false
	$CanvasLayer/CrystalBtn.button_pressed = false
	if not MusicTitleScreen.is_playing():
		MusicTitleScreen.play()

func _on_FadeIn_fade_finished():
	get_tree().change_scene_to_file("res://Scenes/Menus/tunnel_screen.tscn")

func _on_fish_btn_pressed():
	Globals.character = "fish"

	$CanvasLayer/FishBtn.button_pressed = true
			
	$CanvasLayer/CharacterLabel.text = "Fish"
	$CanvasLayer/CrystalBtn.button_pressed = false
	$CanvasLayer/EyesBtn.button_pressed = false

	$CanvasLayer/EyesSelect.visible = false
	$CanvasLayer/CrystalSelect.visible = false
	$CanvasLayer/FishSelect.visible = true
	
	$CanvasLayer/GoBtn.disabled = false

func _on_crystal_btn_pressed():
	Globals.character = "crystal"
	
	$CanvasLayer/CrystalBtn.button_pressed = true
	
	$CanvasLayer/CharacterLabel.text = "Crystal"
	$CanvasLayer/FishBtn.button_pressed = false
	$CanvasLayer/EyesBtn.button_pressed = false
	
	$CanvasLayer/EyesSelect.visible = false
	$CanvasLayer/CrystalSelect.visible = true
	$CanvasLayer/FishSelect.visible = false

	$CanvasLayer/GoBtn.disabled = false

func _on_eyes_btn_pressed():
	Globals.character = "eyes"

	$CanvasLayer/EyesBtn.button_pressed = true
		
	$CanvasLayer/CharacterLabel.text = "Eyes"
	$CanvasLayer/FishBtn.button_pressed = false
	$CanvasLayer/CrystalBtn.button_pressed = false
	
	$CanvasLayer/EyesSelect.visible = true
	$CanvasLayer/CrystalSelect.visible = false
	$CanvasLayer/FishSelect.visible = false
	
	$CanvasLayer/GoBtn.disabled = false

func _on_go_btn_pressed():
	$SFXSelect.play()
	$FadeIn.show()
	$FadeIn.fade_in()
	print(Globals.character)


func _on_exit_btn_pressed():
	$SFXSelect.play()
	get_tree().quit()
