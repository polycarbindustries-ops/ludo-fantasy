extends Node2D
const Board=preload("res://scripts/board_registry.gd")
const Rules=preload("res://scripts/ludo_rules.gd")
const Dice=preload("res://scripts/dice_controller.gd")
const Env=preload("res://scripts/season_weather.gd")
var tile_points:Array[Vector2]=[]
var home_points:Array[Vector2]=[]
var pawns=[[ -1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1]]
var colors=[Color("#c77a32"),Color("#6c9db0"),Color("#d6b65d"),Color("#67916b")]
var current_player:=0
var selected_mode:="Pass & Play 2P"
var screen:="Home"
var locked:=false
var status_label:Label
var dice_label:Label
var box:VBoxContainer
var roll_button:Button
var dice:Node
var env:Node
var cam:Camera2D
var board_texture:Texture2D
var animal_textures:Array[Texture2D]=[]
var dice_texture:Texture2D
var dice_visual:TextureRect
var dice_dust:GPUParticles2D
func _ready()->void:
 tile_points=Board.make_tile_anchors(); home_points=Board.make_home_slots()
 board_texture=_load_board_texture("res://assets/board_master.jpg")
 animal_textures=[_load_png_texture("res://assets/lion.png"),_load_png_texture("res://assets/elephant.png"),_load_png_texture("res://assets/giraffe.png"),_load_png_texture("res://assets/gorilla.png")]
 dice_texture=_load_png_texture("res://assets/dice_sandstone.png")
 _make_markers()
 dice=Dice.new(); add_child(dice)
 env=Env.new(); add_child(env); env.environment_changed.connect(_environment_changed)
 cam=Camera2D.new(); add_child(cam); cam.position=Vector2(540,960)
 _make_ui(); _make_dice_dust(); _show("Home"); queue_redraw()
func _load_png_texture(path:String)->Texture2D:
 var image:=Image.new()
 var err:=image.load(path)
 if err!=OK:
  push_error("Unable to load PNG asset: "+path)
  return null
 return ImageTexture.create_from_image(image)
func _load_board_texture(path:String)->Texture2D:
 var bytes:=FileAccess.get_file_as_bytes(path)
 var image:=Image.new()
 var err:=image.load_jpg_from_buffer(bytes)
 if err!=OK:
  push_error("Unable to decode board JPEG stored at "+path)
  return null
 return ImageTexture.create_from_image(image)
func _make_markers()->void:
 for i in range(tile_points.size()):
  var m:=Marker2D.new(); m.name="TileAnchor_%02d"%i; m.position=tile_points[i]
  m.set_script(load("res://scripts/pressure_tile.gd")); m.set("weight",[1.2,1.6,0.7,1.2][int(i/18)])
  var dust:=GPUParticles2D.new(); dust.name="Dust"; dust.amount=16; dust.one_shot=true; dust.explosiveness=0.92; dust.lifetime=0.42
  var particles:=ParticleProcessMaterial.new()
  particles.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
  particles.emission_sphere_radius=9.0
  particles.direction=Vector3(0,-1,0); particles.spread=180.0
  particles.gravity=Vector3(0,95,0)
  particles.initial_velocity_min=18.0; particles.initial_velocity_max=46.0
  particles.scale_min=0.8; particles.scale_max=2.0
  particles.color=Color(0.72,0.62,0.45,0.85)
  dust.process_material=particles
  var speck:=QuadMesh.new(); speck.size=Vector2(5,5); dust.draw_pass_1=speck
  m.add_child(dust); add_child(m)
 for i in range(home_points.size()):
  var h:=Marker2D.new(); h.name="HomeSlot_%02d"%i; h.position=home_points[i]; add_child(h)
func _draw()->void:
 # Procedural deep-jungle backdrop behind the board.
 draw_rect(Rect2(Vector2.ZERO,Vector2(1080,1920)),Color("#10251c"))
 for i in range(34):
  var x:float = float((i*173+41)%1080)
  var y:float = float((i*293+97)%1920)
  var r:float = 34.0 + float(i%5)*13.0
  draw_circle(Vector2(x,y),r,Color(0.10,0.23,0.15,0.32))
  draw_circle(Vector2(x+9,y-7),r*0.42,Color(0.22,0.34,0.18,0.18))
 if board_texture:
  var source_size:Vector2 = board_texture.get_size()
  var scale_factor:float = minf(1080.0/source_size.x,1920.0/source_size.y)
  var fitted_size:Vector2 = source_size*scale_factor
  var board_rect:=Rect2((Vector2(1080,1920)-fitted_size)*0.5,fitted_size)
  draw_texture_rect(board_texture,board_rect,false)
 # Draw actual animal pawn sprites only; no coloured-circle stand-ins.
 for player in range(4):
  var pawn_texture:Texture2D = animal_textures[player] if player < animal_textures.size() else null
  if pawn_texture == null:
   continue
  for pawn_index in range(4):
   var position_index:int = pawns[player][pawn_index]
   var pawn_position:Vector2 = home_points[player*4+pawn_index] if position_index < 0 else tile_points[clampi(position_index,0,tile_points.size()-1)]
   var pawn_size:=Vector2(58,68)
   _draw_contact_shadow(pawn_position+Vector2(0,23),24,8,0.34)
   var pawn_rect:=Rect2(pawn_position-pawn_size*0.5,pawn_size)
   draw_texture_rect(pawn_texture,pawn_rect,false)
