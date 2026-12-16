day12 :: (input: string) -> string, string
{
    Room :: struct {
        recursive: []string;
        mundane: []string;
    }

    rooms : [256]Room;

    for room_data: split(trim_right(input), "\n\n\n") {
        room_id := room_data[6];
        for 1..2 skip_to_next_line(*room_data);
        parts := split(room_data, "\n\n");
        room := *rooms[room_id];
        room.recursive = split(parts[0], "\n");
        room.mundane   = split(parts[1], "\n");
        width := room.mundane[0].count;
        height := room.mundane.count;
        assert(width == height);
        size := width;
        half := size / 2;
        assert(room.mundane[    0 ][half] == ".");
        assert(room.mundane[half][    0 ] == ".");
        assert(room.mundane[size-1][half] == ".");
        assert(room.mundane[half][size-1] == ".");
    }

    part1 := 0;
    part2 := 0;

    return tprint("%", part1), tprint("%", part2);
}