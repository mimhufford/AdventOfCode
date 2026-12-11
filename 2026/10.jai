day10 :: (input: string) -> string, string
{
    regions := split(trim_right(input), "\n\n");

    part1 := 1;
    for regions part1 *= find_min_for_region(it);

    part2 := 0;

    return tprint("%", part1), tprint("%", part2);
}

#scope_file

find_min_for_region :: (region: string) -> s64 {
    V2 :: struct {x: s32; y: s32; #overlay(x) hash : u64; };
    seen : Table(u64, u8);
    queue : Queue(struct {using pos: V2; steps: s64; });
    map := split(region, "\n");

    for row, y: map {
        for cell, x: row {
            if cell != "S" continue;
            push_front(*queue, {x = x.(s32), y = y.(s32), steps = 0});
        } 
    }

    result := 0;

    while queue.count {
        curr := pop_front(*queue);
        _, new := find_or_add(*seen, curr.hash);
        if !new continue;

        for V2.[{-1, 0}, {1, 0}, {0, -1}, {0, 1}] {
            x, y := curr.x + it.x, curr.y + it.y;
            if map[y][x] == "." push_back(*queue, {x = x, y = y, steps = curr.steps + 1});
            if map[y][x] == "@" result += curr.steps + 1;
        }
    }

    return result;
}