extends CharacterBody2D

@export_category("RACE")
@export var Warrior := false
@export var Lancer := false


var RaceSpeed := 1.0
var RaceStrenght := 1.0
var CooldownTime := 1.0
var RaceDefense := 1.0




@onready var animations := $AnimatedSprite2D

var direction : Vector2
const BASE_SPEED = 200
var ACELERATION := 1800.0
var FRICTION := 1500.0


@onready var area_attack := $Area2D
var is_attacking = false
const BASE_STRENGHT = 20


func _ready() -> void:
	if Warrior:
		RaceSpeed = 1
		RaceStrenght = 1.2
		CooldownTime = 1
		RaceDefense = 1.2
	if Lancer:
		RaceSpeed = 1.15
		RaceStrenght = 1
		CooldownTime = 1
		RaceDefense = 1


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("hit") and not is_attacking:
		hits()
	movimentar(delta)
	anim_controller()
	move_and_slide()
	
func movimentar(delta: float):
	if is_attacking:
		velocity = Vector2.ZERO
	else:
		direction = Input.get_vector("left","right","up","down").normalized()
		var TargetVelocity = BASE_SPEED * RaceSpeed * direction
	
		if direction != Vector2.ZERO:
			velocity = velocity.move_toward(TargetVelocity, ACELERATION * delta)
		else:
			velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		
func anim_controller():
	if not is_attacking:
		if velocity.x < 0:
			animations.flip_h = true
			area_attack.scale.x = -1
		if velocity.x > 0:
			animations.flip_h = false
			area_attack.scale.x = 1
	
	
		if velocity != Vector2.ZERO:
			animations.play("run")
		else:
			animations.play("idle")
		
func hits():
	if not is_attacking:
		if Warrior:
			is_attacking = true
			damage(BASE_STRENGHT * RaceStrenght)
			animations.play("attack")
			await animations.animation_finished
			is_attacking = false
		if Lancer:
			is_attacking = true
			damage(BASE_STRENGHT * RaceStrenght)
			animations.play("attack")
			await animations.animation_finished
			is_attacking = false
				
func damage(dano):
	var inimigos = area_attack.get_overlapping_bodies()
	for inimigo in inimigos:
		if inimigo.has_method("get_dmg"):
			inimigo.get_dmg(dano)
