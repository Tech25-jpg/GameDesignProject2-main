state = 0;
body = "Dear Esteemed Guest,\n\nCongratulations! You have been selected for a complimentary Royal Time Casino VIP membership.\n\nTo activate your membership card, please complete the short survey that follows.\n\nBest of luck,\n-RTM";
body_index = 0;
gender_choice = 0;
confirm_choice = 0;
name_max = 10;
input_delay = 10;
done_timer = 0;
keyboard_string = "";

audio_stop_all();
var _snd = audio_play_sound(snd_sky_full_of_stars28, 1, true);
audio_sound_gain(_snd, 0, 0);
audio_sound_gain(_snd, 1, 800);