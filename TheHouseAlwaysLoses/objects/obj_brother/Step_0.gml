if (instance_exists(obj_player_m) && obj_player_m.currently_talking == id) {
	variable_struct_set(global.save_data.flags, "met_brother", true);
}