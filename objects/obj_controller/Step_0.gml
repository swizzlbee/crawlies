var no_crawlies_living = true
var winners = 0
for(var c = 0; c< array_length(crawlies); c++){
    crawly = crawlies[c]
    if(kill_all){
        crawly.alive = false
        if(c==array_length(crawlies)-1){
            kill_all = false
        }
    }else{
       if(!crawly.destroyed){
           no_crawlies_living = false
       }
       if(crawly.alive){
           show_debug_message({crawly : c, alive: crawly.alive})
           crawly.step()
           var _cur_x = crawly.top.phy_position_x;
       
           // Did the creature make meaningful progress from its last checkpoint?
           if (abs(_cur_x - last_x[c]) >= 10.0) {
               last_x[c] = _cur_x;
               timeout[c] = 0; // Reset timer because it's actively moving
           } else if (timeout[c] == 0) {
               timeout[c] = stepcount + 100; // Start 5-second countdown from this checkpoint
           }
           
           // Kill if it hasn't moved 10 pixels before the timer expires
           if (timeout[c] != 0 && stepcount > timeout[c]) {
               crawly.alive = false;
               //crawly.destroy()
               timeout[c] = 0;
           }
           if (crawly.top.phy_position_y > room_height) {
               crawly.alive = false;
               //crawly.destroy()
           }
           if (crawly.goal_met){
               crawly.alive = false
               winners++
               if(winners==2){
                   kill_all = true
                   break;
               }
           }
        }  
    
    } if(!crawly.alive){{
        if (!crawly.destroyed) {
        	crawly.destroy()
        }
            
            var _entry = { fitness: crawly.fitness, crawly: crawly}; 
            var _inserted = false; 
            var _len = array_length(used_crawlies);
         
            for (var i = 0; i < _len; i++) {
            if (_entry.fitness > used_crawlies[i].fitness) {
                 array_insert(used_crawlies, i, _entry);
                 _inserted = true;
                 break;
             }
         }
        show_debug_message(used_crawlies)
         if (!_inserted) {
             array_push(used_crawlies, _entry);
         }
        
            array_delete(crawlies,c,1)
        }
}
}
if(array_length(crawlies)==0){
    for(var i=0;i<array_length(timeout);i++){
        timeout[i] = 0
        last_x[i] = 0
    }
    env.reset(volatility,damping,max_slope)
    var _best_nets = [used_crawlies[0].crawly.net,used_crawlies[1].crawly.net];
    var _json = _best_nets[0].export_json(true);
    var _file = file_text_open_write("saved_network_1.json");
    file_text_write_string(_file, _json);
    file_text_close(_file);
        for (var i = 0; i < array_length(used_crawlies); i++) {
               var _parent_net1 = _best_nets[0].clone();
               var _parent_net2 = _best_nets[1].clone();
                var _child_net = noone // Always clone first so _best_net stays intact!
               if (i >= 2) {
                   _child_net = _parent_net1.breed(_parent_net2)// Keep index 0 as an exact copy of the champion; mutate the other 9
                   _child_net.mutate(0.25, 0.35);
               }else{
                _child_net = _best_nets[i].clone();
                }
               array_push(crawlies, new Crawly(100, 300, "Instances", _child_net)); 
            
        }
        
        // Clear used_crawlies for the new generation
        used_crawlies = [];
        for(var c = 0; c< array_length(crawlies); c++){
            crawlies[c].init()
        }
}

//show_debug_message({crawly_n: crawly_n, generation: gen})
//if(!crawly.alive){
    //crawly_n++
    //crawly.destroy()
    //var _entry = { fitness: crawly.fitness, crawly: crawly};
    //var _inserted = false;
    //var _len = array_length(used_crawlies);
    //
    //for (var i = 0; i < _len; i++) {
        //if (_entry.fitness > used_crawlies[i].fitness) {
            //array_insert(used_crawlies, i, _entry);
            //_inserted = true;
            //break;
        //}
    //}
    //
    //if (!_inserted) {
        //array_push(used_crawlies, _entry);
    //}
    //
    //if(array_length(crawlies) > 0){
        //crawly = array_pop(crawlies)
        //crawly.alive = true
        //show_debug_message(used_crawlies)
        //crawly.init()
    //}else{
        //gen++
        //crawly_n = 0
        //var _best_nets = [used_crawlies[0].crawly.net,used_crawlies[1].crawly.net];
        //for (var i = 0; i < array_length(used_crawlies); i++) {
            //if(i> array_length(used_crawlies)/5){
                //array_push(crawlies, new Crawly(100, 300, "Instances"));
            //}else{
               //net = round(random(1))
               //var _child_net = _best_nets[net].clone(); // Always clone first so _best_net stays intact!
               //if (i > 0) {
                   //// Keep index 0 as an exact copy of the champion; mutate the other 9
                   //_child_net.mutate(0.15, 0.3);
               //}
               //array_push(crawlies, new Crawly(100, 300, "Instances", _child_net)); 
            //}
            //
        //}
        //
        //// Clear used_crawlies for the new generation
        //used_crawlies = [];
        //crawly = array_pop(crawlies)
        //crawly.alive = true
        //used_crawlies = []
        //crawly.init()
    //}
    
//}
stepcount++