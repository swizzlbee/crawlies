function Crawly(_x, _y, _layer,_net = noone, _top_w = 120, _top_h = 20, _leg_w = 16, _upper_h = 45, _lower_h = 45) constructor {
    alive = false;
    top = noone;
    thigh_left = noone;
    thigh_right = noone;
    shin_left = noone;
    shin_right = noone;
    destroyed = false
    net = _net
    layer = _layer
    top_w = _top_w
    top_h = _top_h
    lower_h = _lower_h
    upper_h = _upper_h
    leg_w = _leg_w
    pos_x = _x
    pos_y = _y
    goal_met = false
    start_time = current_time 
    function init(){
    start_time = current_time    
    // 1. Create the flat top piece
    top = instance_create_layer(pos_x, pos_y, layer, obj_limb);
    top.init_box(top_w, top_h, 1.0, c_ltgray);

    // Hip anchor positions
    var _inset = leg_w / 2;
    var _left_hip_x  = pos_x - (top_w / 2) + _inset;
    var _right_hip_x = pos_x + (top_w / 2) - _inset;
    var _hip_y       = pos_y + (top_h / 2);

    // 2. Create upper legs (thighs)
    thigh_left = instance_create_layer(_left_hip_x, _hip_y + (upper_h / 2), layer, obj_limb);
    thigh_left.init_box(leg_w, upper_h, 1.0, c_aqua);

    thigh_right = instance_create_layer(_right_hip_x, _hip_y + (upper_h / 2), layer, obj_limb);
    thigh_right.init_box(leg_w, upper_h, 1.0, c_aqua);

    // Knee anchor positions
    var _knee_y = _hip_y + upper_h;

    // 3. Create lower legs (shins) with round feet attached at the bottom
    var _shin_w = leg_w * 0.85;
    var _foot_radius = _shin_w * 0.65;

    shin_left = instance_create_layer(_left_hip_x, _knee_y + (lower_h / 2), layer, obj_limb);
    shin_left.init_box(_shin_w, lower_h, 1.0, c_teal);
    shin_left.add_circle_fixture(_foot_radius, 0, lower_h / 2, 1.0, 0.9);

    shin_right = instance_create_layer(_right_hip_x, _knee_y + (lower_h / 2), layer, obj_limb);
    shin_right.init_box(_shin_w, lower_h, 1.0, c_teal);
    shin_right.add_circle_fixture(_foot_radius, 0, lower_h / 2, 1.0, 0.9)

    // 4. Attach Hip Joints
    var _max_torque = 10000;
    hip_left = physics_joint_revolute_create(
        top, thigh_left,
        _left_hip_x, _hip_y,
        -45, 45, true,
        _max_torque, 0, true,
        false
    );

    hip_right = physics_joint_revolute_create(
        top, thigh_right,
        _right_hip_x, _hip_y,
        -45, 45, true,
        _max_torque, 0, true,
        false
    );

    // 5. Attach Knee Joints
    knee_left = physics_joint_revolute_create(
        thigh_left, shin_left,
        _left_hip_x, _knee_y,
        -90, 10, true,
        _max_torque * 0.8, 0, true,
        false
    );

    knee_right = physics_joint_revolute_create(
        thigh_right, shin_right,
        _right_hip_x, _knee_y,
        -90, 10, true,
        _max_torque * 0.8, 0, true,
        false
    );

    // 6. Sensors, Neural Network, and Fitness State
    ray_max_dist = 250;
    ray_angles = [-110, -90, -65, -35, -10];
    max_motor_speed = 360;

    // 13 inputs (5 rays + 4 body physics + 4 joint angles) -> 16 hidden -> 4 motor outputs
    net = net==noone? new NeuralNetwork([13, 16, 8, 4]):net;

    start_x = pos_x;
    max_x = start_x;
    fitness = 0;
    alive = true;
    }
    /// @function cast_physics_ray(_x, _y, _angle, _max_dist, _target_obj)
    function cast_physics_ray(_x, _y, _angle, _max_dist, _target_obj) {
        var _end_x = _x + lengthdir_x(_max_dist, _angle);
        var _end_y = _y + lengthdir_y(_max_dist, _angle);
        
        var _hits = physics_raycast(_x, _y, _end_x, _end_y, _target_obj, false);
        
        if (array_length(_hits) > 0) {
            return _hits[0].fraction;
        }
        
        return 1.0;
    }
    // 7. Step Method
    static step = function() {
        if (!alive) return;

        var _inputs = [];

        // A. External "Eyes": 5 Raycasts from the top body [0..1]
        for (var i = 0; i < array_length(ray_angles); i++) {
            var _world_angle = ray_angles[i] - top.phy_rotation;
            var _dist = cast_physics_ray(top.phy_position_x, top.phy_position_y, _world_angle, ray_max_dist, ground);
            array_push(_inputs, _dist);
        }

        // B. Internal "Inner Ear": Body tilt, spin, and velocity [-1..1]
        array_push(_inputs, clamp(angle_difference(0, top.phy_rotation) / 90, -1, 1));
        array_push(_inputs, clamp(top.phy_angular_velocity / 180, -1, 1));
        array_push(_inputs, clamp(top.phy_speed_x / 10, -1, 1));
        array_push(_inputs, clamp(top.phy_speed_y / 10, -1, 1));

        // C. Proprioception: 4 Joint angles [-1..1]
        array_push(_inputs, clamp(physics_joint_get_value(hip_left, phy_joint_angle) / 45, -1, 1));
        array_push(_inputs, clamp(physics_joint_get_value(hip_right, phy_joint_angle) / 45, -1, 1));
        array_push(_inputs, clamp(physics_joint_get_value(knee_left, phy_joint_angle) / 90, -1, 1));
        array_push(_inputs, clamp(physics_joint_get_value(knee_right, phy_joint_angle) / 90, -1, 1));

        // D. Forward pass & drive all 4 motors
        var _out = net.forward(_inputs);

        physics_joint_set_value(hip_left,   phy_joint_motor_speed, ((_out[0] * 2) - 1) * max_motor_speed);
        physics_joint_set_value(hip_right,  phy_joint_motor_speed, ((_out[1] * 2) - 1) * max_motor_speed);
        physics_joint_set_value(knee_left,  phy_joint_motor_speed, ((_out[2] * 2) - 1) * max_motor_speed);
        physics_joint_set_value(knee_right, phy_joint_motor_speed, ((_out[3] * 2) - 1) * max_motor_speed);

        // E. Track furthest progress & check fail conditions
        if (top.phy_position_x > max_x) {
            max_x = top.phy_position_x;
            if(abs(top.phy_rotation)<90){
                fitness = (max_x - start_x);
            }
            if(!goal_met && max_x>(room_width*(7/8))){
                var time_to_complete = (start_time/1000)
                var goal_met_reward = 5000/time_to_complete
                fitness += goal_met_reward
                goal_met = true
            }
        }
        

        
        
        
    };
    function destroy(){
            instance_destroy(top)
            instance_destroy(thigh_left)
            instance_destroy(thigh_right)
            instance_destroy(shin_left)
            instance_destroy(shin_right)
            destroyed = true
        }
}