day2 :: (input: string) -> string, string
{
    map : [255]s8;
    map[#char "r"] = 0;
    map[#char "o"] = 1;
    map[#char "y"] = 2;
    map[#char "g"] = 3;
    map[#char "b"] = 4;
    map[#char "v"] = 5;

    dist := []s8.[
        // 0 1 2 3 4 5
        // r o y g b v
          [6,1,2,3,4,5], // r
          [5,6,1,2,3,4], // o
          [4,5,6,1,2,3], // y
          [3,4,5,6,1,2], // g
          [2,3,4,5,6,1], // b
          [1,2,3,4,5,6], // v
    ];

    curr := #char "r";
    part1 := 0;

    for next: input {
        if next == 10 continue;
        part1 += dist[map[curr]][map[next]];
        curr = next;
    }
    
    part2 := 0;

    return tprint("%", part1), tprint("%", part2);
}