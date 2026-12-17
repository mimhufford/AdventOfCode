day10 :: (input: string) -> string, string
{
    regions := parse_regions(input);
    
    for * regions calculate_costs(it);

    part1 := 1;
    for * region: regions {
        cost := 0;
        for region.starts cost += region.map[it.y][it.x];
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
    destinations : [..]V2;
    starts : [..]V2;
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
                if data_cell == "S" array_add(*region.destinations, { x = x.(s32), y = y.(s32) });
                if data_cell == "@" array_add(*region.starts,       { x = x.(s32), y = y.(s32) });
            } 
        }
    }

    return regions;
}

calculate_costs :: (region: *Region) {
    seen : Table(u64, u8);
    queue : Queue(struct {using pos: V2; steps: s64; });

    for region.destinations push_front(*queue, { x = it.x, y = it.y, steps = 0 });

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
    return 0;
}