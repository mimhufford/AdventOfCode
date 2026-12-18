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
    Maze :: struct {
        cells : [..]V2;
        dist  : [..]s32;
        step  : [4][..]s32;
    }

    dirs :: V2.[{-1, 0}, {0, -1}, {1, 0}, {0, 1}];
    n := region.robots.count;
    w := region.map[0].count;
    h := region.map.count;

    mazes := NewArray(n, Maze);
    sizes := NewArray(n, u64);
    mults := NewArray(n, u64);

    // pre calculate moves
    ids := NewArray(w * h, s32);
    total : u64 = 1;
    for r: 0..n-1 {
        maze := *mazes[r];
        for * ids it.* = -1;

        start := region.robots[r];
        array_add(*maze.cells, start);
        ids[start.y * w + start.x] = 0;

        i := 0;
        while i < maze.cells.count {
            c := maze.cells[i];
            i += 1;
            for dirs {
                nx, ny := c.x + it.x, c.y + it.y;
                if region.map[ny][nx] == -1 continue;
                if ids[ny * w + nx] != -1 continue;
                ids[ny * w + nx] = xx maze.cells.count;
                array_add(*maze.cells, .{x = nx, y = ny});
            }
        }

        for d: 0..3 array_resize(*maze.step[d], maze.cells.count);
        array_resize(*maze.dist, maze.cells.count);

        for c, ci: maze.cells {
            maze.dist[ci] = xx region.map[c.y][c.x];
            for dirs {
                nx, ny := c.x + it.x, c.y + it.y;
                maze.step[it_index][ci] = ifx region.map[ny][nx] == -1 then ci.(s32) else ids[ny * w + nx];
            }
        }

        sizes[r] = xx maze.cells.count;
        mults[r] = total;
        total *= sizes[r];
    }

    Entry :: struct { key: u64; g: s32; }
    seen : Table(u64, s32);
    buckets : [..][..]Entry;
    locals := NewArray(n, s32);

    start_key : u64;
    start_h : s32;
    for r: 0..n-1 {
        start_key += 0 * mults[r];
        start_h = max(start_h, mazes[r].dist[0]);
    }
    while buckets.count <= start_h array_add(*buckets);
    array_add(*buckets[start_h], .{key = start_key, g = 0});
    table_set(*seen, start_key, 0);

    f : s32 = start_h;
    while f < buckets.count {
        i := 0;
        while i < buckets[f].count {
            cur := buckets[f][i];
            i += 1;

            best := table_find_pointer(*seen, cur.key);
            if best.* < cur.g continue;

            cur_h : s32;
            for r: 0..n-1 {
                locals[r] = xx ((cur.key / mults[r]) % sizes[r]);
                cur_h = max(cur_h, mazes[r].dist[locals[r]]);
            }
            if cur_h == 0 return cur.g;

            for d: 0..3 {
                nk : u64;
                nh : s32;
                for r: 0..n-1 {
                    nl := mazes[r].step[d][locals[r]];
                    nk += nl.(u64) * mults[r];
                    nh = max(nh, mazes[r].dist[nl]);
                }

                ng := cur.g + 1;
                old, new := find_or_add(*seen, nk);
                if !new && old.* <= ng continue;
                old.* = ng;

                nf := ng + nh;
                while buckets.count <= nf array_add(*buckets);
                array_add(*buckets[nf], .{key = nk, g = ng});
            }
        }
        f += 1;
    }

    return -1;
}