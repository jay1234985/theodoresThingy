extends Node2D

var fliped = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("click") or Input.is_action_pressed("click 2"):
		$GuyClimb.visible = false
		$"pocket sand".visible = true
		$"../Node2D/pocket sand2".visible = true
		$Guy.visible = false
		$"jump up".visible = false
		$"jump down".visible = false
		$"jump down2".visible = false
	elif $"..".climbing:
		$GuyClimb.visible = true
		$"pocket sand".visible = false
		$"../Node2D/pocket sand2".visible = false
		$Guy.visible = false
		$"jump up".visible = false
		$"jump down".visible = false
		$"jump down2".visible = false
	elif $"..".jumping and $"..".velocity.y < 0:
		$GuyClimb.visible = false
		$"pocket sand".visible = false
		$"../Node2D/pocket sand2".visible = false
		$Guy.visible = false
		$"jump up".visible = true
		$"jump down".visible = false
		$"jump down2".visible = false
	elif $"..".velocity.y > 500:
		$GuyClimb.visible = false
		$"pocket sand".visible = false
		$"../Node2D/pocket sand2".visible = false
		$Guy.visible = false
		$"jump up".visible = false
		$"jump down".visible = false
		$"jump down2".visible = true
	elif $"..".velocity.y > 0:
		$GuyClimb.visible = false
		$"pocket sand".visible = false
		$"../Node2D/pocket sand2".visible = false
		$Guy.visible = false
		$"jump up".visible = false
		$"jump down".visible = true
		$"jump down2".visible = false
	else:
		$GuyClimb.visible = false
		$"pocket sand".visible = false
		$"../Node2D/pocket sand2".visible = false
		$Guy.visible = true
		$"jump up".visible = false
		$"jump down".visible = false
		$"jump down2".visible = false
	if fliped:
		scale.x = -1
		$"../Node2D/pocket sand2".scale.y = -0.03
	else:
		scale.x = 1
		$"../Node2D/pocket sand2".scale.y = 0.03
	if Input.is_action_pressed("ui_down"):
		scale.y = move_toward(scale.y,0.25,	delta)
		$"../CollisionShape2D".scale.y = move_toward($"../CollisionShape2D".scale.y,0.25,	delta / 13.3)
		$"../CollisionShape2D".position.y = move_toward($"../CollisionShape2D".position.y,6,	delta)
		$"../Node2D".position.y = move_toward($"../Node2D".position.y, 3,	delta* 33)
	elif not Input.is_action_pressed("ui_down") and not $"../RayCast2D".is_colliding():
		scale.y = move_toward(scale.y,1,	delta)
		$"../CollisionShape2D".scale.y = move_toward($"../CollisionShape2D".scale.y,1,	delta)
		$"../CollisionShape2D".position.y = move_toward($"../CollisionShape2D".position.y,-10,	delta* 10)
		$"../Node2D".position.y = move_toward($"../Node2D".position.y,-23,	delta* 33)
	pass
