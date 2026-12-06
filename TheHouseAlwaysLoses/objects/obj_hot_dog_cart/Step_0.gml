// @desc Sidequesting, Claude assistance here:
if (instance_exists(obj_player_m) && obj_player_m.currently_talking == id) {
	variable_struct_set(global.save_data.flags, "met_hotdog", true);
}

var _met = variable_struct_exists(global.save_data.flags, "met_hotdog") ? 1 : 0;
var _brother = variable_struct_exists(global.save_data.flags, "met_brother") ? 1 : 0;
var _done = variable_struct_exists(global.save_data.flags, "hotdog_done") ? 1 : 0;
var _rich = (global.save_data.money >= soda_price) ? 1 : 0;
var _k = _met * 8 + _brother * 4 + _done * 2 + _rich;

show_debug_message("Hotdog flags -> met:" + string(_met) + " bro:" + string(_brother) + " done:" + string(_done) + " rich:" + string(_rich));
if (_k != built_key) {
	built_key = _k;
	refresh();
}