func _make_ui()->void:
 var layer:=CanvasLayer.new(); add_child(layer)
 var root:=Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); layer.add_child(root)
 var title:=Label.new(); title.text="LUDO FANTASY"; title.position=Vector2(0,65); title.size=Vector2(1080,90); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; title.add_theme_font_size_override("font_size",50); root.add_child(title)
 var env_label:=Label.new(); env_label.name="Environment"; env_label.position=Vector2(0,160); env_label.size=Vector2(1080,42); env_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; env_label.add_theme_font_size_override("font_size",21); root.add_child(env_label)
 status_label=Label.new(); status_label.position=Vector2(50,1510); status_label.size=Vector2(980,60); status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; status_label.add_theme_font_size_override("font_size",27); root.add_child(status_label)
 dice_visual=TextureRect.new(); dice_visual.texture=dice_texture; dice_visual.position=Vector2(475,1555); dice_visual.size=Vector2(130,100); dice_visual.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; dice_visual.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; root.add_child(dice_visual)
 dice_label=Label.new(); dice_label.text=""; dice_label.visible=false; dice_label.position=Vector2(430,1575); dice_label.size=Vector2(220,75); dice_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; dice_label.add_theme_font_size_override("font_size",44); root.add_child(dice_label)
 box=VBoxContainer.new(); box.position=Vector2(150,1670); box.size=Vector2(780,215); box.add_theme_constant_override("separation",10); root.add_child(box)
func _button_style(fill:Color,border:Color)->StyleBoxFlat:
 var style:=StyleBoxFlat.new()
 style.bg_color=fill
 style.border_color=border
 style.set_border_width_all(3)
 style.set_corner_radius_all(13)
 style.shadow_color=Color(0,0,0,0.38)
 style.shadow_size=5
 style.shadow_offset=Vector2(0,3)
 style.content_margin_left=22
 style.content_margin_right=22
 style.content_margin_top=9
 style.content_margin_bottom=9
 return style
func _btn(label:String,call:Callable)->Button:
 var b:=Button.new()
 b.text=label
 b.custom_minimum_size=Vector2(0,58)
 b.add_theme_font_size_override("font_size",23)
 b.add_theme_color_override("font_color",Color("#fff0cf"))
 b.add_theme_color_override("font_hover_color",Color("#ffffff"))
 b.add_theme_color_override("font_pressed_color",Color("#f7d58a"))
 b.add_theme_stylebox_override("normal",_button_style(Color("#553a25"),Color("#c69b53")))
 b.add_theme_stylebox_override("hover",_button_style(Color("#76502d"),Color("#f1d18a")))
 b.add_theme_stylebox_override("pressed",_button_style(Color("#382719"),Color("#d5ad68")))
 b.add_theme_stylebox_override("disabled",_button_style(Color("#3a332b"),Color("#75664d")))
 b.pressed.connect(call)
 return b
func _show(name:String)->void:
 screen=name
 for c in box.get_children(): c.queue_free()
 match name:
  "Home":
   status_label.text="A wild jungle board adventure"
   box.add_child(_btn("PLAY",func():_show("Mode")))
   box.add_child(_btn("RULES & SETTINGS",func():_show("Settings")))
  "Mode":
   status_label.text="Choose your game"
   box.add_child(_btn("PASS & PLAY 2P",func():_start("Pass & Play 2P")))
   box.add_child(_btn("PASS & PLAY 4P",func():_start("Pass & Play 4P")))
   box.add_child(_btn("VS SMART BOT",func():_start("VS Bot")))
   box.add_child(_btn("BACK",func():_show("Home")))
  "Game":
   status_label.text = "Player " + str(current_player + 1) + " • Roll to move"
   roll_button=_btn("ROLL DICE",_roll); box.add_child(roll_button)
   box.add_child(_btn("PAUSE",func():_show("Pause")))
  "Pause":
   status_label.text="Game paused"
   box.add_child(_btn("RESUME",func():_show("Game")))
   box.add_child(_btn("HOME",func():_show("Home")))
  "Settings":
   status_label.text="Environment options"
   box.add_child(_btn("CYCLE DAY / NIGHT",func():env.cycle_time()))
   box.add_child(_btn("CYCLE SEASON",func():env.cycle_season()))
   box.add_child(_btn("CYCLE WEATHER",func():env.cycle_weather()))
   box.add_child(_btn("BACK",func():_show("Home")))
  "Results":
   status_label.text = "PLAYER " + str(current_player + 1) + " WINS"
   box.add_child(_btn("PLAY AGAIN",func():_start(selected_mode)))
   box.add_child(_btn("HOME",func():_show("Home")))
