extends RefCounted
static func make_tile_anchors() -> Array[Vector2]:
 var a: Array[Vector2]=[]
 for i in range(52):
  var side:=int(i/13); var step:=i%13
  match side:
   0: a.append(Vector2(230+step*51.7,455))
   1: a.append(Vector2(903,455+step*51.7))
   2: a.append(Vector2(903-step*51.7,1128))
   _: a.append(Vector2(230,1128-step*51.7))
 for player in range(4):
  var d:Vector2=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][player]
  for j in range(5): a.append(Vector2(566,790)+d*(j+1)*58)
 return a
static func make_home_slots() -> Array[Vector2]:
 var a:Array[Vector2]=[]
 for c in [Vector2(285,510),Vector2(850,510),Vector2(285,1070),Vector2(850,1070)]:
  for i in range(4): a.append(c+Vector2((i%2)*76-38,int(i/2)*76-38))
 return a
