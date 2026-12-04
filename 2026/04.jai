day4 :: (input: string) -> string, string
{
    find_pattern_length :: (barcode: string) -> s64 {
        for length: 1..barcode.count-1 {

            pattern : [..]u8;
            for 1..length array_add(*pattern, "?");

            for i: 0..barcode.count-1 {
                if barcode[i] == "?" continue;
                pi := i % length;
                if pattern[pi] == "?" { pattern[pi] = barcode[i]; continue; }
                if pattern[pi] != barcode[i] continue length;
            }

            return length;
        }

        return barcode.count;
    }

    part1, part2 := 0;

    for barcode: split(trim_right(input), "\n") {
        part1 += find_pattern_length(barcode);
    }

    return tprint("%", part1), tprint("%", part2);
}