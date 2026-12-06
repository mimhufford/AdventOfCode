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

    for lights {
        if it.neighbours.count == 2 print("%\n", it);
    }

    part1, part2 := 0;
    return tprint("%", part1), tprint("%", part2);
}

#scope_file

Light :: struct {
    neighbours : [..]*Light;
    l, r, u, d : *Light;
    visited := false;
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