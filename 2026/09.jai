day9 :: (input: string) -> string, string
{
    microseconds : [256]s8;
    microseconds[#char "|"] = 2;
    microseconds[#char "-"] = 3;
    microseconds[#char "F"] = 5;
    microseconds[#char "7"] = 7;
    microseconds[#char "L"] = 11;
    microseconds[#char "J"] = 13;

    map := split(trim_right(input), "\n");
    width := map[0].count;
    height := map.count;

    neighbour_state :: (x: s64, y: s64, dx: s64, dy: s64) -> (blocked: bool, open: bool) #expand {
        if x + dx < 0 return true, false;
        if y + dy < 0 return true, false;
        if x + dx >= width return true, false;
        if y + dy >= height return true, false;
        neighbour := map[y+dy][x+dx];
        if neighbour == "#" return true, false;
        if neighbour == "|" return dx != 0, dy != 0;
        if neighbour == "-" return dy != 0, dx != 0;
        if neighbour == "F" return dx == +1 || dy == +1, dx == -1 || dy == -1;
        if neighbour == "7" return dx == -1 || dy == +1, dx == +1 || dy == -1;
        if neighbour == "L" return dx == +1 || dy == -1, dx == -1 || dy == +1;
        if neighbour == "J" return dx == -1 || dy == -1, dx == +1 || dy == +1;
        assert(neighbour == ".");
        return false, false;
    }

    while true {
        changed := false;

        for y: 0..height-1 {
            for x: 0..width-1 {
                if map[y][x] != "." continue;
                lb, lo := neighbour_state(x, y, -1,  0);
                rb, ro := neighbour_state(x, y, +1,  0);
                ub, uo := neighbour_state(x, y,  0, -1);
                db, do := neighbour_state(x, y,  0, +1);
                if lb && ub { map[y][x] = "F"; changed = true; }
                if lb && db { map[y][x] = "L"; changed = true; }
                if rb && ub { map[y][x] = "7"; changed = true; }
                if rb && db { map[y][x] = "J"; changed = true; }
                if lb && rb { map[y][x] = "|"; changed = true; }
                if ub && db { map[y][x] = "-"; changed = true; }
                if lo && uo { map[y][x] = "J"; changed = true; }
                if lo && do { map[y][x] = "7"; changed = true; }
                if ro && uo { map[y][x] = "L"; changed = true; }
                if ro && do { map[y][x] = "F"; changed = true; }
                if lo && ro { map[y][x] = "-"; changed = true; }
                if uo && do { map[y][x] = "|"; changed = true; }
            }
        }

        if !changed break;
    }

    part1 := 0;
    part2 := 0;

    for y: 0..height-1 for x: 0..width-1 part1 += microseconds[map[y][x]] * (1 + y + 1000 * x);

    return tprint("%", part1), tprint("%", part2);
}