func _start(mode:String)->void:
 selected_mode=mode; current_player=0
 pawns=[[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1],[-1,-1,-1,-1]]
 _show("Game"); queue_redraw()
func _roll() -> void:
 if locked or screen != "Game":
  return
 locked = true
 roll_button.disabled = true
 var value: int = await dice.roll()
 dice_label.text = ""
 _dice_bounce()
 if is_instance_valid(dice_dust): dice_dust.restart()
 _shake()
 var chosen: int = -1
 for i in range(4):
  if pawns[current_player][i] < 0 and Rules.can_leave_home(value):
   chosen = i
   break
  if pawns[current_player][i] >= 0 and Rules.can_move(pawns[current_player][i], value):
   chosen = i
   break
 if chosen >= 0:
  if pawns[current_player][chosen] < 0:
   pawns[current_player][chosen] = 0
  else:
   pawns[current_player][chosen] += value
  var anchor_index: int = clampi(pawns[current_player][chosen], 0, tile_points.size() - 1)
  var anchor = get_node_or_null("TileAnchor_%02d" % anchor_index)
  if anchor != null and anchor.has_method("press"):
   anchor.press()
   await get_tree().create_timer(0.18).timeout
   anchor.release()
 if Rules.has_won(pawns[current_player]):
  _show("Results")
 else:
  var players: int = 2 if selected_mode == "Pass & Play 2P" else 4
  current_player = Rules.next_player(current_player, players, value == 6, false, false)
  status_label.text = "Player " + str(current_player + 1) + " - Rolled " + str(value)
 queue_redraw()
 locked = false
 if is_instance_valid(roll_button):
  roll_button.disabled = false
func _dice_bounce()->void:
 dice_label.position=Vector2(430,1575); dice_label.rotation=0
 dice_visual.position=Vector2(475,1555); dice_visual.rotation=0; dice_visual.scale=Vector2.ONE
 var t:=create_tween(); t.set_parallel(true)
 t.tween_property(dice_label,"position",Vector2(430,1535),0.18)
 t.tween_property(dice_label,"rotation",TAU*2,0.52)
 t.tween_property(dice_visual,"position",Vector2(475,1518),0.18)
 t.tween_property(dice_visual,"rotation",TAU*2,0.52)
 t.tween_property(dice_visual,"scale",Vector2(1.12,1.12),0.18)
 t.chain().tween_property(dice_label,"position",Vector2(430,1575),0.18).set_trans(Tween.TRANS_BOUNCE)
 t.parallel().tween_property(dice_visual,"position",Vector2(475,1555),0.18).set_trans(Tween.TRANS_BOUNCE)
 t.parallel().tween_property(dice_visual,"rotation",0.0,0.18)
 t.parallel().tween_property(dice_visual,"scale",Vector2.ONE,0.18)
func _draw_contact_shadow(center:Vector2, radius_x:float, radius_y:float, alpha:float)->void:
 var points:=PackedVector2Array()
 for i in range(24):
  var angle:=TAU*float(i)/24.0
  points.append(center+Vector2(cos(angle)*radius_x,sin(angle)*radius_y))
 draw_colored_polygon(points,Color(0,0,0,alpha))
func _make_dice_dust()->void:
 dice_dust=GPUParticles2D.new(); dice_dust.name="DiceDust"; dice_dust.position=Vector2(540,1648)
 dice_dust.amount=24; dice_dust.one_shot=true; dice_dust.explosiveness=0.96; dice_dust.lifetime=0.46
 var material:=ParticleProcessMaterial.new()
 material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; material.emission_sphere_radius=5.0
 material.direction=Vector3(0,-1,0); material.spread=180.0; material.gravity=Vector3(0,105,0)
 material.initial_velocity_min=16.0; material.initial_velocity_max=52.0
 material.scale_min=0.7; material.scale_max=1.8; material.color=Color(0.72,0.61,0.44,0.78)
 dice_dust.process_material=material
 var particle_mesh:=QuadMesh.new(); particle_mesh.size=Vector2(5,5); dice_dust.draw_pass_1=particle_mesh
 add_child(dice_dust)
func _shake()->void:
 var t:=create_tween(); t.tween_property(cam,"offset",Vector2(5,-3),0.04); t.tween_property(cam,"offset",Vector2.ZERO,0.1)
 if OS.has_feature("android"): Input.vibrate_handheld(35)
func _environment_changed(tod:String,season:String,weather:String)->void:
 var label=get_node_or_null("CanvasLayer/Control/Environment")
 if label: label.text = str(tod) + " - " + str(season) + " - " + str(weather)
 if tod=="Night": self_modulate=Color(0.55,0.65,0.9)
 elif tod=="Sunset": self_modulate=Color(1.0,0.78,0.62)
 else: self_modulate=Color.WHITE
func _unhandled_input(event:InputEvent)->void:
 if event.is_action_pressed("ui_cancel"):
  get_viewport().set_input_as_handled()
  if screen=="Game": _show("Pause")
  elif screen!="Home": _show("Home")
