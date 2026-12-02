btn_x = display_get_gui_width() - btn_w * 2 - 40;
btn_y = display_get_gui_height() - btn_h * 2 - 40;
// @desc Battle flow - Claude's help with this one.
if (press_timer > 0) press_timer--;

var _z = keyboard_check_pressed(ord("Z"));
var _x = keyboard_check_pressed(ord("X"));

if (hp_shown == -1) hp_shown = obj_player.hp;
hp_shown = lerp(hp_shown, obj_player.hp, 0.1);
xp_shown = lerp(xp_shown, xp, 0.05);

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _mouse_moved = (_mx != last_mx || _my != last_my);
last_mx = _mx;
last_my = _my;

var _hover = -1;
if (state == states.playerchoose) {
	for (var b = 0; b < 4; b++) {
		var _bx = btn_x + (b mod 2) * btn_w;
		var _by = btn_y + (b div 2) * btn_h;
		if (point_in_rectangle(_mx, _my, _bx, _by, _bx + btn_w - 1, _by + btn_h - 1)) _hover = b;
	}
}

if (_hover != -1 && _mouse_moved) menu_index = _hover;

var _click = (_hover != -1 && mouse_check_button_pressed(mb_left));
if (_click) menu_index = _hover;

for (var b = 0; b < 4; b++) {
	if (state == states.playerchoose && b == menu_index) btn_anim[b]++;
	else btn_anim[b] = 0;
}

switch (state) {
	case states.battlestart:
		current_battle_message = "A challenger steps up to the table!";
		break;
		
	case states.playerchoose:
		current_battle_message = "Choose your card move!";
		
		var _col = menu_index mod 2;
		var _row = menu_index div 2;
		if (keyboard_check_pressed(vk_left) || keyboard_check_pressed(vk_right)) _col = 1 - _col;
		if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(vk_down)) _row = 1 - _row;
		menu_index = _row * 2 + _col;
		
		if (_z || _click) {
			press_timer = 8;
			press_index = menu_index;
			if (menu_index == 0)	  { state = states.playercards; selected = 0; }
			else if (menu_index == 1) { state = states.playerdeck; }
			else if (menu_index == 2) { state = states.playerbag; bag_index = 0; }
			else					  { state = states.runask; run_choice = 1; }
		}
		break;
		
	case states.playercards:
	if (enemy_start_hp == -1) enemy_start_hp = obj_enemy.hp;
	if (story_lock && obj_enemy.hp <= enemy_start_hp / 2) story_lock = false;
		
		var _n = array_length(hand);
		
		var _water = 0;
		for (var _k = 0; _k < _n; _k++) if (hand[_k].element == "Water") _water++;
		var _story = story_lock && _water > 0;
		
		current_battle_message = _story ? "Your water monster leads. Play a water card.":"Pick a card. Z: play  X: back";
		
	if (_n > 0) {
		if (keyboard_check_pressed(vk_left)) selected = (selected - 1 + _n) mod _n;
		if (keyboard_check_pressed(vk_right)) selected = (selected + 1) mod _n;
		
		var _locked = _story && hand[selected].element != "Water";
		
		if (_z && !_locked) {
			last_card = hand[selected];
			var _r = calc_damage(last_card, obj_enemy);
			last_dmg = _r.dmg;
			last_dmg = max(1, round(last_dmg * player_atk_mult));
			last_mult = _r.mult;
			obj_enemy.hp -= last_dmg;
			
			array_delete(hand, selected, 1);
			if (array_length(deck) > 0) array_push(hand, array_pop(deck));
			selected = clamp(selected, 0, max(0, array_length(hand) - 1));
			
			state = states.playerdealdamage;
			alarm[1] = 60;
		}
	}
	
	if (_x) state = states.playerchoose;
break;

