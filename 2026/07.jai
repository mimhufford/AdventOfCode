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

    add_offset_rule :: (src: string, dst: string, dx: float, dy: float) #expand {
        location := find_or_add(*locations, src);
        rule := array_add(*location.rules);
        rule.type = .OFFSET;
        rule.dx = dx;
        rule.dy = dy;
        rule.a = dst;
    }

    for split(trim_right(input), "\n") {
        id := read_word(*it);
        read_word(*it); // is
    
        if it[0] == {
            case "a"; {
                location := find_or_add(*locations, id);
                read_word(*it); // at
                location.x = read_s64(*it).(float);
                advance(*it); // ,
                location.y = read_s64(*it).(float);
                location.resolved = true;
            }
            case "+"; #through;
            case "-"; {
                if it[0] == "+" advance(*it);
                dx := read_s64(*it).(float);
                advance(*it); // ,
                if it[0] == "+" advance(*it);
                dy := read_s64(*it).(float);
                from := read_word(*it);
                dst := read_word(*it);
                add_offset_rule(id, dst, +dx, +dy);
                add_offset_rule(dst, id, -dx, -dy);
            }
            case "b"; {
                // TODO: add related rules
                location := find_or_add(*locations, id);
                rule := array_add(*location.rules);
                rule.type = .BETWEEN;
                read_word(*it); // between
                rule.a = read_word(*it);
                read_word(*it); // and
                rule.b = read_word(*it);
            }
        }
    }

    unresolved : [..]*Location;
    for * locations if it.resolved == false array_add(*unresolved, it);

    while true {
        resolved := 0;

        for location: unresolved {
            for rule: location.rules {
                if #complete rule.type == {
                    case .OFFSET; {
                        other := table_find_pointer(*locations, rule.a);
                        if !other.resolved continue rule;
                        location.x = other.x + rule.dx;
                        location.y = other.y + rule.dy;
                        location.resolved = true;
                        remove location;
                        resolved += 1;
                    }
                    case .BETWEEN; {
                        a := table_find_pointer(*locations, rule.a);
                        if !a continue rule; // temporary
                        if !a.resolved continue rule;
                        b := table_find_pointer(*locations, rule.b);
                        if !b continue rule; // temporary
                        if !b.resolved continue rule;
                        location.x = 0.5 * (a.x + b.x);
                        location.y = 0.5 * (a.y + b.y);
                        location.resolved = true;
                        remove location;
                        resolved += 1;
                    }
                } 
            }
        }

        if resolved == 0 break;
    }

    shovel := table_find_pointer(*locations, "SHOVEL");
    x      := table_find_pointer(*locations, "X");

    part1 := tprint("%,%", shovel.x, shovel.y);
    part2 := tprint("%,%", x.x, x.y);

    return tprint("%", part1), tprint("%", part2);
}