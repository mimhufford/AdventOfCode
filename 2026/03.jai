day3 :: (input: string) -> string, string
{
    map := split(trim_right(input), "\n");
    width := map[0].count;
    height := map.count;

    Point :: struct {
        x, y: s32;
        #overlay(x) p: s64;
    }

    points : [..]Point;

    for y: 0..height-1 {
        for x: 0..width-1 {
            if map[y][x] != "#" continue;
            array_add(*points, Point.{ x = x.(s32), y = y.(s32)});
        }
    }

    part1, part2 := 0;

    for ai: 0..points.count-1 {
        for bi: ai+1..points.count-1 {
            a, b := points[ai], points[bi];

            if a.x >= b.x continue;

            dx, dy := b.x - a.x, b.y - a.y;

            c := Point.{x = b.x - dy, y = b.y + dx};
            if c.y >= height continue;

            d := Point.{x = a.x - dy, y = a.y + dx};
            if d.x < 0 continue;

            if map[c.y][c.x] != "#" continue;
            if map[d.y][d.x] != "#" continue;

            part1 += ifx a.y == b.y then 1;
            part2 += 1;
        }
    }

    return tprint("%", part1), tprint("%", part2);
}