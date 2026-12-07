day7 :: (input: string) -> string, string
{
    locations : Table(string, Location);

    for split(trim_right(input), "\n") {
        id := read_word(*it);
        location, new := find_or_add(*locations, id);
        array_add(*location.rules, it);
    }

    part1, part2 := 0;
    return tprint("%", part1), tprint("%", part2);
}

Location :: struct {
    rules : [..]string;
}