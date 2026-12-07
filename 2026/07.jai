day7 :: (input: string) -> string, string
{
    Location :: struct {
        rules : [..]Rule;
        x, y : float;
        resolved := false;
    }
    
    Rule :: struct {
        type : enum { OFFSET; BETWEEN; };
        a, b : string; // a for offset, a and b for between
        dx, dy : float;
    }

    locations : Table(string, Location);

    for split(trim_right(input), "\n") {
        id := read_word(*it);
        read_word(*it); // is
        location := find_or_add(*locations, id);
    
        if it[0] == {
            case "a"; {
                read_word(*it); // at
                location.x = read_s64(*it).(float);
                advance(*it); // ,
                location.y = read_s64(*it).(float);
                location.resolved = true;
            }
            case "+"; #through;
            case "-"; {
                rule := array_add(*location.rules);
                rule.type = .OFFSET;
                if it[0] == "+" advance(*it);
                rule.dx = read_s64(*it).(float);
                advance(*it); // ,
                if it[0] == "+" advance(*it);
                rule.dy = read_s64(*it).(float);
                from := read_word(*it);
                rule.a = read_word(*it);
            }
            case "b"; {
                rule := array_add(*location.rules);
                rule.type = .BETWEEN;
                read_word(*it); // between
                rule.a = read_word(*it);
                read_word(*it); // and
                rule.b = read_word(*it);
            }
        }
    }

    solve :: (id: string, locations: *Table(string, Location)) -> float, float {
        loc := table_find_pointer(locations, id);
        if loc.resolved return loc.x, loc.y;

        for r: loc.rules {
            if #complete r.type == {
                case .OFFSET; {
                    x, y := solve(r.a, locations);
                    loc.resolved = true;
                    loc.x = r.dx + x;
                    loc.y = r.dy + y;
                    return loc.x, loc.y;
                }
                case .BETWEEN; {
                    ax, ay := solve(r.a, locations);
                    bx, by := solve(r.b, locations);
                    loc.resolved = true;
                    loc.x = 0.5 * (ax + bx);
                    loc.y = 0.5 * (ay + by);
                    return loc.x, loc.y;
                }
            }
        }

        return 123456789, 123456789;
    }

    shovel_x, shovel_y := solve("SHOVEL", *locations);
    part1 := tprint("%,%", shovel_x, shovel_y);

    part2 := 0;
    return tprint("%", part1), tprint("%", part2);
}