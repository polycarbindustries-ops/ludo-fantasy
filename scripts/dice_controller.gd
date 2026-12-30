extends Node
signal roll_started
signal roll_finished(value:int)
var rng:=RandomNumberGenerator.new()
var busy:=false
func _ready()->void: rng.randomize()
func roll()->int:
 if busy: return 0
 busy=true; roll_started.emit()
 var value:=rng.randi_range(1,6)
 await get_tree().create_timer(0.72).timeout
 busy=false; roll_finished.emit(value)
 return value
