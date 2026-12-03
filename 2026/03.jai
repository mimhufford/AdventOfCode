day3 :: (input: string) -> string, string
{
    map := split(trim_right(input), "\n");
    width := map[0].count;
    height := map.count;

    part1, part2 := 0;

    check :: (t: s64, l: s64, dx: s64, dy: s64) -> s64 #expand {
        // top right corner
        if map[t+dy][l+dx] != "#" return 0;

        // bottom right corner
        b := t + dy + dx;
        if b >= height return 0;
        r := l + dx - dy;
        if r < 0 return 0;
        if map[b][r] != "#" return 0;
        
        // bottom left corner
        r = l - dy;
        if r < 0 return 0;
        b = t + dx;
        if map[b][r] != "#" return 0;

        return 1;
    }

    for t: 0..height-2 {
        for l: 0..width-2 {
            if map[t][l] != "#" continue;

            for dy: 0..height-t-1 {
                for dx: 1..width-l-1 {
                    count := check(t, l, dx, dy);
                    part1 += ifx dy == 0 then count;
                    part2 += count;
                }
            }
        }
    }
    
    return tprint("%", part1), tprint("%", part2);
}