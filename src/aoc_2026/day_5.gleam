import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

pub type Instruction {
  Value(n: Int)
  Multiply(n: Int)
  Divide(n: Int)
  Replace(n: Int, by: Int)
  Octal
  BackSpace
}

pub fn parse(input: String) -> Set(Instruction) {
  do_parse(input, set.new())
}

fn do_parse(input: String, data: Set(Instruction)) -> Set(Instruction) {
  case input {
    "" -> data
    " " <> rest -> do_parse(rest, data)
    "[" <> rest -> {
      let #(instruction, rest) = parse_button(rest)
      do_parse(rest, set.insert(data, instruction))
    }
    rest ->
      panic as { "Unexpected character. Failed when data was:\n\t" <> rest }
  }
}

fn parse_button(input: String) -> #(Instruction, String) {
  case input {
    "oct]" <> rest -> #(Octal, rest)
    "bksp]" <> rest -> #(BackSpace, rest)

    "*" <> rest -> {
      let assert #(Value(n:), rest) = parse_button(rest)
        as "failed parsing number after *"
      #(Multiply(n:), rest)
    }

    "/" <> rest -> {
      let assert #(Value(n:), rest) = parse_button(rest)
        as "failed parsing number after *"
      #(Divide(n:), rest)
    }

    "0" as n <> rest
    | "1" as n <> rest
    | "2" as n <> rest
    | "3" as n <> rest
    | "4" as n <> rest
    | "5" as n <> rest
    | "6" as n <> rest
    | "7" as n <> rest
    | "8" as n <> rest
    | "9" as n <> rest -> {
      let assert Ok(n) = int.parse(n)
      case rest {
        "->" <> rest -> {
          let assert #(Value(by), rest) = parse_button(rest)
          #(Replace(n, by:), rest)
        }
        "]" <> rest -> #(Value(n), rest)
        _ -> panic as { "Error while parsing. Expected number, got " <> rest }
      }
    }
    _ ->
      panic as { "Error while parsing. Expected parsing button, got " <> input }
  }
}

pub fn pt_1(input: Set(Instruction)) {
  let input = set.to_list(input)
  // All combinations of 3 elements
  {
    use e1 <- list.flat_map(input)
    use e2 <- list.flat_map(input)
    use e3 <- list.map(input)
    [e1, e2, e3]
  }
  |> list.map(run(_, 0))
  |> set.from_list
  |> set.to_list
  |> int.sum
}

pub fn pt_2(input: Set(Instruction)) {
  map_possibilities(input)
  |> set.to_list
  |> int.sum
}

fn run(instructions: List(Instruction), acc: Int) -> Int {
  case instructions {
    [] -> acc
    [i, ..rest] -> {
      run(rest, run_instruction(i, acc))
    }
  }
}

fn run_instruction(i: Instruction, acc: Int) {
  case i {
    Value(n:) -> acc * 10 + n
    Multiply(n:) -> acc * n
    Divide(n:) -> acc / n
    Replace(n:, by:) -> {
      let assert Ok(v) =
        int.to_string(acc)
        |> string.replace(int.to_string(n), int.to_string(by))
        |> int.parse
      v
    }
    Octal -> {
      let assert Ok(n) = int.to_base_string(acc, 8)
      let assert Ok(n) = int.parse(n)
      n
    }
    BackSpace ->
      case
        int.to_string(acc)
        |> string.drop_end(1)
        |> int.parse
      {
        Ok(n) -> n
        Error(Nil) -> 0
      }
  }
}

fn map_possibilities(buttons: Set(Instruction)) -> Set(Int) {
  let buttons = set.to_list(buttons)
  do_possibilities(buttons, buttons, set.new(), 0)
}

fn do_possibilities(
  instructions: List(Instruction),
  original: List(Instruction),
  memo: Set(Int),
  current_value: Int,
) -> Set(Int) {
  // This is a mess, sorry to whoever tries reading this
  case instructions {
    [] -> memo
    [instruction, ..remaining] ->
      case run_instruction_v2(instruction, current_value) {
        Ok(new) ->
          case set.contains(memo, new) {
            True -> do_possibilities(remaining, original, memo, current_value)
            False ->
              do_possibilities(original, original, set.insert(memo, new), new)
              |> do_possibilities(remaining, original, _, current_value)
          }
        Error(Nil) -> do_possibilities(remaining, original, memo, current_value)
      }
  }
}

fn run_instruction_v2(
  instruction: Instruction,
  old_value: Int,
) -> Result(Int, Nil) {
  let new_value = case instruction {
    Value(n:) -> old_value * 10 + n
    Multiply(n:) -> old_value * n
    Divide(n:) -> old_value / n
    Replace(n:, by:) -> {
      let assert Ok(new_value) =
        int.to_string(old_value)
        |> string.replace(int.to_string(n), int.to_string(by))
        |> int.parse
      new_value
    }
    Octal -> {
      let assert Ok(new_value) = int.to_base_string(old_value, 8)
      let assert Ok(new_value) = int.parse(new_value)
      new_value
    }
    BackSpace ->
      case
        int.to_string(old_value)
        |> string.drop_end(1)
        |> int.parse
      {
        Ok(new_value) -> new_value
        Error(Nil) -> 0
      }
  }

  let new_length = int.to_string(new_value) |> string.length
  case new_length <= 4 {
    True -> Ok(new_value)
    False -> Error(Nil)
  }
}
