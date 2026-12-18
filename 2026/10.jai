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
    State :: struct { positions: [..]V2; steps: s64; min_remaining: s64; }

    min_heap :: (a: []State, i: s64) {
        minimum := i; 

        l := 2 * i + 1; 
        if (l < a.count && a[l].min_remaining < a[minimum].min_remaining) minimum = l;

        r := 2 * i + 2; 
        if (r < a.count && a[r].min_remaining < a[minimum].min_remaining) minimum = r;

        if (minimum == i) return;

        swap(*a[i], *a[minimum]);
        min_heap(a, minimum);
    }

    extract_min :: (a: *[]State) -> State {
        value := a.*[0];
        array_unordered_remove_by_index(a, 0);
        min_heap(a.*, 0);
        return value;
    }

    hash :: (s: State) -> u64 {
        result : u64;
        for s.positions result = fnv1a_hash(result, it.hash);
        return result;
    }

    // hash of robot positions => lowest cost found
    seen : Table(u64, s64);
    queue : [..]State;

    start_state : State;
    for region.robots {
        array_add(*start_state.positions, it);
        start_state.min_remaining = max(start_state.min_remaining, region.map[it.y][it.x]);
    }
    array_add(*queue, start_state);

    end_state : State;
    for region.shelters array_add(*end_state.positions, it);
    end_hash := hash(end_state);
    end_best := S64_MAX;

    while queue.count {
        curr := extract_min(*queue);
        curr_hash := hash(curr);

        defer array_free(curr.positions);

        // check if we've already found a better way here
        best, new := find_or_add(*seen, curr_hash);
        if new best.* = S64_MAX;
        if best.* <= curr.steps continue;
        best.* = curr.steps;
        if curr_hash == end_hash end_best = curr.steps;

        // check if it's even possible to beat the currently best end result
        worse := false;
        for curr.positions if region.map[it.y][it.x] + curr.steps >= end_best { worse = true; break; }
        if worse continue;

        // queue up the next moves
        for dir: V2.[{-1, 0}, {0, -1}, {1, 0}, {0, 1}] {
            next : State;
            next.steps = curr.steps + 1;
            for curr.positions {
                next_pos := V2.{it.x + dir.x, it.y + dir.y};
                if region.map[next_pos.y][next_pos.x] == -1 next_pos = it;
                array_add(*next.positions, next_pos);
                next.min_remaining = max(next.min_remaining, region.map[next_pos.y][next_pos.x]);
            }
            array_add(*queue, next);
        }
    }

    return end_best;
}