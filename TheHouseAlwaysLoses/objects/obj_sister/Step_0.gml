var _drank = variable_struct_exists(global.save_data.flags, "sister_drank") ? 1 : 0;
var _n = variable_struct_exists(global.save_data.flags, "sodas") ? variable_struct_get(global.save_data.flags, "sodas") : 0;
var _k = _drank * 100 + _n;

if (_k != built_key) {
	built_key = _k;
	refresh();
}


var _near = instance_exists(obj_player_m) && point_distance(x, y, obj_player_m.x, obj_player_m.y) < 40;
var _talking = instance_exists(obj_player_m) && obj_player_m.currently_talking != noone;

if (_drank) path_speed = 0;
else path_speed = (_near || _talking) ? 0 : run_speed;

var _face = round(direction / 90) mod 4;         
sprite_index = walk_sprites[_face];

if (path_speed > 0) {
	image_speed = 1;                           
}
else {
	image_speed = 0;
	image_index = 0;                  
}