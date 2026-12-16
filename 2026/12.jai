day12 :: (input: string) -> string, string
{
    Room :: struct {
        recursive: []string;
        mundane: []string;
    }

    rooms : [256]Room;

    for room_data: split(input, "\n\n\n") {
        room_id := room_data[6];
        for 1..2 skip_to_next_line(*room_data);
        parts := split(room_data, "\n\n");
        rooms[room_id].recursive = split(parts[0], "\n");
        rooms[room_id].mundane   = split(parts[1], "\n");
    }

    part1 := 0;
    part2 := 0;

    return tprint("%", part1), tprint("%", part2);
}