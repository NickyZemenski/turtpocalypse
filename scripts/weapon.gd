class_name Weapon
extends Resource

# The stats of one gun. Each gun has its own file in res://weapons/.
# Double-click one in the FileSystem panel to tune it in the Inspector.

@export var name := ""
## The gun's pictures. Needs an "idle" and a "shoot" animation.
@export var sprite_frames: SpriteFrames
## Played on every shot. Holds a few takes of the same gun, so repeated shots do not sound identical.
@export var shoot_sound: AudioStream
## The bullet's picture, drawn flying to the right.
@export var bullet_texture: Texture2D
## Played at the muzzle on every shot. Needs a "default" animation that does not loop, drawn pointing right.
@export var muzzle_flash: SpriteFrames

@export_group("Shooting")
## Seconds between shots. Lower is faster.
@export var fire_rate := 0.2
@export var damage := 1
@export var bullet_speed := 800.0
## How many bullets come out per shot.
@export var bullets_per_shot := 1
## Total angle in degrees. One bullet goes somewhere random inside it, several are fanned out across it.
@export var spread := 0.0

@export_group("Element Sound")
## Pitch of the element sounds on this gun. Lower is deeper.
@export var element_pitch := 1.0
## Loudness of the element sounds on this gun, in decibels. 0 is normal.
@export var element_volume_db := 0.0

@export_group("Placement")
## Moves the picture so the player holds the gun in the right spot.
@export var sprite_offset := Vector2.ZERO
## Where bullets come out, measured from the middle of the Gun scene. The guns are drawn facing left.
@export var muzzle_position := Vector2(-16, -8)
