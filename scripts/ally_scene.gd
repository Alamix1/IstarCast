extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Money.text = str(GameStateSynced.money)
	$ShowCon/Con.text = str(GameStateSynced.connaissance_reg)
	$ShowCon/Con.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


#Hide/show the connaissance du milieu stats
func _on_show_con_pressed() -> void:
	$ShowCon/Con.visible = not $ShowCon/Con.visible


func _on_add_con_pressed() -> void:
	pass
