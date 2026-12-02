day2 :: (input: string) -> string, string
{
    map : [255]u8;
    map[#char "r"] = 6;
    map[#char "o"] = 1;
    map[#char "y"] = 2;
    map[#char "g"] = 3;
    map[#char "b"] = 4;
    map[#char "v"] = 5;

    commands : [..]u8;
    for c: trim_right(input) array_add(*commands, map[c]);

    part1 := run(commands);

    quick_sort(commands, (a: u8, b: u8) -> s32 {
        if a > b return -1;
        if b > a return +1;
        return 0;
    });

    part2 := run(commands);
    
    return tprint("%", part1), tprint("%", part2);
}

#scope_file

run :: (commands: []u8) -> s64 {
    curr, moves := 6, 0;

    for next: commands {
        dist := next - curr;
        if dist < 1 dist += 6;
        moves += dist;
        curr = next;
    }

    return moves;
}