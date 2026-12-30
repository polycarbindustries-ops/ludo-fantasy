extends Node
signal environment_changed(time_of_day:String,season:String,weather:String)
var times:=["Morning","Afternoon","Sunset","Night"]
var seasons:=["Spring","Summer","Monsoon","Winter"]
var weathers:=["Sunny","Monsoon","Windy","Misty"]
var ti:=0
var si:=0
var wi:=0
func cycle_time()->void: ti=(ti+1)%4; _emit()
func cycle_season()->void: si=(si+1)%4; _emit()
func cycle_weather()->void: wi=(wi+1)%4; _emit()
func _emit()->void: environment_changed.emit(times[ti],seasons[si],weathers[wi])

func emit_current()->void: _emit()
