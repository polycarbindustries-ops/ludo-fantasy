shader_type canvas_item;
uniform float speed=0.22;
uniform vec4 water_tint:source_color=vec4(0.35,0.62,0.58,1.0);
void fragment(){
 vec2 uv=UV;
 float ripple=sin(uv.x*19.0+TIME*speed+sin(uv.y*13.0))*0.018;
 float shine=0.035*sin(TIME*1.4+uv.x*45.0+uv.y*9.0);
 COLOR=texture(TEXTURE,uv)*vec4(water_tint.rgb+ripple+shine,water_tint.a);
}
