btn_x = display_get_gui_width() - btn_w * 2 - 40;
btn_y = display_get_gui_height() - btn_h * 2 - 40;
// @desc Battle flow - Claude's help with this one.
if (press_timer > 0) press_timer--;

var _z = keyboard_check_pressed(ord("Z"));
var _x = keyboard_check_pressed(ord("X"));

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
	if (state == states.playerchoose && b = menu_index) btn_anim[b]++;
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
		current_battle_message = "Pick a card. Z: play	X: back";
		var _n = array_length(hand);
		
	if (_n > 0) {
		if (keyboard_check_pressed(vk_left)) selected = (selected - 1 + _n) mod _n;
		if (keyboard_check_pressed(vk_right)) selected = (selected + 1) mod _n;
		
		if (_z) {
			last_card = hand[selected];
			var _r = calc_damage(last_card, obj_enemy);
			last_dmg = _r.dmg;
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
		if (last_mult >= 2)		_note = "It did a lot of damage!";
		else if (last_mult < 1) _note = "It didn't do much..";
		
		current_battle_message = "You played " + last_card.element + " " + last_card.rank + " for " + string(last_dmg) + "!" + _note;
	break;
		
	case states.enemyattack:
		current_battle_message = "The opponent makes their call!";
		
		if (!enemy_has_attacked) {
			enemy_has_attacked = true;
			obj_player.hp -= obj_enemy.myattack;
			
			if (obj_player.hp <= 0) {
				state = states.battleend;
				alarm[3] = 90;
			} else {
				alarm[2] = 60;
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
			current_battle_message = "You won the battle! Gained EXP!";
			// exp code
			
			if (_z) {
				variable_struct_set(global.save_data.flags, "beat_tutorial", true);
				global.load_pending = true;
				room_goto(asset_get_index(global.save_data.room_name));
			}
		} 
		else {
			current_battle_message = "You ran out of cards.. Looks like the Joke is on you!";
			if (_z) { state = states.blackout; fade = 0; blackout_timer = 0; }
		}
		break;
		
	case states.blackout:
		current_battle_message = global.save_data.name + " blacked out!";
		fade = min(1, fade + 0.02);
		
		if (fade >= 1) {
			blackout_timer++;
			if (blackout_timer > 90) {
				var _d = global.save_data;
				_d.px = _d.spawn_x;
				_d.py = _d.spawn_y;
				_d.facing = 1;
				global.load_pending = true;
				room_goto(asset_get_index(_d.spawn_room));
			}
		}
		break;
		
	default:
		state = states.battlestart;
		break;
}