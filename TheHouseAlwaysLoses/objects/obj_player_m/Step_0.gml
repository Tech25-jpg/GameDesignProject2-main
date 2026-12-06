if (intro_pending && menu_state == MENU.CLOSED && currently_talking == noone) {
	intro_delay--;

	if (intro_delay <= 0) {
		intro_pending = false;
		variable_struct_set(global.save_data.flags, "arrived", true);

		var _name = global.save_data.name;
		dialogue = [
			"...This is barmy!",
			"I assumed the email was some kind of cruel joke, but turns out it was genuine, including the card itself!",
			"A free VIP membership, just for filling in a survey. Who gets that lucky?",
			"Well, " + _name + ", you won't win anything standing out here.",
			"The casino is straight ahead. I can feel free to look around here in this small town before heading north.",
			"(Press Z to talk to things. Press Enter to open the menu.)"
		];

		currently_talking = id;    
		choice_line = -1;           
		current_text_line_number = 0;
		current_text_index = 0;
		current_text = dialogue[0];
		image_speed = 0;
		image_index = 0;
	}
}

// SAVE/LOAD/MENU
var _card_target = (menu_state == MENU.CARD) ? 1 : 0;
card_anim = lerp(card_anim, _card_target, 0.2);
if (abs(card_anim - _card_target) < 0.01) card_anim = _card_target;

if (menu_state == MENU.CLOSED) {
	if (currently_talking == noone && keyboard_check_pressed(vk_enter)) {
		menu_state = MENU.MAIN;
		menu_index = 0;
		interact_target = noone;
		image_speed = 0;
		image_index = 0;
	}
}
else {
	switch (menu_state) {
		case MENU.MAIN:
		var _count = array_length(menu_items);
		if (keyboard_check_pressed(vk_up)) menu_index = (menu_index - 1 + _count) mod _count;
		if (keyboard_check_pressed(vk_down)) menu_index = (menu_index + 1) mod _count;
		if (keyboard_check_pressed(ord("X")) || keyboard_check_pressed(vk_enter)) menu_state = MENU.CLOSED;
		
		if (keyboard_check_pressed(ord("Z"))) {
			switch (menu_items[menu_index]) {
				case "Patron VIP": menu_state = MENU.CARD; break;
				case "Save":
					save_exists = file_exists(global.save_file);
					save_choice = 0;
					menu_state = MENU.SAVE_ASK;
					break;
				case "Title Screen":
					menu_state = MENU.CLOSED;
					room_goto(rm_title_screen);
					break;
				case "Close": menu_state = MENU.CLOSED; break;
			}
		}
		break;
		
		case MENU.CARD:
			if (keyboard_check_pressed(ord("X")) || keyboard_check_pressed(ord("Z"))) menu_state = MENU.MAIN;
		break;
		
		case MENU.SAVE_ASK:
			if (keyboard_check_pressed(vk_up)) save_choice = 0;
			if (keyboard_check_pressed(vk_down)) save_choice = 1;
			if (keyboard_check_pressed(ord("X"))) menu_state = MENU.MAIN;
			
			if (keyboard_check_pressed(ord("Z"))) {
				if (save_choice == 0) {
					save_game_data();
					save_done_timer = 15;
					menu_state = MENU.SAVE_DONE;
				}
				else menu_state = MENU.MAIN;
			}
		break;
		
		case MENU.SAVE_DONE:
		if (save_done_timer > 0) save_done_timer--;
		else if (keyboard_check_pressed(ord("Z")) || keyboard_check_pressed(ord("X"))) menu_state = MENU.CLOSED;
			menu_state = MENU.CLOSED;
	}
	exit;
}

