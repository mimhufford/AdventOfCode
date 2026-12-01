day1 :: (input: string) -> string, string
{
    counts : [1000]s64;
    
    while input {
        id := read_s64(*input);
        counts[id] += 1;
    }
    
    Entry :: struct { id: s64; count: s64; };
    top3, bot3 : [3]Entry;
    for * bot3 it.count = 999;

    for count, id: counts {
        if count == 0 continue;

        if count > top3[0].count {
            top3[2] = top3[1];
            top3[1] = top3[0];
            top3[0].id = id;
            top3[0].count = count;
        } else if count > top3[1].count {
            top3[2] = top3[1];
            top3[1].id = id;
            top3[1].count = count;
        } else if count > top3[2].count {
            top3[2].id = id;
            top3[2].count = count;
        }

        if count < bot3[0].count {
            bot3[2] = bot3[1];
            bot3[1] = bot3[0];
            bot3[0].id = id;
            bot3[0].count = count;
        } else if count < bot3[1].count {
            bot3[2] = bot3[1];
            bot3[1].id = id;
            bot3[1].count = count;
        } else if count < bot3[2].count {
            bot3[2].id = id;
            bot3[2].count = count;
        }
    }

    part1 := top3[0].id * top3[1].id * top3[2].id;
    part2 := bot3[0].id * bot3[1].id * bot3[2].id;

    return tprint("%", part1), tprint("%", part2);
}