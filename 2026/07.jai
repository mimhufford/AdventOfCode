day7 :: (input: string) -> string, string
{
    Location :: struct {
        rules : [..]string;
        offsets : [..]Offset;
        betweens : [..]Between;
        x, y : float;
        resolved := false;
    }

    Between :: struct {
        a, b : string;
    }

    Offset :: struct {
        source : string;
        dx, dy : float;
    }

    locations : Table(string, Location);

    for split(trim_right(input), "\n") {
        id := read_word(*it);
        read_word(*it); // is
        location := find_or_add(*locations, id);
        array_add(*location.rules, it);
    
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
                offset := array_add(*location.offsets);
                if it[0] == "+" advance(*it);
                offset.dx = read_s64(*it).(float);
                advance(*it); // ,
                if it[0] == "+" advance(*it);
                offset.dy = read_s64(*it).(float);
                from := read_word(*it);
                offset.source = read_word(*it);
            }
            case "b"; {
                read_word(*it); // between
                between := array_add(*location.betweens);
                between.a = read_word(*it);
                read_word(*it); // and
                between.b = read_word(*it);
            }
        }
    }

    part1, part2 := 0;
    return tprint("%", part1), tprint("%", part2);
}