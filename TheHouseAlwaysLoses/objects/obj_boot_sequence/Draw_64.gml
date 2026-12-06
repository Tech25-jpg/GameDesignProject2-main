// @desc Title Screen Boot-up.
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

if (state == 0) {
	
	draw_set_color(c_black);
	draw_rectangle(0, 0, _gw, _gh, false);
	
	draw_set_alpha(fade);
	draw_set_color(c_silver)
	draw_text_transformed(_gw / 2, _gh / 2, "TEAM TASK PRESENTS", 2, 2, 0);
	draw_set_alpha(1);
}
else {
	draw_sprite_tiled_ext(spr_titlecard_bg, 0, bg_x, bg_y, 4, 4, c_white, 1);
	
	if (state != 3) {
		draw_sprite_ext(spr_official_titlecard, 0, _gw / 2, title_y, 0.5, 0.5, 0, c_white, 1);
	}
	
if (state == 2 && (current_time div 500) mod 2 == 0) {
	var _px = _gw / 2;
	var _py = _gh * 0.78;
	var _ps = 2; 

	draw_set_color(make_color_rgb(40, 10, 20));
	for (var _ox = -2; _ox <= 2; _ox += 2) {
		for (var _oy = -2; _oy <= 2; _oy += 2) {
			if (_ox != 0 || _oy != 0) draw_text_transformed(_px + _ox, _py + _oy, "Press Enter", _ps, _ps, 0);
		}
	}

	draw_set_color(make_color_rgb(255, 215, 80));
	draw_text_transformed(_px, _py, "Press Enter", _ps, _ps, 0);
}
	
	if (state == 3) {
		draw_set_color(c_black);
		draw_set_alpha(0.6);
		draw_rectangle(0, 0, _gw, _gh, false);
		draw_set_alpha(1);
		
		for (var c = 0; c < array_length(credits); c++) {
			var _y = credits_y + c * credit_line_h;
			if (_y > -credit_line_h && _y < _gh + credit_line_h) {
				var _is_head = (c == 0) || (credits[c - 1] == "");
				draw_set_color(_is_head ? c_yellow : c_white);
				draw_text(_gw / 2, _y, credits[c]);
			}
		}
	}
}

if (flash > 0) {
	draw_set_alpha(flash);
	draw_set_color(c_white);
	draw_rectangle(0, 0, _gw, _gh, false);
	draw_set_alpha(1);
}

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

if (leave_fade > 0) {
	draw_set_alpha(leave_fade);
	draw_set_color(c_black);
	draw_rectangle(0, 0, _gw, _gh, false);
	draw_set_alpha(1);
}