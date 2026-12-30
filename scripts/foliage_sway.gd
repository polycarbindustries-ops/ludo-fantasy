extends Node2D
@export var amplitude:=2.5
@export var speed:=1.1
var origin:=Vector2.ZERO
func _ready()->void: origin=position
func _process(_delta:float)->void: position=origin+Vector2(sin(Time.get_ticks_msec()/1000.0*speed)*amplitude,0)
