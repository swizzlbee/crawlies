width = 10;
height = 10;
color = c_white;

// Helper function to bind a box fixture of any size
init_box = function(_w, _h, _density = 1.0, _col = c_white) {
    width = _w;
    height = _h;
    color = _col;

    var _fix = physics_fixture_create();
    physics_fixture_set_box_shape(_fix, width / 2, height / 2);
    physics_fixture_set_density(_fix, _density);
    physics_fixture_set_friction(_fix, 0.8);
    physics_fixture_set_restitution(_fix, 0.1);
    physics_fixture_set_collision_group(_fix,-1)
    
    physics_fixture_bind(_fix, id);
    physics_fixture_delete(_fix);
};
/// @desc Attaches an additional circle fixture at a local offset (x_off, y_off)
add_circle_fixture = function(_radius, _x_off, _y_off, _density = 1.0, _friction = 0.8) {
    var _fix = physics_fixture_create();
    physics_fixture_set_circle_shape(_fix, _radius);
    physics_fixture_set_density(_fix, _density);
    physics_fixture_set_friction(_fix, _friction); // High friction helps feet grip ground
    physics_fixture_set_restitution(_fix, 0.05);
    physics_fixture_set_collision_group(_fix, -1); // Match your limb collision group
    
    // Bind with local offset so the circle sits at the bottom tip of the shin
    physics_fixture_bind_ext(_fix, id, _x_off, _y_off);
    physics_fixture_delete(_fix);
    
    // Store for drawing the round foot in obj_limb's Draw event
    foot_radius = _radius;
    foot_offset_y = _y_off;
};