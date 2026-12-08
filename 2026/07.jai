day7 :: (input: string) -> string, string
{
    Location :: struct {
        rules : [..]Rule;
        pos : Vector2;
        resolved := false;
        aliases : [..]*Location;
    }
    
    Rule :: struct {
        type : enum { OFFSET; BETWEEN; EXTENDS; };
        a_id, b_id : string;
        a, b : *Location;
        delta : Vector2;
    }

    locations : Table(string, Location);

    add_offset_rule :: (src: string, dst: string, delta: Vector2) #expand {
        location := find_or_add(*locations, src);
        rule := array_add(*location.rules);
        rule.type = .OFFSET;
        rule.delta = delta;
        rule.a_id = dst;
    }

    add_between_rule :: (src: string, a: string, b: string) #expand {
        location := find_or_add(*locations, src);
        rule := array_add(*location.rules);
        rule.type = .BETWEEN;
        rule.a_id = a;
        rule.b_id = b;
    }

    add_extends_rule :: (src: string, near: string, far: string) #expand {
        location := find_or_add(*locations, src);
        rule := array_add(*location.rules);
        rule.type = .EXTENDS;
        rule.a_id = near;
        rule.b_id = far;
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

    // Pre-pass to hook up pointers to avoid lots of table lookups later
    for * location, id: locations {
        for * rule: location.rules {
            if rule.a_id then rule.a = table_find_pointer(*locations, rule.a_id);
            if rule.b_id then rule.b = table_find_pointer(*locations, rule.b_id);
        }
    }

    // Find aliases
    for * location: locations {
        for * rule: location.rules {
            if rule.type == {
                case .OFFSET; {
                    for * other_location: locations {
                        if location == other_location continue;
                        for * other_rule: other_location.rules {
                            if rule.type  != other_rule.type   continue;
                            if rule.a     != other_rule.a      continue;
                            if rule.delta != other_rule.delta  continue;
                            array_add_if_unique(*location.aliases, other_location);
                        }
                    }
                }
                case .BETWEEN; {
                    for * other_location: locations {
                        if location == other_location continue;
                        for * other_rule: other_location.rules {
                            if rule.type  != other_rule.type   continue;
                            if (rule.a == other_rule.a && rule.b == other_rule.b) ||
                               (rule.a == other_rule.b && rule.b == other_rule.a) {
                                array_add_if_unique(*location.aliases, other_location);
                            }
                        }
                    }
                }
            }
        }
    }

    // Collect any unresolved locations
    unresolved : [..]*Location;
    for * locations if it.resolved == false array_add(*unresolved, it);

    // Keep trying to resolve rules until nothing changes
    while true {
        resolved := 0;

        for location: unresolved {
            for alias: location.aliases {
                if !alias.resolved continue;
                location.pos = alias.pos;
                location.resolved = true;
                resolved += 1;
                remove location;
                continue location;
            }
            for * rule: location.rules {
                if #complete rule.type == {
                    case .OFFSET; {
                        other := rule.a;
                        if !other.resolved continue rule;
                        location.pos = other.pos + rule.delta;
                        location.resolved = true;
                        resolved += 1;
                        remove location;
                        continue location;
                    }
                    case .BETWEEN; {
                        a := rule.a;
                        if !a.resolved continue rule;
                        b := rule.b;
                        if !b.resolved continue rule;
                        location.pos = 0.5 * (a.pos + b.pos);
                        location.resolved = true;
                        resolved += 1;
                        remove location;
                        continue location;
                    }
                    case .EXTENDS; {
                        near := rule.a;
                        if !near.resolved continue rule;
                        far := rule.b;
                        if !far.resolved continue rule;
                        location.pos = 2 * near.pos - far.pos;
                        location.resolved = true;
                        resolved += 1;
                        remove location;
                        continue location;
                    }
                } 
            }
        }

        if resolved == 0 break;
    }

    // print("%\n", unresolved.count);

    shovel := table_find_pointer(*locations, "SHOVEL");
    x      := table_find_pointer(*locations, "X");

    part1 := tprint("%,%", shovel.pos.x, shovel.pos.y);
    part2 := tprint("%,%", x.pos.x, x.pos.y);

    return tprint("%", part1), tprint("%", part2);
}