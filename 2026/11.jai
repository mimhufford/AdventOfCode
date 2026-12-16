day11 :: (input: string) -> string, string
{
    program := parse_input(input);
    part1, _ := run(program, 2026, 2026, S64_MIN, S64_MAX);
    _, part2 := run(program, S64_MIN, S64_MAX, 2026, 2026);

    return tprint("%", part1), tprint("%", part2);
}

#scope_file

Operation :: struct {
    type : enum u8 { X_ADD_ACC; X_SUB_ACC; };
    condition : enum u8 { NONE; ACC_GT_Y; ACC_LT_Y; };
    x, y : s64;
}

parse_input :: (input: string) -> []Operation {
    program : [..]Operation;

    for split(trim_right(input), "\n") {
        op := array_add(*program);
        advance(*it, 6);

        if it[0] == "a" {
            op.type = .X_ADD_ACC;
            advance(*it, 6);
            op.x = read_s64(*it);
        } else {
            op.type = .X_SUB_ACC;
            op.x = read_s64(*it);
            advance(*it, 5);
            if it advance(*it);
        }

        if it {
            advance(*it, 7);
            op.condition = ifx read_word(*it) == "<" then .ACC_LT_Y else .ACC_GT_Y;
            op.y = read_s64(*it);
        }
    }

    return program;
}

run :: (program: []Operation, start_lo: s64, start_hi: s64, end_lo: s64, end_hi: s64) -> s64, s64 {
    Range :: struct { lo: s64; hi: s64; count: s64; };

    ranges : [..]Range;
    array_reserve(*ranges, 1024);
    array_add(*ranges, {start_lo, start_hi, 1});

    clamped_add :: (a: s64, b: s64) -> s64 {
        if b > 0 && a > S64_MAX - b return S64_MAX;
        if b < 0 && a < S64_MIN - b return S64_MIN;
        return a + b;
    }

    clamped_sub :: (a: s64, b: s64) -> s64 {
        if b > 0 && a < S64_MIN + b return S64_MIN;
        if b < 0 && a > S64_MAX + b return S64_MAX;
        return a - b;
    }

    apply_operation_to_range :: (r: *Range, op: Operation) {
        if op.type == .X_ADD_ACC {
            r.lo = clamped_add(op.x, r.lo);
            r.hi = clamped_add(op.x, r.hi);
        } else {
            r.lo = clamped_sub(op.x, r.lo);
            r.hi = clamped_sub(op.x, r.hi);
            r.lo, r.hi = r.hi, r.lo;
        }
    }

    for op: program {
        for < * range: ranges {
            if #complete op.condition == {
                case .NONE; {
                    apply_operation_to_range(range, op);
                }
                case .ACC_GT_Y; {
                    if range.lo > op.y { // entire range changes
                        apply_operation_to_range(range, op);
                    } else if range.hi > op.y { // range is both sides of the condition
                        gt_range := range.*;
                        gt_range.lo = op.y + 1;
                        apply_operation_to_range(*gt_range, op);
                        array_add(*ranges, gt_range);

                        range.hi = op.y;
                    }
                }
                case .ACC_LT_Y; {
                    if range.hi < op.y { // entire range changes
                        apply_operation_to_range(range, op);
                    } else if range.lo < op.y { // range is both sides of the condition
                        lt_range := range.*;
                        lt_range.lo = op.y;
                        array_add(*ranges, lt_range);

                        range.hi = op.y - 1;
                        apply_operation_to_range(range, op);
                    }
                }
            }
        }

        // Sort and merge ranges
        compare_ranges :: (a: Range, b: Range) -> s64 {
            if a.lo < b.lo return -1;
            if a.lo > b.lo return +1;
            if a.hi < b.hi return -1;
            if a.hi > b.hi return +1;
            return 0;
        }

        quick_sort(ranges, compare_ranges);

        write := 0;

        for read: 0..ranges.count-1 {
            if write > 0 && ranges[write - 1].lo == ranges[read].lo && ranges[write - 1].hi == ranges[read].hi {
                ranges[write - 1].count += ranges[read].count;
            } else {
                ranges[write] = ranges[read];
                write += 1;
            }
        }

        ranges.count = write;
    }

    result := 0;
    for ranges if it.lo <= end_lo && it.hi >= end_hi result += it.count;
    return ranges[0].lo, result;
}