day3 :: (input: string) -> string, string
{
    map := split(trim_right(input), "\n");
    width := map[0].count;
    height := map.count;

    part1, part2 := 0;

    check_rotated :: (t: s64, l: s64, dx: s64, dy: s64) -> s64 #expand {
        // top right corner
        {
            if map[t+dy][l+dx] != "#" return 0;
        }

        // bottom right corner
        {
            b := t + dy + dx;
            r := l + dx - dy;
            if b >= height return 0;
            if r < 0 return 0;
            if map[b][r] != "#" return 0;
        }
        // bottom left corner
        {
            b := t + dx;
            r := l - dy;
            if b >= height return 0;
            if r < 0 return 0;
            if map[b][r] != "#" return 0;
        }

        return 1;
    }

    for t: 0..height-2 {
        for l: 0..width-2 {
            if map[t][l] != "#" continue;

            for dx: 1..width-l-1 {
                aligned := check_rotated(t, l, dx, 0);
                part1, part2 += aligned;

                for dy: 1..height-t-1 {
                    part2 += check_rotated(t, l, dx, dy);
                }
            }
        }
    }
    
    return tprint("%", part1), tprint("%", part2);
}