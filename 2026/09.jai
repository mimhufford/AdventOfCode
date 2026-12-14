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
    for y: 0..height-1 for x: 0..width-1 part1 += microseconds[map[y][x]] * (1 + y + 1000 * x);

    for map print("%\n", it);

    // loop over unresolved tiles
    // if it doesn't have an open neighbour then continue
    // if it has 2 possible directions it could go in (i.e not blocked & not open)
    // - walk the path that it definitely connects to until it gets to another unresolved tile
    // - if the new unresolved tile is adjacent to the first unresolved tile then it can't connect that way

    while true {
        changed := false;

        for y: 0..height-1 {
            for x: 0..width-1 {
                if map[y][x] != "." continue;
                lb, lo := neighbour_state(x, y, -1,  0);
                rb, ro := neighbour_state(x, y, +1,  0);
                ub, uo := neighbour_state(x, y,  0, -1);
                db, do := neighbour_state(x, y,  0, +1);

                Direction :: struct { dx: s8; dy: s8; };

                possible_directions : [..]Direction;
                if !lb && !lo array_add(*possible_directions, {-1, 0});
                if !rb && !ro array_add(*possible_directions, {+1, 0});
                if !ub && !uo array_add(*possible_directions, {0, -1});
                if !db && !do array_add(*possible_directions, {0, +1});

                if possible_directions.count > 2 continue;

                backtrack_direction : Direction;
                if lo backtrack_direction = {-1, 0};
                if ro backtrack_direction = {+1, 0};
                if uo backtrack_direction = {0, -1};
                if do backtrack_direction = {0, +1};

                print("%, %\n", x, y);
                print("  connected in direction: (%, %)\n", backtrack_direction.dx, backtrack_direction.dy);
                print("  possible directions:\n");
                for possible_directions print("  - (%, %)\n", it.dx, it.dy);
                print("\n");

                curr_x := x + backtrack_direction.dx;
                curr_y := y + backtrack_direction.dy;

                while true {
                    print("= travelled to (%,%)\n", curr_x, curr_y);
                    if map[curr_y][curr_x] == {
                        case "."; print("end\n"); break;
                        case "|"; // nothing to do
                        case "-"; // nothing to do
                        case "F"; {
                            if backtrack_direction.dx == -1 {
                                backtrack_direction.dx = 0;
                                backtrack_direction.dy = 1;
                            } else {
                                backtrack_direction.dx = 1;
                                backtrack_direction.dy = 0;
                            }
                        }
                        case "7"; {
                            if backtrack_direction.dx == 1 {
                                backtrack_direction.dx = 0;
                                backtrack_direction.dy = 1;
                            } else {
                                backtrack_direction.dx = -1;
                                backtrack_direction.dy = 0;
                            }
                        }
                        case "L"; {
                            if backtrack_direction.dx == -1 {
                                backtrack_direction.dx = 0;
                                backtrack_direction.dy = -1;
                            } else {
                                backtrack_direction.dx = 1;
                                backtrack_direction.dy = 0;
                            }
                        }
                        case "J"; {
                            if backtrack_direction.dx == 1 {
                                backtrack_direction.dx = 0;
                                backtrack_direction.dy = -1;
                            } else {
                                backtrack_direction.dx = -1;
                                backtrack_direction.dy = 0;
                            }
                        }
                        case; assert(false);
                    }
                    curr_x, curr_y += backtrack_direction.dx, backtrack_direction.dy;
                }

                if abs(curr_x - x) + abs(curr_y - y) == 1 {
                    print("!!!!!!!!!!!!!!!! found an elimination !!!!!!!!!!!!!!!!!!!\n");
                }
            }
        }

        if !changed break;
    }
    part2 := 0;


    return tprint("%", part1), tprint("%", part2);
}