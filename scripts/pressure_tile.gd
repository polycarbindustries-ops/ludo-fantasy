extends Node2D
@export var weight:=1.0
@export var dip_pixels:=5.0
var home:=Vector2.ZERO
func _ready()->void: home=position
func press()->void:
 var t:=create_tween()
 t.tween_property(self,"position:y",home.y+clampf(weight,0.5,2.0)*dip_pixels,0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
 if has_node("Dust"): $Dust.restart()
func release()->void:
 var t:=create_tween()
 t.tween_property(self,"position",home,0.23).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
