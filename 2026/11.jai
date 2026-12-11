day11 :: (input: string) -> string, string
{
    acc := 2026;
    
    for split(trim_right(input), "\n") {
        advance(*it, 6);

        potential_new_acc := acc;

        if it[0] == "a" {
            advance(*it, 6);
            amount := read_s64(*it);
            potential_new_acc = amount + acc;
        } else {
            amount := read_s64(*it);
            potential_new_acc = amount - acc;
            advance(*it, 5);
            if it advance(*it);
        }

        perform := true;

        if it {
            advance(*it, 7);
            op := read_word(*it);
            amount := read_s64(*it);
            perform = ifx op == "<" then acc < amount else acc > amount;
        }

        if perform acc = potential_new_acc;
    }
    
    part1 := acc;
    part2 := 0;

    return tprint("%", part1), tprint("%", part2);
}