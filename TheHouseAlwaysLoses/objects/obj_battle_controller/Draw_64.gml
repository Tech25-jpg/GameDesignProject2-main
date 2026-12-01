draw_sprite_stretched(spr_bg_battle_tutorial, 0, 0, 0, display_get_gui_width(), display_get_gui_height());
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