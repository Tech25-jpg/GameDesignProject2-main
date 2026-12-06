display_set_gui_size(1366, 768);

if (audio_is_playing(snd_sky_full_of_stars28)) {
    audio_stop_sound(snd_sky_full_of_stars28);
}

if (!audio_is_playing(snd_stage_3_boss)) {
    audio_play_sound(snd_stage_3_boss, 1, true);
}
/// @desc - battle controller
enum states {
	battlestart,
	playerchoose,
	playercards,
	playerdeck,
	playerbag,
	runask,
	playerdealdamage,
	enemyattack,
	enemyend,
	battleend,
	blackout
}

state = states.battlestart;
alarm[0] = 60;

flash_alpha = 0;
flash_timer = 0;

enemy_has_attacked = false;
current_battle_message = "";
global.save_data.spawn_x = obj_player.x;
global.save_data.spawn_y = obj_player.y;

if (!variable_global_exists("battle_bg")) global.battle_bg = spr_bg_battle_tutorial;
battle_bg = global.battle_bg;

// Battle menu, elements, coverages, etc.
menu_index = 0;
press_timer = 0;
press_index = -1;

elements = ["Fire", "Water", "Grass"];
elem_beats = { Fire: "Grass", Grass: "Water", Water: "Fire" };
elem_colors = { Fire: c_red, Water: c_aqua, Grass: c_lime };

rank_names = ["Seven", "Ten", "Jack", "Queen", "King", "Ace"];
rank_power = [5, 7, 8, 9, 10, 11];

card_pool = [];
for (var e = 0; e < array_length(elements); e++) {
	for (var r = 0; r < array_length(rank_names); r++) {
		array_push(card_pool, {
			element: elements[e],
			rank: rank_names[r],
			rank_i: r,
			power: rank_power[r]
		});
	}
}

deck = [];
repeat (2) {
	for (var i = 0; i < array_length(card_pool); i++) array_push(deck, card_pool[i]);
}
deck = array_shuffle(deck);

hand = [];
while (array_length(hand) < 5 && array_length(deck) > 0) {
	array_push(hand, array_pop(deck));
}
selected = 0;

last_card = undefined;
last_dmg = 0;
last_mult = 1;

// DMG Calc
calc_damage = function(_card, _target) {
	var _em = 1;
	if (variable_struct_get(elem_beats, _card.element) == _target.element) _em = 2;
	else if (variable_struct_get(elem_beats, _target.element) == _card.element) _em = 0.5;
	
	var _target_rank = array_get_index(rank_names, _target.rank);
	var _rm = 1;
	if (_card.rank_i > _target_rank) _rm = 1.5;
	else if (_card.rank_i < _target_rank) _rm = 0.75;
	
	var _mult = min(_em * _rm, 3);
	return { dmg: max(1, round(_card.power * _mult)), mult: _mult };
};
// Inventory
bag = [ { name: "Healing Tonic", heal: 10, count: 2 } ];
bag_index = 0;

// Forfeit
run_choice = 1;
fade = 0;
blackout_timer = 0;

// Btn layout
btn_scale = 4;
btn_w = sprite_get_width(spr_fight_btn) * btn_scale;
btn_h = sprite_get_height(spr_fight_btn) * btn_scale;
btn_x = display_get_gui_width() - btn_w * 2 - 40;
btn_y = display_get_gui_height() - btn_h * 2 - 40;

btn_anim = [0, 0, 0, 0];
btn_speed = 6;
last_mx = -1;
last_my = -1;

story_lock = variable_global_exists("battle_story") ? global.battle_story : false;
global.battle_story = false;

pmon = { element: "Water", rank: "Jack" };
enemy_card = undefined;
enemy_dmg = 0;
enemy_mult = 1;
enemy_start_hp = -1;

// Level & EXP
player_level = 5;
xp = 0;
xp_max = 100;
xp_shown = 0;
xp_awarded = false;
hp_shown = -1;

player_atk_mult = 1;
player_def_mult = 1;

enemy_moves = [
	{ name: "Bash", element: "Normal", power: 6, effect: "" },
	{ name: "Soak Spray", element: "Water", power: 8, effect: "" },
	{ name: "Hiss", element: "", power: 0, effect: "atk_down" },
	{ name: "Tail Feather", element: "", power: 0, effect: "def_down" }
];
enemy_move = undefined;

draw_bar = function(_spr, _x, _y, _s, _ox, _oy, _w, _h, _frac, _col) {
	draw_sprite_ext(_spr, 0, _x, _y, _s, _s, 0, c_white, 1);
	_frac = clamp(_frac, 0, 1);
	if (_frac > 0) {
		draw_set_color(_col);
		draw_rectangle(_x + _ox * _s, _y + _oy * _s, _x + (_ox + _w * _frac) * _s - 1, _y + (_oy + _h) * _s - 1, false);
		draw_set_color(c_white);
	}
};


enemy_max = -1;        
enemy_hp_shown = -1;

if (!variable_global_exists("battle_foe")) global.battle_foe = "";

end_battle = function(_won) {
	var _flags = global.save_data.flags;

	if (global.battle_foe == "hotdog") {
		var _n = variable_struct_exists(_flags, "sodas") ? variable_struct_get(_flags, "sodas") : 0;
		variable_struct_set(_flags, "sodas", _n + 1);                 
		variable_struct_set(_flags, "hotdog_done", true);
		if (!_won) global.save_data.money = max(0, global.save_data.money - 10);
	}
	else if (_won) {
		variable_struct_set(_flags, "beat_tutorial", true);
	}

	global.battle_foe = "";
	global.load_pending = true;
	room_goto(asset_get_index(global.save_data.room_name));
};

end_battle = function(_won) {
	if (!variable_global_exists("save_data") || !is_struct(global.save_data)) {
		global.save_data = {};
	}
	if (!variable_struct_exists(global.save_data, "flags") || !is_struct(global.save_data.flags)) {
		global.save_data.flags = {};
	}
	var _flags = global.save_data.flags;

	if (global.battle_foe == "hotdog") {
		var _n = variable_struct_exists(_flags, "sodas") ? variable_struct_get(_flags, "sodas") : 0;
		variable_struct_set(_flags, "sodas", _n + 1);
		variable_struct_set(_flags, "hotdog_done", true);
		if (!_won) {
			var _money = variable_struct_exists(global.save_data, "money") ? global.save_data.money : 0;
			global.save_data.money = max(0, _money - 10);
		}
	}
	else if (_won) {
		variable_struct_set(_flags, "beat_tutorial", true);
	}

	global.battle_foe = "";
	global.save_data.room_name = "rm_casino_outside";
	global.load_pending = true;
	audio_stop_sound(snd_stage_3_boss);
	audio_play_sound(snd_sky_full_of_stars28, 1, true);
	global.battle_foe = "";
	global.save_data.room_name = "rm_casino_outside";
	global.load_pending = true;
	room_goto(rm_casino_outside);
};