day4 :: (input: string) -> string, string
{
    barcodes := split(trim_right(input), "\n");
    
    part1 := find_pattern_length(..barcodes);
    part2 := find_pattern_length(join(..barcodes));

    return tprint("%", part1), tprint("%", part2);
}

find_pattern_length :: (barcodes: ..string) -> s64 {
    result := 0;

    for barcode: barcodes {
        for length: 1..barcode.count-1 {

            pattern : [..]u8;
            array_reserve(*pattern, length);
            for 1..length array_add(*pattern, "?");

            for c, i: barcode {
                if c == "?" continue;
                pi := i % length;
                if pattern[pi] == "?" { pattern[pi] = c; continue; }
                if pattern[pi] !=  c  { continue length; }
            }

            result += length;
            continue barcode;
        }

        result += barcode.count;
    }

    return result;
}