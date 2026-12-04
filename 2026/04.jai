day4 :: (input: string) -> string, string
{
    part1, part2 := 0;

    for barcode: split(trim_right(input), "\n") {
        for length: 1..barcode.count {

            pattern : [..]u8;
            for 1..length array_add(*pattern, "?");

            for i: 0..barcode.count-1 {
                if barcode[i] == "?" continue;
                pi := i % length;
                if pattern[pi] == "?" { pattern[pi] = barcode[i]; continue; }
                if pattern[pi] != barcode[i] continue length;
            }

            part1 += length;
            continue barcode;
        }
    }

    return tprint("%", part1), tprint("%", part2);
}