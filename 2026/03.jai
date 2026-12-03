day3 :: (input: string) -> string, string
{
    map := split(trim_right(input), "\n");
    width := map[0].count;
    height := map.count;

    part1 := 0;

    for t: 0..height-2 {
        for l: 0..width-2 {
            tl := map[t][l];
            if tl != "#" continue;
            for r: l+1..width-1 {
                tr := map[t][r];
                if tr != "#" continue;
                b := t + r - l;
                if b >= height continue;
                bl := map[b][l];
                if bl != "#" continue;
                br := map[b][r];
                if br != "#" continue;
                part1 += 1;
            }
        }
    }

    part2 := 0;
    
    return tprint("%", part1), tprint("%", part2);
}