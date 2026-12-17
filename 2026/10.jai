day10 :: (input: string) -> string, string
{
    regions := parse_regions(input);
    
    for * regions calculate_costs(it);

    part1 := 1;
    for * region: regions {
        cost := 0;
        for region.robots cost += region.map[it.y][it.x];
        part1 *= cost;
    }

    part2 := 1;
    for * regions part2 *= broadcast_cost(it);

    return tprint("%", part1), tprint("%", part2);
}

#scope_file

V2 :: struct {x: s32; y: s32; #overlay(x) hash : u64; };

Region :: struct {
    map : [..][..]s64;
    shelters : [..]V2;
    robots : [..]V2;
}

parse_regions :: (input: string) -> [..]Region {
    regions : [..]Region;

    for split(trim_right(input), "\n\n") {
        region := array_add(*regions);

        data := split(it, "\n");
        for data_row, y: data {
            row := array_add(*region.map);
            for data_cell, x: data_row {
                array_add(row, ifx data_cell == "#" then -1); 
                if data_cell == "S" array_add(*region.shelters, { x = x.(s32), y = y.(s32) });
                if data_cell == "@" array_add(*region.robots,   { x = x.(s32), y = y.(s32) });
            } 
        }
    }

    return regions;
}

calculate_costs :: (region: *Region) {
    seen : Table(u64, u8);
    queue : Queue(struct {using pos: V2; steps: s64; });

    for region.shelters push_front(*queue, { x = it.x, y = it.y, steps = 0 });

    while queue.count {
        curr := pop_front(*queue);
        _, new := find_or_add(*seen, curr.hash);
        if !new continue;
        region.map[curr.y][curr.x] = curr.steps;

        for V2.[{-1, 0}, {1, 0}, {0, -1}, {0, 1}] {
            x, y := curr.x + it.x, curr.y + it.y;
            if region.map[y][x] == -1 continue;
            push_back(*queue, {x = x, y = y, steps = curr.steps + 1});
        }
    }
}

broadcast_cost :: (region: *Region) -> s64 {
    State :: struct { positions: [..]V2; steps: s64; }

    hash :: (s: State) -> u64 {
        result : u64;
        for s.positions result = fnv1a_hash(result, it.hash);
        return result;
    }

    // hash of robot positions => lowest cost found
    seen : Table(u64, s64);
    queue : Queue(State);

    start_state : State;
    for region.robots array_add(*start_state.positions, it);
    push_back(*queue, start_state);

    end_state : State;
    for region.shelters array_add(*end_state.positions, it);
    end_hash := hash(end_state);
    end_best := S64_MAX;

    while queue.count {
        curr := pop_back(*queue);
        curr_hash := hash(curr);

        // check if we've already found a better way here
        best, new := find_or_add(*seen, curr_hash);
        if new best.* = S64_MAX;
        if best.* <= curr.steps continue;
        best.* = curr.steps;
        if curr_hash == end_hash end_best = curr.steps;

        // check if it's even possible to beat the currently best end result
        worse := false;
        for curr.positions if region.map[it.y][it.x] + best.* >= end_best { worse = true; break; }
        if worse continue;

        // TODO: better heuristic for picking next directions
        // - find robot position with highest distance to shelter
        // - order directions to be towards smaller distances
        farthest_distance := S64_MIN;
        farthest_robot : V2;
        // TODO: could combine with previous loop
        for curr.positions {
            if region.map[it.y][it.x] <= farthest_distance continue;
            farthest_distance = region.map[it.y][it.x];
            farthest_robot = it;
        }

        // queue up the next moves
        for dir: V2.[{-1, 0}, {0, -1}, {1, 0}, {0, 1}] {
            next : State;
            next.steps = curr.steps + 1;
            for curr.positions {
                next_pos := V2.{it.x + dir.x, it.y + dir.y};
                if region.map[next_pos.y][next_pos.x] == -1 next_pos = it;
                array_add(*next.positions, next_pos);
            }
            push_back(*queue, next);
        }

        array_free(curr.positions);
    }

    print("%\n", end_best);
    return end_best;
}