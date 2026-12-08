day7 :: (input: string) -> string, string
{
    Location :: struct {
        rules : [..]Rule;
        pos : Vector2;
        resolved := false;
    }
    
    Rule :: struct {
        type : enum { OFFSET; BETWEEN; EXTENDS; };
        a, b : string; // a for offset, a and b for between and extends
        delta : Vector2;
    }

    locations : Table(string, Location);

    add_offset_rule :: (src: string, dst: string, delta: Vector2) #expand {
        location := find_or_add(*locations, src);
        rule := array_add(*location.rules);
        rule.type = .OFFSET;
        rule.delta = delta;
        rule.a = dst;
    }

    add_between_rule :: (src: string, a: string, b: string) #expand {
        location := find_or_add(*locations, src);
        rule := array_add(*location.rules);
        rule.type = .BETWEEN;
        rule.a = a;
        rule.b = b;
    }

    add_extends_rule :: (src: string, near: string, far: string) #expand {
        location := find_or_add(*locations, src);
        rule := array_add(*location.rules);
        rule.type = .EXTENDS;
        rule.a = near;
        rule.b = far;
    }

    for split(trim_right(input), "\n") {
        id := read_word(*it);
        read_word(*it); // is
    
        if it[0] == {
            case "a"; {
                location := find_or_add(*locations, id);
                read_word(*it); // at
                location.pos.x = read_s64(*it).(float);
                advance(*it); // ,
                location.pos.y = read_s64(*it).(float);
                location.resolved = true;
            }
            case "+"; #through;
            case "-"; {
                delta : Vector2;
                if it[0] == "+" advance(*it);
                delta.x = read_s64(*it).(float);
                advance(*it); // ,
                if it[0] == "+" advance(*it);
                delta.y = read_s64(*it).(float);
                from := read_word(*it);
                dst := read_word(*it);
                add_offset_rule(id, dst,  delta);
                add_offset_rule(dst, id, -delta);
            }
            case "b"; {
                read_word(*it); // between
                a := read_word(*it);
                read_word(*it); // and
                b := read_word(*it);
                add_between_rule(id, a, b);
                add_extends_rule(a, id, b);
                add_extends_rule(b, id, a);
            }
        }
    }

    // TODO: add a pass which hooks up pointers between Locations rather than repeated table_find_pointer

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
                        location.pos = other.pos + rule.delta;
                        location.resolved = true;
                        remove location;
                        resolved += 1;
                    }
                    case .BETWEEN; {
                        a := table_find_pointer(*locations, rule.a);
                        if !a.resolved continue rule;
                        b := table_find_pointer(*locations, rule.b);
                        if !b.resolved continue rule;
                        location.pos = 0.5 * (a.pos + b.pos);
                        location.resolved = true;
                        remove location;
                        resolved += 1;
                    }
                    case .EXTENDS; {
                        near := table_find_pointer(*locations, rule.a);
                        if !near.resolved continue rule;
                        far := table_find_pointer(*locations, rule.b);
                        if !far.resolved continue rule;
                        location.pos = 2 * near.pos - far.pos;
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

    part1 := tprint("%,%", shovel.pos.x, shovel.pos.y);
    part2 := tprint("%,%", x.pos.x, x.pos.y);

    return tprint("%", part1), tprint("%", part2);
}