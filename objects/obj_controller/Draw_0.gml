var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

// 1/8th of the screen width on the right side
var _x1 = _gui_w * (7 / 8); // Use 0 for the left side
var _y1 = 0;
var _x2 = _gui_w;           // Use _gui_w / 8 for the left side
var _y2 = _gui_h;

draw_set_alpha(0.3); // 30% opacity so you can see objects behind it
draw_set_color(c_lime);
draw_rectangle(_x1, _y1, _x2, _y2, false);

// Always reset alpha and color so other draws aren't affected
draw_set_alpha(1.0);
draw_set_color(c_white);