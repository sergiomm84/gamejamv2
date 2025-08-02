extends RigidBody2D
@export var planet: StaticBody2D 

@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@onready var menupausa: CanvasLayer = $Pausa

@onready var camera:Camera2D= $"../Camera2D"
const SPEED = 70
@export var JUMP_FORCE = -1250
@onready var player=$"."
var zoomactive=false
var cameraDefaultPosition
var cameraDefaultRotation
var cameraDefaultZoom

func _physics_process(delta: float) -> void:
	var direccion = Input.get_axis("ui_left", "ui_right")
	var force = Vector2.ZERO
	var planetaDireccion = global_position.direction_to(planet.global_position)
	
	if _on_floor() and Input.is_action_just_pressed("ui_accept"):
		force += JUMP_FORCE * planetaDireccion 
		
	if direccion:
		lock_rotation = false
		force += planetaDireccion.orthogonal() * SPEED * direccion
	else:
		lock_rotation = true
	
	apply_central_impulse(force)
	
	look_at(planet.global_position)
	
	_set_animation(direccion)
	
	if Input.is_action_just_pressed("zoom"):
		if !zoomactive:
			
			var tween = get_tree().create_tween()
			##self.add_child(camera)
			cameraDefaultPosition=camera.get_position()
			cameraDefaultRotation=camera.rotation
			cameraDefaultZoom=camera.zoom
			camera.ignore_rotation=false
			camera.set_position(self.get_position())
			
			#tween.tween_property(camera, "rotation", self.rotation, 1)
			camera.rotation=self.rotation
			tween.tween_property(camera, "rotation", deg_to_rad(-90), .1)
			#camera.rotate(deg_to_rad(-90))
			camera.reparent(self)
			
			camera.make_current()
			tween.tween_property(camera, "zoom", Vector2(2,2), 1)
			#camera.zoom+=Vector2(2,2)
			zoomactive=true
			#ok
			
			print("estaba desactivado")
		else:
			var tween = get_tree().create_tween()
			##self.add_child(camera)
			camera.reparent(get_tree().current_scene)
			camera.set_position(cameraDefaultPosition)
			
			tween.tween_property(camera, "zoom", cameraDefaultZoom, .1)
			#camera.zoom=cameraDefaultZoom
			tween.tween_property(camera, "rotation", cameraDefaultRotation, 1)
			#camera.rotation=cameraDefaultRotation
			
			
			
			camera.ignore_rotation=true
			zoomactive=false
			print("estaba activado")
		
		
		

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	rotation_degrees = 0

func _set_animation(direction):
	if not _on_floor():
		animated_sprite_2d.play("Jump")
		return

	if abs(linear_velocity.x) > 10:
		animated_sprite_2d.play("Run")
	else:
		animated_sprite_2d.play("idle")

	if direction > 0:
		animated_sprite_2d.flip_h = true
	elif direction < 0:
		animated_sprite_2d.flip_h = false

func _on_floor():
	if ray_cast_2d.is_colliding():
		return true
		