case states.playerdeck:
	current_battle_message = "Cards left in your deck.";
	if (_x || _z) state = states.playerchoose;
	break;
	
	case states.playerbag:
		current_battle_message = "Choose an item. Z: use  X: back";
		if (keyboard_check_pressed(vk_up))	bag_index = max(0, bag_index - 1);
		if (keyboard_check_pressed(vk_down)) bag_index = min(array_length(bag) -1, bag_index + 1);
		
		if (_z) {
			var _item = bag[bag_index];
			if (_item.count > 0 && obj_player.hp < obj_player.max_hp) {
				_item.count--;
				obj_player.hp = min(obj_player.max_hp, obj_player.hp + _item.heal);
				state = states.enemyattack;
			}
		}
		if (_x) state = states.playerchoose;
		break;
		
	case states.runask:
	current_battle_message = "Forfeit the match?";
	if (keyboard_check_pressed(vk_up))	run_choice = 0;
	if (keyboard_check_pressed(vk_down)) run_choice = 1;
	
	if (_x) {
		state = states.playerchoose;
	}
	else if (_z) {
		if (run_choice == 0) { state = states.blackout; fade = 0; blackout_timer = 0; }
		else state = states.playerchoose;
	}
	break;
		
	case states.playerdealdamage:
		var _note = "";
		if (last_mult >= 2)			_note = "It hit hard!";
		else if (last_mult < 1)		_note = "It didn't do much..";
		
		current_battle_message = "You played " + last_card.element + " " + last_card.rank + " for " + string(last_dmg) + "!" + _note;
	break;
		
	case states.enemyattack:
	if (!enemy_has_attacked) {
		enemy_has_attacked = true;
		enemy_move = enemy_moves[irandom(array_length(enemy_moves) - 1)];
		enemy_dmg = 0;
		enemy_mult = 1;

		if (enemy_move.power > 0) {
			if (enemy_move.element == "Normal") {
				enemy_dmg = enemy_move.power;
			}
			else {
				var _atk = { element: enemy_move.element, rank_i: array_get_index(rank_names, obj_enemy.rank), power: enemy_move.power };
				var _er = calc_damage(_atk, pmon);
				enemy_dmg = _er.dmg;
				enemy_mult = _er.mult;
			}
			enemy_dmg = max(1, round(enemy_dmg * player_def_mult));
			obj_player.hp -= enemy_dmg;
		}
		else if (enemy_move.effect == "atk_down") player_atk_mult = max(0.5, player_atk_mult - 0.2);
		else if (enemy_move.effect == "def_down") player_def_mult = min(1.6, player_def_mult + 0.2);

		if (obj_player.hp <= 0) {
			fade = 0;
			blackout_timer = 0;
			state = states.blackout;
		} else {
			alarm[2] = 60;
		}
	}

	if (enemy_move != undefined) {
		if (enemy_move.effect == "atk_down")      current_battle_message = "The monster used Hiss! Your attacks got weaker.";
		else if (enemy_move.effect == "def_down") current_battle_message = "The monster used Tail Feather! Your defense dropped.";
		else {
			var _dnote = "";
			if (enemy_mult >= 2)      _dnote = " It hit hard!";
			else if (enemy_mult < 1)  _dnote = " It didn't do much..";
			current_battle_message = "The monster used " + enemy_move.name + " for " + string(enemy_dmg) + "!" + _dnote;
		}
	}
	break;
		
	case states.enemyend:
		enemy_has_attacked = false;
		current_battle_message = "End of round.";
		
		state = states.playerchoose;
		break;
		
	case states.battleend:
		if (obj_enemy.hp <= 0) {
			if (!xp_awarded) { 
				xp_awarded = true; 
				xp = xp_max; 
			}
			
			if (xp_shown > xp_max - 1) {
				player_level = 6;
				current_battle_message = "You won! Your monster grew to Lv. 6!";
		} else {
				current_battle_message = "You won the battle! Gained EXP!";
		}
		
		if (_z && xp_shown > xp_max - 1) {
			if (!variable_global_exists("save_data") || !is_struct(global.save_data)) {
				global.save_data = {};
			}
			variable_struct_set(global.save_data, "flags", variable_struct_exists(global.save_data, "flags") ? global.save_data.flags : {});
			variable_struct_set(global.save_data.flags, "beat_tutorial", true);
			global.load_pending = true;
			room_goto(rm_casino_outside);
		}
		
		fade = 0;
		blackout_timer = 0;
		state = states.blackout

	if (_z && xp_shown > xp_max - 1) {
		variable_struct_set(global.save_data.flags, "beat_tutorial", true);
		global.load_pending = true;
		room_goto(asset_get_index(global.save_data.room_name));
	}
	
} else {
	fade = 0;
	blackout_timer = 0;
	state = states.blackout;
}
break;
		
	case states.blackout:
		current_battle_message = (variable_global_exists("save_data") && is_struct(global.save_data) && variable_struct_exists(global.save_data, "name") ? global.save_data.name : "Player") + " blacked out!";
		fade = min(1, fade + 0.02);
		
		if (fade >= 1) {
			blackout_timer++;
			if (blackout_timer > 90) {
				if (!variable_global_exists("save_data") || !is_struct(global.save_data)) {
					global.save_data = {};
				}
				var _d = global.save_data;
				_d.px = 900;
				_d.py = 431;
				_d.facing = 3;
				global.load_pending = true;
				room_goto(rm_casino_outside);
			}
		}
		break;
		
	default:
		state = states.battlestart;
		break;
}
