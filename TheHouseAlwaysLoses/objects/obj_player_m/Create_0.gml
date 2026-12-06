// All Code in relation to Player //
move_speed = 1;
can_move = true;
facing = 3;
warp_cooldown = 0;

if (global.save_data.gender == 0) {
	walk_sprites = [spr_male_player_right, spr_male_player_down, spr_male_player_left, spr_male_player_up];
}
else {
	walk_sprites = [spr_female_player_walk_right, spr_female_player_walk_down, spr_female_player_walk_left, spr_female_player_walk_up];
}
sprite_index = walk_sprites[facing];

currently_talking = noone;
current_text = "";
current_text_line_number = 0;
current_text_index = 0;

dialogue = [];
choice_line = -1;
choosing = false;
choice_index = 0;
start_battle = false;

interact_target = noone;

menu_state = MENU.CLOSED;
menu_index = 0;
menu_items = ["Patron VIP", "Save", "Title Screen", "Close"];
save_choice = 0;
save_exists = false;

card_anim = 0;
save_done_timer = 0;

if (global.load_pending) {
	x = global.save_data.px
	y = global.save_data.py
	facing = global.save_data.facing;
	global.load_pending = false;
}

warp_cooldown = 0;
pending_warp_room = noone;
pending_warp_x = 0;
pending_warp_y = 0;
pending_warp_facing = 3

intro_pending = !variable_struct_exists(global.save_data.flags, "arrived");
intro_delay = 45;  