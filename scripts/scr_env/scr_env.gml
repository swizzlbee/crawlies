function Environment(_block_size) constructor {
    block_size = _block_size;
    blocks_x = ceil(room_width / block_size);
    current_height = room_height * (2 / 3);
    momentum = 0;

       static create_ground = function(_volatility, _damping = 0.75, _max_slope = 16, _has_gaps = false) {
        random_set_seed(current_time);
        var _base_height = room_height * (2 / 3);
        var _min_height = room_height * 0.25;
        var _max_height = room_height * 0.90;
        blocks = [];

        current_height = _base_height;
        momentum = 0;

        var _gap_remaining = 0;
        var _safe_blocks = 8; // Keeps the starting area solid so Crawly doesn't spawn over a pit

        for (var g = 0; g < blocks_x; g++) {
            // 1. Add random noise + damped momentum + gentle gravity pull toward _base_height
            var _noise = random_range(-_volatility * 0.5, _volatility * 0.5);
            var _spring = (_base_height - current_height) * 0.02;
            
            momentum = clamp((momentum * _damping) + _noise + _spring, -_max_slope, _max_slope);
            current_height = clamp(current_height + momentum, _min_height, _max_height);

            // 2. Handle gap generation when enabled
            if (_has_gaps) {
                if (_gap_remaining > 0) {
                    _gap_remaining--;
                    continue; // Skip creating a block to leave a gap
                }
                
                if (_safe_blocks > 0) {
                    _safe_blocks--;
                } else if (random(1) < 0.01) { // 5% chance to start a gap
                    _gap_remaining = irandom_range(7, 10); // Gap width in blocks
                    _safe_blocks = 6; // Minimum solid ground before the next gap
                    continue;
                }
            }

            // 3. Create ground block
            array_push(blocks, instance_create_layer(g * block_size, current_height, "Instances", ground));
        }
    };
    static reset = function(_volatility, _damping = 0.75, _max_slope = 16) {
        current_height = room_height * (2 / 3);
        momentum = 0;
        
        var _count = array_length(blocks);
        for (var i = 0; i < _count; i++) {
            if (instance_exists(blocks[i])) {
                instance_destroy(blocks[i]); // Or blocks[i].destroy() if using a custom method
            }
        }
        
        blocks = [];
        create_ground(_volatility, _damping, _max_slope, true);
    };
}