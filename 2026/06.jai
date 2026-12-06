day6 :: (input: string) -> string, string
{
    Light :: struct {
        id : s64;
        neighbours : [..]*Light;
        l, r, u, d : *Light;
        x, y: s64;
    }

    lights : [2048]Light;
    for * lights it.id = it_index;

    while input {
        my_id := read_s64(*input);
        advance(*input); 
        while true {
            nb_id := read_s64(*input);
            array_add(*lights[my_id].neighbours, *lights[nb_id]);
            array_add(*lights[nb_id].neighbours, *lights[my_id]);
            if input && input[0] == "," advance(*input);
            else break;
        }
        
    }

    connect :: (l1: *Light, l1_side: **Light, l2: *Light, l2_side: **Light) {
        array_unordered_remove_by_value(*l1.neighbours, l2);
        array_unordered_remove_by_value(*l2.neighbours, l1);
        l1_side.* = l2;
        l2_side.* = l1;
    }

    top_left : *Light;
    size := 1;

    // Manually seed the top left light
    {
        for * lights if it.neighbours.count == 2 { top_left = it; break; }
        
        connect(top_left, *top_left.r, top_left.neighbours[0], *top_left.neighbours[0].l);
        connect(top_left, *top_left.d, top_left.neighbours[0], *top_left.neighbours[0].u);
        top_left.r.x = 1;
        top_left.d.y = 1;
    }

    // Connect top row lights to right, left, and down neighbours
    {
        curr := top_left.r;

        while curr {
            if curr.neighbours.count == 1 {
                connect(curr, *curr.d, curr.neighbours[0], *curr.neighbours[0].u);
                curr.d.y = curr.y + 1;
            } else {
                for < next: curr.neighbours {
                    if next.neighbours.count == 4 {
                        connect(curr, *curr.d, next, *next.u);
                        curr.d.y = curr.y + 1;
                    } else {
                        connect(curr, *curr.r, next, *next.l);
                        curr.r.x = curr.x + 1;
                    }
                    remove next;
                }
            }

            curr = curr.r;
            size += 1;
        }
    }

    // Fill in remaining lights using info from light above
    left := top_left.d;
    while left {
        curr := left;

        while curr {
            if curr.u.r { 
                connect(curr, *curr.r, curr.u.r.d, *curr.u.r.d.l);
                curr.r.x = curr.x + 1;
            }
            if curr.neighbours.count {
                connect(curr, *curr.d, curr.neighbours[0], *curr.neighbours[0].u);
                curr.d.y = curr.y + 1;
            }
            curr = curr.r;
        }

        left = left.d;
    }

    centre := top_left;
    for 1..size/2 centre = centre.r.d;
    part1 := centre.id;

    // The light with ID 1 goes at coordinates 47,30.
    // The light with ID 2 goes at coordinates 29,59.
    // The light with ID 3 goes at coordinates 56,35.

    anchors := s64.[1, 2, 3, 2026];
    part2 : string;

    for flip: 1..2 {
        for anchors lights[it].x *= -1;
        for rotate: 1..4 {
            for anchors {
                lights[it].x, lights[it].y = -lights[it].y, lights[it].x;
            }

            // translate all 4 lights so 1 is in place, then check if 2 and 3 are in place
            dx, dy := 47 - lights[1].x, 30 - lights[1].y;
            for anchors {
                lights[it].x += dx;
                lights[it].y += dy;
            }

            if lights[2].x != 29 continue;
            if lights[2].y != 59 continue;
            if lights[3].x != 56 continue;
            if lights[3].y != 35 continue;

            part2 = tprint("%,%", lights[2026].x, lights[2026].y);
            break flip;
        }
    }

    return tprint("%", part1), tprint("%", part2);
}