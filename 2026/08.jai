day8 :: (input: string) -> string, string
{
    lines := split(trim_right(input), "\n");

    seed := advance(lines[0], 6);
    start := read_s64(*advance(lines[1], 16));
    length := read_s64(*advance(lines[2], 17));

    letter :: (n: s64) -> u8 #expand {
        while n > seed.count {
            n -= seed.count;
            k := (sqrt(2 * n.(float64)) + 0.5).(s64);
            n = k * (k + 1) / 2 + k - n;
        }
        return seed[n - 1];
    }

    part1, part2: [..]u8;

    for start..start+length-1 array_add(*part1, letter(it));
    start += 100000000000000;
    for start..start+length-1 array_add(*part2, letter(it));

    return part1.(string), part2.(string);
}