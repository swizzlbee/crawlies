env = new Environment(8)
stepcount = 0
volatility = 6
damping = 0.7
max_slope = 20
env.create_ground(volatility, damping, max_slope)
crawly = noone
seed_net = noone
if (file_exists("saved_network_1.json")) {
    var _buffer = buffer_load("saved_network_1.json");
    var _json = buffer_read(_buffer, buffer_string);
    buffer_delete(_buffer);
    
    seed_net = new NeuralNetwork([1, 1]);
    seed_net.import_json(_json);

seed_crawly = new Crawly(100, 300, "Instances",seed_net);
crawlies = array_create_ext(25, function() {
    var m_seed = seed_net.mutate(0.25, 0.35)
    return new Crawly(100, 300, "Instances",m_seed);
});
array_push(crawlies,seed_crawly)
}else{
   crawlies = array_create_ext(25, function() {
    return new Crawly(100, 300, "Instances");
}); 
}
gen = 0
crawly_n = 0
last_x = array_create(array_length(crawlies),0)
timeout = array_create(array_length(crawlies),0)
used_crawlies = []
for(var c=0;c<array_length(crawlies);c++){
    crawlies[c].init()
}
kill_all = false