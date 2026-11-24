extends Area2D

@onready var obstacle_detector: Area2D = $ObstacleDetector
@export var speed: float = 600.0
var direction := 1
var damage = 1

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	obstacle_detector.body_entered.connect(func(_b): queue_free())
	obstacle_detector.area_entered.connect(func(_a): queue_free())

func _physics_process(delta: float) -> void:
	position.x += direction * speed * delta

func _on_area_entered(area: Area2D) -> void:
	queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
