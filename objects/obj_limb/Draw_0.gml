// Draw the rectangle rotated to match the Box2D body
var _hw = width / 2;
var _hh = height / 2;
var _cos = dcos(phy_rotation);
var _sin = dsin(phy_rotation);

var _x1 = phy_position_x + (-_hw * _cos - -_hh * _sin);
var _y1 = phy_position_y + (-_hw * _sin + -_hh * _cos);

var _x2 = phy_position_x + (_hw * _cos - -_hh * _sin);
var _y2 = phy_position_y + (_hw * _sin + -_hh * _cos);

var _x3 = phy_position_x + (_hw * _cos - _hh * _sin);
var _y3 = phy_position_y + (_hw * _sin + _hh * _cos);

var _x4 = phy_position_x + (-_hw * _cos - _hh * _sin);
var _y4 = phy_position_y + (-_hw * _sin + _hh * _cos);

draw_set_color(color);
draw_primitive_begin(pr_trianglefan);
draw_vertex(_x1, _y1);
draw_vertex(_x2, _y2);
draw_vertex(_x3, _y3);
draw_vertex(_x4, _y4);
draw_primitive_end();
draw_set_color(c_white);