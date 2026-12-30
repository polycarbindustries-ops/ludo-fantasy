extends RefCounted
const GOAL:=57
static func can_leave_home(roll:int,allow_one_or_six:=false)->bool: return roll==6 or (allow_one_or_six and roll==1)
static func can_move(position:int,roll:int)->bool: return position>=0 and position<GOAL and roll>0 and position+roll<=GOAL
static func is_safe_tile(index:int)->bool: return index in [0,8,13,21,26,34,39,47]
static func can_capture(_landing:int,count:int,safe:=false,blockade:=false)->bool: return not safe and not blockade and count==1
static func next_player(current:int,players:int,six:bool,captured:bool,goal:bool)->int: return current if six or captured or goal else (current+1)%players
static func triple_six_forfeit(streak:int,enabled:=true)->bool: return enabled and streak>=3
static func has_won(pawns:Array[int])->bool:
 for p in pawns:
  if p!=GOAL: return false
 return true
static func apply_twist(kind:String,position:int,opponent:=-1)->Dictionary:
 if kind=="leaf": return {"position":mini(position+3,GOAL),"swapped":false}
 if kind=="swirl" and opponent>=0: return {"position":opponent,"swapped":true}
 return {"position":position,"swapped":false}
