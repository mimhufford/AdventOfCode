day11 :: (input: string) -> string, string
{
    program := parse_input(input);
    part1 := forwards(program);
    part2 := forward_ranges(program);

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

forwards :: (program: []Operation) -> s64 {
    acc := 2026;

    for op: program {
        if op.condition == {
            case .NONE;
            case .ACC_GT_Y; if acc <= op.y continue;
            case .ACC_LT_Y; if acc >= op.y continue;
        }

        if op.type == {
            case .X_ADD_ACC; acc = op.x + acc;
            case .X_SUB_ACC; acc = op.x - acc;
        }
    }

    return acc;
}

forward_ranges :: (program: []Operation) -> s64 {
    Range :: struct { lo: s64; hi: s64; count: s64; };

    ranges : [..]Range;
    array_reserve(*ranges, 1024);
    array_add(*ranges, {S64_MIN, S64_MAX, 1});

    clamped_add :: (a: s64, b: s64) -> s64 {
        if b > 0 && a > S64_MAX - b return S64_MAX;
        if b < 0 && a < S64_MIN - b return S64_MIN;
        return a + b;
    }

    range_add :: (r: *Range, v: s64) {
        r.lo = clamped_add(v, r.lo);
        r.hi = clamped_add(v, r.hi);
    }

    clamped_sub :: (a: s64, b: s64) -> s64 {
        if b > 0 && a < S64_MIN + b return S64_MIN;
        if b < 0 && a > S64_MAX + b return S64_MAX;
        return a - b;
    }

    range_sub :: (r: *Range, v: s64) {
        r.lo = clamped_sub(v, r.lo);
        r.hi = clamped_sub(v, r.hi);
        r.lo, r.hi = r.hi, r.lo;
    }

    for op: program {
        for < * range: ranges {
            if op.type == .X_ADD_ACC {
                if #complete op.condition == {
                    case .NONE; {
                        range_add(range, op.x);
                    }
                    case .ACC_GT_Y; {
                        if range.hi <= op.y {
                            // range does not change
                        } else if range.lo > op.y {
                            // entire range changes
                            range_add(range, op.x);
                        } else {
                            // range is both sides of the condition
                            gt_range := range.*;
                            gt_range.lo = op.y + 1;
                            range_add(*gt_range, op.x);
                            array_add(*ranges, gt_range);

                            range.hi = op.y;
                        }
                    }
                    case .ACC_LT_Y; {
                        if range.hi < op.y {
                            // entire range changes
                            range_add(range, op.x);
                        } else if range.lo >= op.y {
                            // range does not change
                        } else {
                            // range is both sides of the condition
                            lt_range := range.*;
                            lt_range.lo = op.y;
                            array_add(*ranges, lt_range);

                            range.hi = op.y - 1;
                            range_add(range, op.x);
                        }
                    }
                }
            } else {
                if #complete op.condition == {
                    case .NONE; {
                        range_sub(range, op.x);
                    }
                    case .ACC_GT_Y; {
                        if range.hi <= op.y {
                            // range does not change
                        } else if range.lo > op.y {
                            // entire range changes
                            range_sub(range, op.x);
                        } else {
                            // range is both sides of the condition
                            gt_range := range.*;
                            gt_range.lo = op.y + 1;
                            range_sub(*gt_range, op.x);
                            array_add(*ranges, gt_range);

                            range.hi = op.y;
                        }
                    }
                    case .ACC_LT_Y; {
                        if range.hi < op.y {
                            // entire range changes
                            range_sub(range, op.x);
                        } else if range.lo >= op.y {
                            // range does not change
                        } else {
                            // range is both sides of the condition
                            lt_range := range.*;
                            lt_range.lo = op.y;
                            array_add(*ranges, lt_range);

                            range.hi = op.y - 1;
                            range_sub(range, op.x);
                        }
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

    for ranges {
        if it.lo > 2026 continue;
        if it.hi < 2026 continue;
        result += it.count;
    }

    return result;
}