bg_x = (bg_x + 0.5) mod 1280;
bg_y = (bg_y + 0.28) mod 720;

flash = max(0, flash - 0.04);
timer++;

var _start = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(ord("Z")) || keyboard_check_pressed(vk_space);

switch (state) {
	case 0:
	if (timer < 60)			fade = timer / 60;
	else if (timer < 150)	fade = 1;
	else					fade = 1 - (timer - 150) / 60;
	
	if (timer >= 210 || _start) {
		state = 1;
		timer = 0;
		fade = 0;
		title_y = -200;
		title_vy = 0;
		audio_play_sound(snd_intro, 1, true);	
	}
break;

	case 1:
		title_vy += 0.7;
		title_y += title_vy;
		
		if (title_y >= title_rest_y) {
			title_y = title_rest_y;
			if (title_vy > 8) flash = 1;
			title_vy = -title_vy * 0.45;
			
			if (abs(title_vy) < 1.5) {
				title_vy = 0;
				state = 2;
				timer = 0;
			}
		}
	break;
	case 2:
		
		if (_start) {
			global.save_data = game_data_new();
			leave_fade = 0;
			state = 4;
			room_goto(rm_intro);
		}
		else if (keyboard_check_pressed(ord("C"))) {
			state = 3;
			credits_y = display_get_gui_height();
		}
	break;
	
	case 3:
		credits_y -= 0.8;
		var _end = credits_y + array_length(credits) * credit_line_h;
		
		if (_end < 0 || _start) {
			state = 2;
		}
	break;
	

	case 4:
		leave_fade = min(1, leave_fade + 0.02);
		audio_sound_gain(snd_intro, 1 - leave_fade, 0);
		
		if (leave_fade >= 1) {
			audio_stop_all();
			audio_sound_gain(snd_sky_full_of_stars28, 1, 0);
			room_goto(rm_intro);
		}
	break;
}