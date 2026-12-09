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

    while true {
        changed := false;

        if !changed break;
    }

    part1 := 0;
    part2 := 0;

    return tprint("%", part1), tprint("%", part2);
}