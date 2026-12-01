display_set_gui_size(1366, 768);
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

enemy_has_attacked = false;
current_battle_message = "";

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
btn_scale = 3;
btn_w = sprite_get_width(spr_fight_btn) * btn_scale;
btn_h = sprite_get_height(spr_fight_btn) * btn_scale;
btn_x = display_get_gui_width() - btn_h * 2 - 40;
btn_y = display_get_gui_height() - btn_h * 2 - 40;

btn_anim = [0, 0, 0, 0];
btn_speed = 6;
last_mx = -1;
last_my = -1;