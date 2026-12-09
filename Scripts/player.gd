extends CharacterBody2D

const JumpDust = preload("res://Scenes/jump_effect.tscn")

@export var SPEED = 400
@export var JUMP_VELOCITY = -425.0
@export var invincibility_time: float = 0.5
@export var shoot_cooldown: float = 0.25
@export var bullet_scene: PackedScene = preload("res://Scenes/bullet.tscn")
@export var off_screen_death_y := 900.0
@export var impact_fx: PackedScene
@export var normal_frames: SpriteFrames
@export var colorblind_frames: SpriteFrames
@export var feet_offset := 50

@onready var muzzle: Marker2D = $Muzzle
@onready var standing_hurtbox: Area2D = $HurtboxStanding
@onready var crouching_hurtbox: Area2D = $HurtboxCrouching
@onready var hurt_sound = $HurtSound
@onready var walk_sound: AudioStreamPlayer2D = $WalkSound
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var can_shoot: bool = true
var muzzle_standing_y: float
var muzzle_crouch_offset: float = 20.0
var health: int
var invincible := false
var jumping := false
var crouch_height = 10
var facing := 1
var falling := false
var _saved_mask := 0
var _debug_frames := 0
var can_fall := true
var _prev_velocity_y := 0.0
var _carry_speed := 0.0
var _flash_tween: Tween
var bullet_damage := 1
@export var max_health := 3:
		set(value):
			max_health = value
			health = mini(health, max_health)
var current_walk_sound: AudioStream = preload("res://Audio/SFX/WalkGrass.mp3")
var speed_multiplier := 1.0
var _sink_tween: Tween
var _sprite_base_y := 0.0

signal health_changed(new_health: int)
signal died


func _ready() -> void:
	_sprite_base_y = $AnimatedSprite2D.offset.y
	health = max_health
	health_changed.emit(health)
	Settings.colorblind_changed.connect(_on_colorblind_toggle)
	_on_colorblind_toggle(Settings.colorblind)
	_saved_mask = collision_mask
	standing_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	crouching_hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	muzzle_standing_y = muzzle.position.y

func _on_colorblind_toggle(enabled: bool) -> void:
	var animation := sprite.animation
	var frame := sprite.frame
	var progress := sprite.frame_progress
	var was_playing := sprite.is_playing()
	
	sprite.sprite_frames = colorblind_frames if enabled else normal_frames
	
	sprite.animation = animation
	sprite.set_frame_and_progress(frame, progress)
	if was_playing:
		sprite.play()

func _physics_process(delta: float) -> void:
	if _debug_frames < 120:
		_debug_frames += 1
	if falling:
		velocity.y = max(velocity.y, _carry_speed)
		_carry_speed = 0.0
		velocity.y += 980.0 * delta
		velocity.x = 0.5 * SPEED
		$AnimatedSprite2D.play("fall")
		move_and_slide()
		_check_off_screen()
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY * speed_multiplier
		jumping = true
		_spawn_jump_dust()
		$JumpSound.play()
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED * speed_multiplier
		facing = sign(direction)
		$AnimatedSprite2D.flip_h = facing < 0
		$Muzzle/AnimatedSprite2D.flip_h = facing < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	if not is_on_floor():
		_prev_velocity_y = velocity.y
		$AnimatedSprite2D.play("jump")
		$CollisionStanding.set_deferred("disabled", false)
		$CollisionCrouching.set_deferred("disabled", true)
		$HurtboxStanding/HurtboxShape.set_deferred("disabled", false)
		$HurtboxCrouching/HurtboxShape.set_deferred("disabled", true)
	if jumping != true:
		if Input.is_action_pressed("crouch"):
			$CollisionStanding.set_deferred("disabled", true)
			$CollisionCrouching.set_deferred("disabled", false)
			$HurtboxStanding/HurtboxShape.set_deferred("disabled", true)
			$HurtboxCrouching/HurtboxShape.set_deferred("disabled", false)
			if velocity.x != 0:
				$AnimatedSprite2D.play("crouch")
			else:
				$AnimatedSprite2D.play("idle crouch")
		elif velocity.x != 0:
			$CollisionStanding.set_deferred("disabled", false)
			$CollisionCrouching.set_deferred("disabled", true)
			$HurtboxStanding/HurtboxShape.set_deferred("disabled", false)
			$HurtboxCrouching/HurtboxShape.set_deferred("disabled", true)
			$AnimatedSprite2D.play("walk")
		else:
			$CollisionStanding.set_deferred("disabled", false)
			$CollisionCrouching.set_deferred("disabled", true)
			$HurtboxStanding/HurtboxShape.set_deferred("disabled", false)
			$HurtboxCrouching/HurtboxShape.set_deferred("disabled", true)
			$AnimatedSprite2D.play("idle")
	var crouching := Input.is_action_pressed("crouch") and not jumping
	muzzle.position.y = muzzle_standing_y + (muzzle_crouch_offset if crouching else -1.0)
	muzzle.position.x = abs(muzzle.position.x) * facing
	if Input.is_action_just_pressed("shoot"):
		shoot()
	_prev_velocity_y = velocity.y
	move_and_slide()
	if is_on_floor() and abs(velocity.x) > 10.0:
		if walk_sound.stream != current_walk_sound:
			walk_sound.stream = current_walk_sound
		if not walk_sound.playing:
			walk_sound.play()
	else:
		if walk_sound.playing:
			walk_sound.stop()
	
	const MARGIN := 16.0
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var center := cam.get_screen_center_position()
	var half_width := get_viewport_rect().size.x / 2.0
	position.x = clampf(position.x, center.x - half_width + MARGIN, center.x + half_width - MARGIN)

