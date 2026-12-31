function act_tanh(_x) {
    // Clamping prevents overflow errors in exp()
    _x = clamp(_x, -20, 20);
    var _e2 = exp(2 * _x);
    return (_e2 - 1) / (_e2 + 1);
}

function act_sigmoid(_x) {
    _x = clamp(_x, -20, 20);
    return 1 / (1 + exp(-_x));
}

// _y is already act_tanh(_x)
function act_tanh_deriv(_y) {
    return 1 - (_y * _y);
}

// _y is already act_sigmoid(_x)
function act_sigmoid_deriv(_y) {
    return _y * (1 - _y);
}

function NeuralNetwork(_layer_sizes) constructor {
    layers = _layer_sizes;
    weights = [];
    biases = [];
    random_set_seed(current_time)

    // Initialize weights and biases for each layer transition
    for (var i = 0; i < array_length(layers) - 1; i++) {
        var _in_count = layers[i];
        var _out_count = layers[i + 1];
        
        var _layer_weights = array_create(_out_count);
        var _layer_biases = array_create(_out_count);
        
        for (var j = 0; j < _out_count; j++) {
            _layer_biases[j] = random_range(-1, 1);
            
            var _neuron_weights = array_create(_in_count);
            for (var k = 0; k < _in_count; k++) {
                _neuron_weights[k] = random_range(-1, 1);
            }
            _layer_weights[j] = _neuron_weights;
        }
        
        weights[i] = _layer_weights;
        biases[i] = _layer_biases;
    }

    // Forward pass: feeds inputs through hidden layers (tanh) and output layer (sigmoid)
    static forward = function(_inputs) {
        var _current = _inputs;
        var _num_transitions = array_length(weights);
        
        for (var i = 0; i < _num_transitions; i++) {
            var _w_matrix = weights[i];
            var _b_array = biases[i];
            var _out_count = array_length(_b_array);
            var _next = array_create(_out_count);
            var _is_output = (i == _num_transitions - 1);
            
            for (var j = 0; j < _out_count; j++) {
                var _sum = _b_array[j];
                var _neuron_w = _w_matrix[j];
                
                for (var k = 0; k < array_length(_current); k++) {
                    _sum += _current[k] * _neuron_w[k];
                }
                
                _next[j] = _is_output ? act_sigmoid(_sum) : act_tanh(_sum);
            }
            
            _current = _next;
        }
        
        return _current;
    };

    // Creates a deep copy of the network for breeding/cloning
    static clone = function() {
        var _copy = new NeuralNetwork(layers);
        for (var i = 0; i < array_length(weights); i++) {
            array_copy(_copy.biases[i], 0, biases[i], 0, array_length(biases[i]));
            for (var j = 0; j < array_length(weights[i]); j++) {
                array_copy(_copy.weights[i][j], 0, weights[i][j], 0, array_length(weights[i][j]));
            }
        }
        return _copy;
    };

    // Slightly adjusts weights and biases based on mutation rate and strength
    static mutate = function(_rate, _strength) {
        for (var i = 0; i < array_length(weights); i++) {
            for (var j = 0; j < array_length(biases[i]); j++) {
                if (random(1) < _rate) {
                    biases[i][j] += random_range(-_strength, _strength);
                }
                for (var k = 0; k < array_length(weights[i][j]); k++) {
                    if (random(1) < _rate) {
                        weights[i][j][k] += random_range(-_strength, _strength);
                    }
                }
            }
        }
    };
    static breed = function(_partner) {
        var _child = new NeuralNetwork(layers);
        
        for (var i = 0; i < array_length(weights); i++) {
            for (var j = 0; j < array_length(biases[i]); j++) {
                // Pick the entire neuron (bias + all incoming weights) from one parent
                var _source = (random(1) < 0.5) ? self : _partner;
                
                _child.biases[i][j] = _source.biases[i][j];
                array_copy(_child.weights[i][j], 0, _source.weights[i][j], 0, array_length(weights[i][j]));
            }
        }
        
        return _child;
    };
     // Supervised training step using gradient descent
    static train = function(_inputs, _targets, _learning_rate) {
        var _outputs = forward(_inputs);
        var _num_transitions = array_length(weights);
        
        // 1. Calculate output layer deltas: (target - output) * sigmoid'(output)
        var _deltas = array_create(array_length(_outputs));
        for (var j = 0; j < array_length(_outputs); j++) {
            var _error = _targets[j] - _outputs[j];
            _deltas[j] = _error * act_sigmoid_deriv(_outputs[j]);
        }

        // 2. Step backward through each layer transition
        for (var i = _num_transitions - 1; i >= 0; i--) {
            var _prev_activations = layer_outputs[i];
            var _w_matrix = weights[i];
            var _b_array = biases[i];
            var _in_count = array_length(_prev_activations);
            var _out_count = array_length(_deltas);
            
            // Pre-compute deltas for the previous hidden layer before updating weights
            var _prev_deltas = undefined;
            if (i > 0) {
                _prev_deltas = array_create(_in_count, 0);
                for (var k = 0; k < _in_count; k++) {
                    var _err_sum = 0;
                    for (var j = 0; j < _out_count; j++) {
                        _err_sum += _deltas[j] * _w_matrix[j][k];
                    }
                    _prev_deltas[k] = _err_sum * act_tanh_deriv(_prev_activations[k]);
                }
            }

            // 3. Update weights and biases for layer transition i
            for (var j = 0; j < _out_count; j++) {
                var _grad = _deltas[j] * _learning_rate;
                _b_array[j] += _grad;
                
                var _neuron_w = _w_matrix[j];
                for (var k = 0; k < _in_count; k++) {
                    _neuron_w[k] += _grad * _prev_activations[k];
                }
            }

            _deltas = _prev_deltas;
        }
    };
     static export_json = function(_prettify = false) {
        var _data = {
            layers : layers,
            weights : weights,
            biases : biases
        };
        return json_stringify(_data, _prettify);
    };

    // Overwrites this network's architecture, weights, and biases from a JSON string
    static import_json = function(_json_string) {
        var _data = json_parse(_json_string);
        
        layers = _data.layers;
        weights = _data.weights;
        biases = _data.biases;
    };
}