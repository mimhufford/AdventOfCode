day5 :: (input: string) -> string, string
{
    buttons := parse_buttons(input);
    part1, part2 := button_bash(buttons);

    return tprint("%", part1), tprint("%", part2);
}

#scope_file

Button :: struct {
    type : enum { APPEND; MULTIPLY; DIVIDE; BACKSPACE; OCTAL; REPLACE; };
    x, y : s64;
}

button_bash :: (buttons: []Button) -> s64, s64 {
    seen : [10000]bool;
    part1, part2 : s64;
    queue : Queue(struct { value: s64; presses: s64; });
    push_back(*queue, {0, 0});

    while queue.count {
        curr := pop_front(*queue);
        if seen[curr.value] continue;
        seen[curr.value] = true;
        part1 += ifx curr.presses <= 3 then curr.value; 
        part2 += curr.value;

        for buttons {
            new_value := press_button(it, curr.value);
            if new_value > 9999 continue;
            push_back(*queue, {new_value, curr.presses + 1});
        }
    }

    return part1, part2;
}

press_button :: (b: Button, value: s64) -> s64 {
    if #complete b.type == {
        case .APPEND;     return 10 * value + b.x;
        case .MULTIPLY;   return value * b.x;
        case .DIVIDE;     return value / b.x;
        case .BACKSPACE;  return value / 10;
        case .OCTAL;      return octal(value);
        case .REPLACE;    return replace(value, b.x, b.y);
    }
}

octal :: (value: s64) -> s64 {
    octal, place := 0, 1;

    while value > 0 {
        octal += (value % 8) * place;
        value /= 8;
        place *= 10;
    }

    return octal;
}

replace :: (value: s64, a: s64, b: s64) -> s64 {
    if value == 0 return ifx a == 0 then b;
    
    result, place := 0, 1;

    while value > 0 {
        digit := value % 10;
        digit = ifx digit == a then b else digit;
        result += digit * place;
        value /= 10;
        place *= 10;
    }

    return result;
}

parse_buttons :: (input: string) -> []Button {
    buttons : [..]Button;

    while input {
        advance(*input);
        b := array_add(*buttons);

        if input[0] == {
            case "/"; {
                advance(*input); 
                b.type = .DIVIDE;
                b.x = read_s64(*input);
                advance(*input, 2);
            }
            case "*"; {
                advance(*input); 
                b.type = .MULTIPLY;
                b.x = read_s64(*input);
                advance(*input, 2);
            }
            case "b"; {
                advance(*input); 
                b.type = .BACKSPACE;
                advance(*input, 5);
            }
            case "o"; {
                advance(*input); 
                b.type = .OCTAL;
                advance(*input, 4);
            }
            case; {
                b.x = read_s64(*input);
                if input[0] == "-" {
                    advance(*input, 2);
                    b.y = read_s64(*input);
                    b.type = .REPLACE;
                } else {
                    b.type = .APPEND;
                }
                advance(*input, 2);
            }
        }
    }

    return buttons;
}