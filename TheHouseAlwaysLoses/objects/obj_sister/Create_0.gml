walk_sprites = [spr_npc_gal_right, spr_npc_gal_up, spr_npc_gal_left, spr_npc_gal_down];
sprite_index = 0;
built_key = -1;

run_speed = 1;
path_start(pth_sister, run_speed, path_action_continue, true);
event_inherited();
// Claude use due to time crunch:
on_yes = function() {
	var _n = variable_struct_exists(global.save_data.flags, "sodas") ? variable_struct_get(global.save_data.flags, "sodas") : 0;
	if (_n > 0) {
		variable_struct_set(global.save_data.flags, "sodas", _n - 1);
		variable_struct_set(global.save_data.flags, "sister_drank", true);
	}
};

refresh = function() {
	var _drank = variable_struct_exists(global.save_data.flags, "sister_drank");
	var _has = variable_struct_exists(global.save_data.flags, "sodas") && variable_struct_get(global.save_data.flags, "sodas") > 0;

	choice_line = -1;
	yes_text = [];
	no_text = [];

	if (_drank) {
		text = ["*huff* *puff*... The train is out of puff.", "Best soda ever... The train needs to rest at the station now..."];
	}
	else if (_has) {
		text = [
			"Choo... choo... huff... puff...",
			"Is that SODA in your hand?! Trains run on soda!",
			"Will you give it to me?"
		];
		choice_line = 2;
		yes_text = [
			"Glug glug glug... AHHH!",
			"Best. Soda. Ever.",
			"...I think the train needs to rest at the station now.."
		];
		no_text = [
			"Awww... but I'm so thirsty!",
			"Come back.. Choo choo..."
		];
	}
	else {
		text = [
			"Choo choo! Chugga chugga!",
			"Express coming through! Make way!",
			"...Okay, maybe for one second. Choo choo!",
		];
	}
};