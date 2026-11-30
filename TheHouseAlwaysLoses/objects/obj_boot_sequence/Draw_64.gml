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