// Tile Collision
if (currently_talking == noone) {
	var _h_input = keyboard_check(vk_right) - keyboard_check(vk_left);
	var _v_input = keyboard_check(vk_down) - keyboard_check(vk_up);
	var _spd = move_speed;

	if (_h_input != 0 || _v_input != 0) {
		if (_h_input > 0)      { facing = 0; }
		else if (_h_input < 0) { facing = 2; }
		else if (_v_input > 0) { facing = 1; }
		else                   { facing = 3; }
		sprite_index = walk_sprites[facing];
		image_speed = 1;
	}
	else {
		image_index = 0;
		image_speed = 0;
	}

	var _tilemap = layer_tilemap_get_id("Collisions");
	var _half = 4;

	if (_tilemap == -1) {
		show_debug_message("Collisions layer not found!");
	}
	else {
		if (_h_input != 0) {
			var _new_x = x + (_h_input * _spd);
			var _edge_x = _new_x + (_h_input * _half);
			if (tilemap_get_at_pixel(_tilemap, _edge_x, y - _half) == 0 &&
			    tilemap_get_at_pixel(_tilemap, _edge_x, y + _half) == 0 &&
				!place_meeting(_new_x, y, obj_solid_parent)) {
				x = _new_x;
			}
		}

		if (_v_input != 0) {
			var _new_y = y + (_v_input * _spd);
			var _edge_y = _new_y + (_v_input * _half);
			if (tilemap_get_at_pixel(_tilemap, x - _half, _edge_y) == 0 &&
			    tilemap_get_at_pixel(_tilemap, x + _half, _edge_y) == 0 &&
				!place_meeting(x, _new_y, obj_solid_parent)) {
				y = _new_y;
			}
		}
	}
}

if (currently_talking != noone && !choosing && current_text_line_number == choice_line && current_text_index >= string_length(current_text)) {
	choosing = true;
	choice_index = 0;
}

// NPC Interaction
if (choosing) {
	if (keyboard_check_pressed(vk_left) || keyboard_check_pressed(vk_right) ||  keyboard_check_pressed(vk_up) ||  keyboard_check_pressed(vk_down)) {
		choice_index = 1 - choice_index;
	}
	
	if (keyboard_check_pressed(ord("Z"))) {
		var _npc = currently_talking;
		choosing = false;
		choice_line = -1;
		
		if (choice_index == 0) {
			dialogue = _npc.yes_text;
			if (variable_instance_exists(_npc, "on_yes") && is_callable(_npc.on_yes)) {
				_npc.on_yes();
			}
			start_battle = variable_instance_exists(_npc, "battle_on_yes") ? _npc.battle_on_yes : false;
		} else {
			dialogue = _npc.no_text;
			start_battle = false;
		}
		
		current_text_line_number = 0;
		current_text = dialogue[0];
		current_text_index = 0;
	}
}
else if (keyboard_check_pressed(ord("Z"))) {
	if (currently_talking == noone) {
		var _angles = [0, 270, 180, 90];
		var _check_distance = 16;
		var _check_x = x + lengthdir_x(_check_distance, _angles[facing]);
		var _check_y = y + lengthdir_y(_check_distance, _angles[facing]);

		var _npc = instance_place(_check_x, _check_y, obj_interactable_parent);

		if (_npc != noone) {
			currently_talking = _npc;
			dialogue = _npc.text;
			choice_line = _npc.choice_line;
			current_text_line_number = 0;
			current_text_index = 0;
			current_text = dialogue[0];

			with (_npc) {
				if (turns_to_face) {
				var _dir = point_direction(x, y, other.x, other.y);
				var _frames = [3, 0, 1, 2];

				if (_dir >= 45 && _dir < 135)       { facing = 3; } 
				else if (_dir >= 135 && _dir < 225) { facing = 2; } 
				else if (_dir >= 225 && _dir < 315) { facing = 1; }
				else                                { facing = 0; }
				
				image_speed = 0;
				image_index = _frames[facing];
			}
		}
	}
}
	else {
		if (current_text_index < string_length(current_text)) {
			current_text_index = string_length(current_text);
		}
		else if (current_text_line_number < array_length(dialogue) - 1) {
			current_text_line_number++;
			current_text = dialogue[current_text_line_number];
			current_text_index = 0;
		}
		else {
			currently_talking = noone;
			current_text = "";
			current_text_index = 0;
			
			if (start_battle) {
				start_battle = false;
				global.battle_bg = spr_bg_battle_tutorial;
				room_goto(rm_card_battle);
			}
		}
	}
}

if (currently_talking != noone) {
	if (current_text_index < string_length(current_text)) {
		current_text_index += 0.5;
	}
}