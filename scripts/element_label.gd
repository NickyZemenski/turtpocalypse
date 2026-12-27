extends Label

# Shows which element the gun has and how many seconds are left.

@onready var gun = $"../../../Player/gunPivot/Gun"


func _process(_delta: float) -> void:
	# An empty text instead of hide(), so the rest of the HUD never moves
	text = ""
	if gun.element:
		text = gun.element.name
		if gun.element.duration > 0:
			text += " %d" % ceili(gun.elementTimer)
		modulate = gun.element.color
