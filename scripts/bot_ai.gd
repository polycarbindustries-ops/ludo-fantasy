extends RefCounted
static func choose_move(moves:Array[Dictionary],difficulty:String)->int:
 if moves.is_empty(): return -1
 var best:=0; var high:float=-INF
 for i in range(moves.size()):
  var m:=moves[i]; var score:=float(m.get("progress",0))
  if m.get("capture",false): score+=45
  if m.get("goal",false): score+=100
  if m.get("safe",false): score+=18
  if difficulty=="Easy": score=randf_range(0,100)
  elif difficulty=="Medium": score+=randf_range(-8,8)
  else: score+=float(m.get("threat_avoided",0))*1.5
  if score>high: high=score; best=i
 return best
