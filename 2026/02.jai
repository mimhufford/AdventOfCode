day2 :: (input: string) -> string, string
{
    map : [255]u8;
    map[#char "r"] = 0;
    map[#char "o"] = 1;
    map[#char "y"] = 2;
    map[#char "g"] = 3;
    map[#char "b"] = 4;
    map[#char "v"] = 5;

    commands : [..]u8;
    for c: trim_right(input) array_add(*commands, map[c]);

    curr := 0;
    part1 := 0;

    for next: commands {
        part1 += dist[curr][next];
        curr = next;
    }

    quick_sort(commands, (a: u8, b: u8) -> s32 {
        d1 := dist[0][a];
        d2 := dist[0][b];
        if d1 > d2 return -1;
        if d2 > d1 return +1;
        return 0;
    });

    curr = 0;
    part2 := 0;

    for next: commands {
        part2 += dist[curr][next];
        curr = next;
    }
    
    return tprint("%", part1), tprint("%", part2);
}

#scope_file

dist :: []s8.[
    // 0 1 2 3 4 5
    // r o y g b v
      [6,1,2,3,4,5], // r
      [5,6,1,2,3,4], // o
      [4,5,6,1,2,3], // y
      [3,4,5,6,1,2], // g
      [2,3,4,5,6,1], // b
      [1,2,3,4,5,6], // v
];