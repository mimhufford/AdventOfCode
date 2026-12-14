day7 :: (input: string) -> string, string
{
    Rule :: struct {
        type : enum { AT; OFFSET; BETWEEN; };
        id : s64;
        x, y : s64;
        a_id : s64;
        b_id : s64;
    };

    locations: Table(string, s64);
    rules : [..]Rule;

    intern :: (id: string) -> s64 #expand {
        loc, new := find_or_add(*locations, id);
        if new loc.* = locations.count - 1;
        return loc.*;
    }

    for split(trim_right(input), "\n") {
        id := intern(read_word(*it));
        read_word(*it); // is
    
        if it[0] == {
            case "a"; {
                read_word(*it); // at
                x := read_s64(*it);
                advance(*it); // ,
                y := read_s64(*it);
                array_add(*rules, { type = .AT, id = id, x = x, y = y});
            }
            case "+"; #through;
            case "-"; {
                if it[0] == "+" advance(*it);
                x := read_s64(*it);
                advance(*it); // ,
                if it[0] == "+" advance(*it);
                y := read_s64(*it);
                read_word(*it); // from
                dst := intern(read_word(*it));
                array_add(*rules, { type = .OFFSET, id = id, a_id = dst, x = x, y = y});
            }
            case "b"; {
                read_word(*it); // between
                a := intern(read_word(*it));
                read_word(*it); // and
                b := intern(read_word(*it));
                array_add(*rules, { type = .BETWEEN, id = id, a_id = a, b_id = b});
            }
        }
    }

    // One unknown per location; x and y coordinates are solved independently
    n_cols := locations.count;
    Ax, Ay: [..][]float64;
    bx, by: [..]float64;

    add_row :: (coefs: [] struct {col: s64; v: float64;}, vx: float64, vy: float64) #expand {
        rx := NewArray(n_cols, float64);
        ry := NewArray(n_cols, float64);
        for coefs {
            rx[it.col] += it.v;
            ry[it.col] += it.v;
        }
        array_add(*Ax, rx);
        array_add(*Ay, ry);
        array_add(*bx, vx);
        array_add(*by, vy);
    }

    for rules {
        if it.type == {
            case .AT;       add_row(.[.{it.id, 1}], xx it.x, xx it.y);                       // s = (x, y)
            case .OFFSET;   add_row(.[.{it.id, 1}, .{it.a_id, -1}], xx it.x, xx it.y);       // s - t = (dx, dy)
            case .BETWEEN;  add_row(.[.{it.id, 2}, .{it.a_id, -1}, .{it.b_id, -1}], 0, 0);   // 2s - a - b = 0
        }
    }

    rank_x, sol_x := gauss_elimination(Ax, bx);
    rank_y, sol_y := gauss_elimination(Ay, by);
    assert(rank_x >= 0 && rank_y >= 0);

    s_index := intern("SHOVEL");
    x_index := intern("X");
    part1 := tprint("%,%", (sol_x[s_index] + 0.5).(s64), (sol_y[s_index] + 0.5).(s64));
    part2 := tprint("%,%", (sol_x[x_index] + 0.5).(s64), (sol_y[x_index] + 0.5).(s64));

    return part1, part2;
}

#scope_file

gauss_elimination :: (A: [][]float64, b: []float64, eps: float64 = 0.000000001) -> s64, []float64 {
    n := A.count;
    assert(A.count == b.count);
    m := ifx n then A[0].count else 0;
    for A assert(it.count == m);

    pivot_col := NewArray(n, s64, initialized = false,, temp);

    rank := 0;
    for c: 0..m - 1 {
        if rank == n break;

        // Partial pivoting: pick the row with the largest magnitude
        br := -1;
        best := eps;

        for r: rank..n - 1 {
            v := abs(A[r][c]);
            if v <= best continue;
            best = v;
            br = r;
        }

        if br == -1 continue;

        swap(*A[br], *A[rank]);
        swap(*b[br], *b[rank]);

        // Normalize pivot row
        bv := A[rank][c];
        for bc: c..m - 1 A[rank][bc] /= bv;
        b[rank] /= bv;

        // Eliminate column c from all other rows (reduced row echelon form)
        for r: 0..n - 1 {
            if r == rank continue;
            f := A[r][c];
            if f == 0 continue;
            for bc: c..m - 1 A[r][bc] -= f * A[rank][bc];
            b[r] -= f * b[rank];
        }

        pivot_col[rank] = c;
        rank += 1;
    }

    // Zero rows must have zero rhs, otherwise there is no solution
    for r: rank..n - 1 {
        if abs(b[r]) > eps return -1, .[];
    }

    x := NewArray(m, float64);
    for r: 0..rank - 1 x[pivot_col[r]] = b[r];
    return rank, x;
}