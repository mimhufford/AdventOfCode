day7 :: (input: string) -> string, string
{
    locations: Table(string, s64);

    intern :: (id: string) -> s64 #expand {
        loc, new := find_or_add(*locations, id);
        if new loc.* = locations.count - 1;
        return loc.*;
    }

    At :: struct {
        id : s64;
        x : s64;
        y : s64;
    };

    From :: struct {
        id : s64;
        t : s64;
        dx : s64;
        dy : s64;
    };

    Between :: struct {
        id : s64;
        a : s64;
        b : s64;
    };

    ats : [..]At;
    froms : [..]From;
    betweens : [..]Between;

    for split(trim_right(input), "\n") {
        id := read_word(*it);
        read_word(*it); // is
    
        if it[0] == {
            case "a"; {
                read_word(*it); // at
                x := read_s64(*it);
                advance(*it); // ,
                y := read_s64(*it);
                array_add(*ats, {intern(id), x, y});
            }
            case "+"; #through;
            case "-"; {
                if it[0] == "+" advance(*it);
                x := read_s64(*it);
                advance(*it); // ,
                if it[0] == "+" advance(*it);
                y := read_s64(*it);
                read_word(*it); // from
                dst := read_word(*it);
                array_add(*froms, {intern(id), intern(dst), x, y});
            }
            case "b"; {
                read_word(*it); // between
                a := read_word(*it);
                read_word(*it); // and
                b := read_word(*it);
                array_add(*betweens, {intern(id), intern(a), intern(b)});
            }
        }
    }

    // One unknown per location; x and y coordinates are solved independently.
    n_cols := locations.count;
    Ax: [..][]float64;
    Ay: [..][]float64;
    bx: [..]float64;
    by: [..]float64;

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

    // s = (x, y)
    for ats add_row(.[.{it.id, 1}], xx it.x, xx it.y);
    // s - t = (dx, dy)
    for froms add_row(.[.{it.id, 1}, .{it.t, -1}], xx it.dx, xx it.dy);
    // 2s - a - b = 0
    for betweens add_row(.[.{it.id, 2}, .{it.a, -1}, .{it.b, -1}], 0, 0);

    rank_x, sol_x := gauss_elimination(Ax, bx);
    rank_y, sol_y := gauss_elimination(Ay, by);
    assert(rank_x >= 0 && rank_y >= 0);

    s_index := intern("SHOVEL");
    x_index := intern("X");
    part1 := tprint("%,%", (sol_x[s_index] + 0.5).(s64), (sol_y[s_index] + 0.5).(s64));
    part2 := tprint("%,%", (sol_x[x_index] + 0.5).(s64), (sol_y[x_index] + 0.5).(s64));

    return part1, part2;
}

gauss_elimination :: (A: [][]float64, b: []float64, eps: float64 = 0.000000001) -> s64, []float64 {
    n := A.count;
    assert(A.count == b.count);
    m := ifx n then A[0].count else 0;
    for A assert(it.count == m);

    pivot_col := NewArray(n, s64, initialize = false,, temp);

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