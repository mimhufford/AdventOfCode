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
    
    return tprint("%", part1), tprint("%", part2);
}