func _on_animated_sprite_2d_animation_finished() -> void:
	jumping = false

func take_damage(amount: int) -> void:
	if invincible:
		return
	health -= amount
	update_health_ui()
	if hurt_sound:
		hurt_sound.play()
	if health <= 0:
		die()
	else:
		start_invincibility()
	
func _spawn_jump_dust() -> void:
	var fx := JumpDust.instantiate()
	fx.global_position = global_position + Vector2(0, feet_offset)
	get_parent().add_child(fx)

func start_invincibility() -> void:
	invincible = true
	flash_red()
	await get_tree().create_timer(invincibility_time).timeout
	invincible = false
	
func flash_red() -> void:
	if _flash_tween:
		_flash_tween.kill()
	var sprite := $AnimatedSprite2D
	sprite.modulate = Color(1, 0.2, 0.2)
	_flash_tween = create_tween()
	_flash_tween.tween_interval(0.15)
	_flash_tween.tween_property(sprite, "modulate", Color.WHITE, 0.0)

func update_health_ui() -> void:
	Events.health_changed.emit(health)
	
func die() -> void:
	died.emit()
	print("Dead")
	queue_free()

func _on_hurtbox_area_entered(area: Area2D) -> void:
	print("Hurtbox touched by: ", area.name)
	var amount: int = area.get("damage") if area.get("damage") != null else 1
	take_damage(amount)

func shoot() -> void:
	if not can_shoot or bullet_scene == null:
		return
	can_shoot = false
	$AudioStreamPlayer2D.play()
	$Muzzle/AnimatedSprite2D.show()
	$Muzzle/AnimatedSprite2D.play()
	var bullet_instance = bullet_scene.instantiate()
	bullet_instance.damage = bullet_damage
	bullet_instance.global_position = $Muzzle.global_position
	bullet_instance.global_rotation = global_rotation
	bullet_instance.direction = facing
	get_tree().root.add_child(bullet_instance)
	await get_tree().create_timer(shoot_cooldown).timeout
	$Muzzle/AnimatedSprite2D.hide()
	$Muzzle/AnimatedSprite2D.stop()
	can_shoot = true

func _on_main_level_changed(level_name: String) -> void:
	position.x = 69
	update_health_ui()

	if "desert" in level_name.to_lower():
		set_walk_sound(preload("res://Audio/SFX/SandWalk.mp3"))
	elif "city" in level_name.to_lower():
		set_walk_sound(preload("res://Audio/SFX/WalkConcrete.mp3"))
	elif "pyramid" in level_name.to_lower():
		set_walk_sound(preload("res://Audio/SFX/WalkPyramid.mp3"))
	else:
		set_walk_sound(preload("res://Audio/SFX/WalkGrass.mp3"))
	

func fall_through() -> void:
	print_stack()
	if falling or not can_fall:
		return
	falling = true
	_carry_speed = velocity.y
	floor_snap_length = 0.0
	collision_mask = 0
	print("saved: ", _prev_velocity_y, "  current: ", velocity.y, "  on_floor: ", is_on_floor())
	
func _check_off_screen() -> void:
	if global_position.y > off_screen_death_y:
		falling = false
		die()
	
func restore_collision() -> void:
	_debug_frames = 0
	falling = false
	_carry_speed = 0.0
	velocity = Vector2.ZERO
	collision_mask = _saved_mask
	floor_snap_length = 1.0
	set_physics_process(true)
	speed_multiplier = 1.0
	reset_sink()


func _on_main_restart() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	show()

func increase_bullet_damage(amount: int = 1) -> void:
	bullet_damage += amount

func _on_main_hp_buffed() -> void:
	max_health += 1
	health += 1
	Events.max_hp_changed.emit(max_health)
	Events.health_changed.emit(health)

func _on_main_healed() -> void:
	health += 2
	Events.health_changed.emit(health)
	
func set_walk_sound(sound: AudioStream) -> void:
	current_walk_sound = sound
	walk_sound.stream = sound

func set_sink(depth: float, time: float) -> void:
	if _sink_tween:
		_sink_tween.kill()
	_sink_tween = create_tween()
	_sink_tween.tween_property($AnimatedSprite2D, "offset:y", _sprite_base_y + depth, time)

func reset_sink() -> void:
	if _sink_tween:
		_sink_tween.kill()
	$AnimatedSprite2D.offset.y = _sprite_base_y
