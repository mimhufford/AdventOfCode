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

    resolve_forced_traces :: () #expand {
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
    }

    resolve_forced_traces();
    part1 := 0;
    for y: 0..height-1 for x: 0..width-1 part1 += microseconds[map[y][x]] * (1 + y + 1000 * x);

    for map print("%\n", it);

    while true {
        changed := false;

        for y: 0..height-1 {
            for x: 0..width-1 {
                if map[y][x] != "." continue;
                lb, lo := neighbour_state(x, y, -1,  0);
                rb, ro := neighbour_state(x, y, +1,  0);
                ub, uo := neighbour_state(x, y,  0, -1);
                db, do := neighbour_state(x, y,  0, +1);

                print("%, %\n", x, y);

                Direction :: struct { dx: s8; dy: s8; };

                possible_directions : [..]Direction;
                if !lb && !lo array_add(*possible_directions, {-1, 0});
                if !rb && !ro array_add(*possible_directions, {+1, 0});
                if !ub && !uo array_add(*possible_directions, {0, -1});
                if !db && !do array_add(*possible_directions, {0, +1});

                if possible_directions.count > 2 continue;
                assert(possible_directions.count == 2);

                connected_direction : Direction;
                if lo connected_direction = {-1, 0};
                if ro connected_direction = {+1, 0};
                if uo connected_direction = {0, -1};
                if do connected_direction = {0, +1};

                print("  connected in direction: (%, %)\n", connected_direction.dx, connected_direction.dy);
                print("  possible directions:\n");
                for possible_directions print("  - (%, %)\n", it.dx, it.dy);
                print("\n");

                curr_x := x + connected_direction.dx;
                curr_y := y + connected_direction.dy;
                curr_d := connected_direction;

                while true {
                    print("= travelled to (%,%)\n", curr_x, curr_y);
                    if map[curr_y][curr_x] == {
                        case "."; print("end\n"); break;
                        case "|"; // nothing to do
                        case "-"; // nothing to do
                        case "F"; {
                            if curr_d.dx == -1 {
                                curr_d.dx = 0;
                                curr_d.dy = 1;
                            } else {
                                curr_d.dx = 1;
                                curr_d.dy = 0;
                            }
                        }
                        case "7"; {
                            if curr_d.dx == 1 {
                                curr_d.dx = 0;
                                curr_d.dy = 1;
                            } else {
                                curr_d.dx = -1;
                                curr_d.dy = 0;
                            }
                        }
                        case "L"; {
                            if curr_d.dx == -1 {
                                curr_d.dx = 0;
                                curr_d.dy = -1;
                            } else {
                                curr_d.dx = 1;
                                curr_d.dy = 0;
                            }
                        }
                        case "J"; {
                            if curr_d.dx == 1 {
                                curr_d.dx = 0;
                                curr_d.dy = -1;
                            } else {
                                curr_d.dx = -1;
                                curr_d.dy = 0;
                            }
                        }
                        case; assert(false);
                    }
                    curr_x, curr_y += curr_d.dx, curr_d.dy;
                }

                if abs(curr_x - x) + abs(curr_y - y) == 1 {
                    print("!!!!!! found an elimination !!!!!!\n");
                    print("Cannot go in direction: %, %\n", curr_x - x, curr_y - y);

                    chosen_direction := possible_directions[0];
                    if chosen_direction.dx == curr_x - x && chosen_direction.dy == curr_y - y {
                        chosen_direction = possible_directions[1];
                    }

                    print("Need to connect in dirs:\n");
                    print(" - (%, %)\n", chosen_direction.dx, chosen_direction.dy);
                    print(" - (%, %)\n", connected_direction.dx, connected_direction.dy);

                    print("BEFORE:\n");
                    for map print("%\n", it);

                    map[y][x] = get_char_for_directions(chosen_direction.dx, chosen_direction.dy, connected_direction.dx, connected_direction.dy);

                    print("\nAFTER:\n");
                    for map print("%\n", it);

                    changed = true;
                    break y;
                }
            }
        }

        if changed resolve_forced_traces(); else break;
    }

    print("\FINAL:\n");
    for map print("%\n", it);

    part2 := 0;
    for y: 0..height-1 for x: 0..width-1 part2 += microseconds[map[y][x]] * (1 + y + 1000 * x);

    return tprint("%", part1), tprint("%", part2);
}

#scope_file

get_char_for_directions :: (ax: s8, ay: s8, bx: s8, by: s8) -> u8 {
    if (ax == -1 || bx == -1) && (ax == +1 || bx == +1) return "-";
    if (ay == -1 || by == -1) && (ay == +1 || by == +1) return "|";
    if (ax == -1 || bx == -1) && (ay == -1 || by == -1) return "J";
    if (ax == -1 || bx == -1) && (ay == +1 || by == +1) return "7";
    if (ax == +1 || bx == +1) && (ay == +1 || by == +1) return "F";
    if (ax == +1 || bx == +1) && (ay == -1 || by == -1) return "L";
    assert(false);
    return " ";
}