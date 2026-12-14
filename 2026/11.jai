day11 :: (input: string) -> string, string
{
    program := parse_input(input);
    part1 := forwards(program);
    part2 := backwards(program);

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

// TODO: this would work but there are too many possible values, need to use ranges?
backwards :: (program: []Operation) -> s64 {
    Range :: struct { lo: s64; hi: s64; };

    inputs, outputs : [..]Range;

    array_add(*outputs, {2026, 2026});

    for < op: program {
        // print("STEP: %, considering: %\n", it_index, outputs.count);
        // print("%\n", op);
        // for outputs print(" %\n", it);
        for range: outputs {
            new_range : Range;

            if op.type == {
                case .X_ADD_ACC; new_range = {range.lo - op.x, range.hi - op.x};
                case .X_SUB_ACC; new_range = {op.x - range.lo, op.x - range.hi};
            }

            if op.condition == {
                case .NONE;     array_add(*inputs, new_range);
                case .ACC_LT_Y; array_add(*inputs, {new_range.lo, min(new_range.hi, op.y - 1)});
                                array_add(*inputs, {max(range.lo, op.y), range.hi});
                case .ACC_GT_Y; array_add(*inputs, {max(new_range.lo, op.y + 1), new_range.hi}); 
                                array_add(*inputs, {range.lo, min(range.hi, op.y)});
            }
        }

        array_reset_keeping_memory(*outputs);
        outputs, inputs = inputs, outputs;

        if it_index == 170 break;
    }

    return outputs.count;
}