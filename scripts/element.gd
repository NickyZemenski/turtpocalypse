class_name Element
extends Resource

# An element that slimes can drop. Picking it up changes the shots of whatever gun the player holds.
# Each element has its own file in res://elements/.
# Double-click one in the FileSystem panel to tune it in the Inspector.

@export var name := ""
## Needs an "icon" animation for the pickup, and "_shot", "_flash" and "_hit" animations for each gun,
## such as "pistol_shot". A gun without them keeps its normal bullets.
@export var frames: SpriteFrames
## Played on every shot, instead of the gun's own sound.
@export var shoot_sound: AudioStream
## Color of the text on the HUD.
@export var color := Color.WHITE
## Seconds until the gun goes back to normal bullets (guess). 0 means it never does.
@export var duration := 10.0
## Extra damage for every bullet (guess).
@export var bonus_damage := 1
