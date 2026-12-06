day6 :: (input: string) -> string, string
{
    lights : [2048]Light;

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

    // Manually seed the top left light
    {
        for * lights if it.neighbours.count == 2 { top_left = it; break; }
        
        connect(top_left, *top_left.r, top_left.neighbours[0], *top_left.neighbours[0].l);
        connect(top_left, *top_left.d, top_left.neighbours[0], *top_left.neighbours[0].u);
    }

    // Connect top row lights to right, left, and down neighbours
    {
        curr := top_left.r;

        while curr {
            if curr.neighbours.count == 1 {
                connect(curr, *curr.d, curr.neighbours[0], *curr.neighbours[0].u);
            } else {
                for < next: curr.neighbours {
                    if next.neighbours.count == 4 connect(curr, *curr.d, next, *next.u);
                    else                          connect(curr, *curr.r, next, *next.l);
                    remove next;
                }
            }

            curr = curr.r;
        }
    }

    left := top_left.d;
    // Fill in remaining lights using info from light above
    while left {
        curr := left;

        while true {
            if curr.u.r == null break;
            connect(curr, *curr.r, curr.u.r.d, *curr.u.r.d.l);
            if curr.neighbours.count {
                connect(curr, *curr.d, curr.neighbours[0], *curr.neighbours[0].u);
            }
            curr = curr.r;
        }

        left = left.d;
    }


    part1, part2 := 0;
    return tprint("%", part1), tprint("%", part2);
}

#scope_file

Light :: struct {
    neighbours : [..]*Light;
    l, r, u, d : *Light;
}

/*

4--9--2--a--q
|  |  |  |  |
1--6--5--b--w
|  |  |  |  |
3--8--7--c--e
|  |  |  |  |
d--e--f--g--r
|  |  |  |  |
y--u--i--o--p

*/