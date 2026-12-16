day12 :: (input: string) -> string, string
{
    Direction :: enum { LEFT; RIGHT; UP; DOWN; }

    V2 :: struct { x: s32; y: s32; #overlay(x) hash: u64; }

    dir_to_v2 :: (d: Direction) -> V2 {
        if d == .LEFT  return {-1, 0};
        if d == .RIGHT return {+1, 0};
        if d == .UP    return {0, -1};
        if d == .DOWN  return {0, +1};
        return {};
    }

    Room :: struct {
        recursive: []string;
        mundane: []string;
        mundane_costs: [4][4]s64;
    }

    rooms : [256]Room;

    bfs :: (room: *Room, start_side: Direction) {
        size : s32 = room.mundane.count.(s32);
        half : s32 = size / 2;

        queue : Queue(struct {using pos: V2; steps: s64; });
        seen : Table(u64, u8);

        if #complete start_side == {
            case .LEFT;  push_back(*queue, {x = 0,      y = half});
            case .RIGHT; push_back(*queue, {x = size-1, y = half});
            case .UP;    push_back(*queue, {x = half,   y = 0});
            case .DOWN;  push_back(*queue, {x = half,   y = size-1});
        }

        while queue.count {
            curr := pop_front(*queue);
            _, new := find_or_add(*seen, curr.hash);
            if !new continue;

            if curr.x == 0      && curr.y == half   room.mundane_costs[start_side][Direction.LEFT]  = curr.steps;
            if curr.x == size-1 && curr.y == half   room.mundane_costs[start_side][Direction.RIGHT] = curr.steps;
            if curr.x == half   && curr.y == 0      room.mundane_costs[start_side][Direction.UP]    = curr.steps;
            if curr.x == half   && curr.y == size-1 room.mundane_costs[start_side][Direction.DOWN]  = curr.steps;

            for V2.[{-1, 0}, {1, 0}, {0, -1}, {0, 1}] {
                x, y := curr.x + it.x, curr.y + it.y;
                if x < 0 || x >= size continue;
                if y < 0 || y >= size continue;
                if room.mundane[y][x] == "." push_back(*queue, {x = x, y = y, steps = curr.steps + 1});
            }
        }
    }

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
        for enum_values_as_enum(Direction) bfs(room, it);
    }

    part1 := 0;
    part2 := 0;

    return tprint("%", part1), tprint("%", part2);
}