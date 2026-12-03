day3 :: (input: string) -> string, string
{
    map := split(trim_right(input), "\n");
    width := map[0].count;
    height := map.count;

    part1 := 0;

    for t: 0..height-2 {
        for l: 0..width-2 {
            if map[t][l] != "#" continue;
            for r: l+1..width-1 {
                if map[t][r] != "#" continue;
                b := t + r - l;
                if b >= height continue;
                if map[b][l] != "#" continue;
                if map[b][r] != "#" continue;
                part1 += 1;
            }
        }
    }

    part2 := 0;

    check_aligned :: (t: s64, l: s64, dx: s64) -> s64 #expand {
        if map[t][l+dx] != "#" return 0;
        
        b := t + dx;
        if b >= height return 0;

        if map[b][l] != "#" return 0;
        if map[b][l + dx] != "#" return 0;
        return 1;
    }

    for t: 0..height-2 {
        for l: 0..width-2 {
            if map[t][l] != "#" continue;

            // walk across to the right
            for dx: 1..width-l-1 {
                part2 += check_aligned(t, l, dx);

                // walk down to the bottom
                for dy: 1..height-t-1 {
                    // top right
                    if map[t+dy][l+dx] != "#" continue;
                    // bottom right
                    {
                        b := t + dy + dx;
                        r := l + dx - dy;
                        if b >= height continue;
                        if r >= width continue;
                        if r < 0 continue;
                        if map[b][r] != "#" continue;
                    }
                    // bottom left
                    {
                        b := t + dx;
                        r := l - dy;
                        if b >= height continue;
                        if r >= width continue;
                        if r < 0 continue;
                        if map[b][r] != "#" continue;
                    }
                    part2 += 1;
                }
            }
        }
    }
    
    return tprint("%", part1), tprint("%", part2);
}