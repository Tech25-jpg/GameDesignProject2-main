draw_sprite_stretched(spr_bg_battle_tutorial, 0, 0, 0, display_get_gui_width(), display_get_gui_height());
// EXP & HP
var _hp_scale = 5;
var _exp_scale = 2.5;
var _bx0 = 60;
var _by0 = 230;

draw_set_font(fnt_dialogue);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_text(_bx0, _by0 - 34, "PLACEHOLDER MONSTER " + string(player_level));

var _hpf = hp_shown / obj_player.max_hp;
var _hpc = (_hpf > 0.5) ? make_color_rgb(60, 200, 90) : ((_hpf > 0.2) ? c_yellow : c_red);
draw_bar(spr_hp_bar, _bx0, _by0, _hp_scale, 14, 15, 43, 2, _hpf, _hpc);
var _hp_bottom = _by0 + sprite_get_height(spr_hp_bar) * _hp_scale;

// EXP bar directly underneath HP bar
var _ey = _hp_bottom + 4;
draw_bar(spr_exp_bar, _bx0, _ey, _exp_scale, 2, 2, 48, 8, xp_shown / xp_max, make_color_rgb(70, 130, 255));

var _exp_bottom = _ey + sprite_get_height(spr_exp_bar) * _exp_scale;
draw_text(_bx0, _exp_bottom + 4, string(max(0, ceil(hp_shown))) + " / " + string(obj_player.max_hp));
// ENEMY
var _bob = sin(current_time / 400) * 4;
draw_sprite_ext(spr_monster_starter1, 0, 1040, 220 + _bob, 6, 6, 0, c_white, 1);

// @desc - textbox - Claude's assistance with this one.
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

var _ts = 3;
var _box_x = (_gw - sprite_get_width(spr_thal_textbox) * _ts) / 2;
var _box_y = 16;
draw_sprite_ext(spr_thal_textbox, 0, _box_x, _box_y, _ts, _ts, 0, c_white, 1);

draw_set_font(fnt_dialogue);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_text_ext(_box_x + 16 * _ts, _box_y + 10 * _ts, current_battle_message, -1, (sprite_get_width(spr_thal_textbox) - 20) * _ts);

// four command blocks
if (state == states.playerchoose || state == states.runask) {
	var _icons = [spr_fight_btn, spr_deck_btn, spr_bag_btn, spr_run_btn];
	
	for (var i = 0; i < 4; i++) {
		
		var _frame = (btn_anim[i] div btn_speed) mod sprite_get_number(_icons[i]);
		
		draw_sprite_ext(_icons[i], _frame, btn_x + (i mod 2) * btn_w, btn_y + (i div 2) * btn_h, btn_scale, btn_scale, 0, c_white, 1);
	}
}

// Enemy HP

// Enemy HP
var _ebx = 1000;
var _eby = 60;
var _ebs = 4;

draw_set_font(fnt_dialogue);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_text(_ebx, _eby - 34, "DROPLOCK");

var _ef = enemy_hp_shown / enemy_max;
var _ec = (_ef > 0.5) ? make_color_rgb(60, 200, 90) : ((_ef > 0.2) ? c_yellow : c_red);

var _bar_x_off = 8;
var _bar_y_off = 14;
var _bar_w     = 36;
var _bar_h     = 3;

draw_bar(spr_enemy_hp, _ebx, _eby, _ebs, _bar_x_off, _bar_y_off, _bar_w, _bar_h, _ef, _ec);

var _enemy_hp_bottom = _eby + sprite_get_height(spr_enemy_hp) * _ebs;
draw_text(_ebx, _enemy_hp_bottom + 4, string(ceil(enemy_hp_shown)) + " / " + string(enemy_max));