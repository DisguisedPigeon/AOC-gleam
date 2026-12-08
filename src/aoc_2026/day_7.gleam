import gleam/bit_array
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/set.{type Set}
import gleam/string

pub type PointDescription {
  PointDescription(name: String, location: Location)
}

pub type Location {
  At(x: Int, y: Int)
  From(dx: Int, dy: Int, name: String)
  Between(ref1: String, ref2: String)
}

pub fn pt_1(input: String) -> #(Int, Int) {
  parse_pt1(input)
  |> solve_coordinates("SHOVEL", _)
}

fn solve_coordinates(point: String, coords: List(PointDescription)) {
  let point = case list.find(coords, fn(p) { p.name == point }) {
    Ok(s) -> s
    Error(_) -> panic as { point <> " is not in point set" }
  }

  case point {
    PointDescription(name: _, location: At(x:, y:)) -> #(x, y)
    PointDescription(name: _, location: From(dx:, dy:, name:)) -> {
      let #(x, y) = solve_coordinates(name, coords)
      #(x + dx, y + dy)
    }
    PointDescription(name: _, location: Between(ref1:, ref2:)) -> {
      let #(x1, y1) = solve_coordinates(ref1, coords)
      let #(x2, y2) = solve_coordinates(ref2, coords)
      #({ x1 + x2 } / 2, { y1 + y2 } / 2)
    }
  }
}

//Stolen from the gleam discord
pub fn pt_2(input: String) -> Nil {
  let input = parse_pt2(input, dict.new())

  let location = fn(name) {
    let hex = name |> bit_array.from_string |> bit_array.base16_encode
    let assert Ok(id) = int.base_parse("1" <> hex, 16)
    "(location " <> int.to_string(id) <> ")"
  }
  let point = fn(coords: #(Int, Int)) {
    "(point "
    <> int.to_string(coords.0)
    <> " "
    <> int.to_string(coords.1)
    <> ")"
  }
  let assertions =
    input
    |> dict.to_list()
    |> list.flat_map(fn(entry) {
      let target = location(entry.0)
      list.map(entry.1, fn(instruction) {
        let #(left, right) = case instruction {
          At(x, y) -> #(target, point(#(x, y)))
          From(dx, dy, from) -> #(
            target,
            "(add " <> location(from) <> " " <> point(#(dx, dy)) <> ")",
          )
          Between(start, end) -> #(
            "(add " <> target <> " " <> target <> ")",
            "(add " <> location(start) <> " " <> location(end) <> ")",
          )
        }
        "(assert (= " <> left <> " " <> right <> "))"
      })
    })
  string.join(
    [
      "(declare-datatype Point ((point (px Real) (py Real))))",
      "(declare-fun x (Int) Real)",
      "(declare-fun y (Int) Real)",
      "(define-fun location ((id Int)) Point (point (x id) (y id)))",
      "(define-fun add ((a Point) (b Point)) Point",
      "  (point (+ (px a) (px b)) (+ (py a) (py b))))",
      string.join(assertions, "\n"),
      "(check-sat)",
      "(eval " <> location("X") <> ")",
    ],
    "\n",
  )
  |> io.println
}

fn parse_pt2(
  input: String,
  dict: Dict(String, List(Location)),
) -> Dict(String, List(Location)) {
  use <- bool.guard(when: input == "", return: dict)
  let #(name, rest) = skip_whitespace(input) |> parse_name("")
  let #(location, rest) = skip_whitespace(rest) |> parse_location

  dict.upsert(dict, name, fn(v) {
    case v {
      option.Some(v) -> [location, ..v]
      option.None -> [location]
    }
  })
  |> parse_pt2(rest, _)
}

pub fn parse_pt1(input: String) -> List(PointDescription) {
  do_parse(input, set.new()) |> set.to_list
}

fn do_parse(
  input: String,
  set: Set(PointDescription),
) -> Set(PointDescription) {
  use <- bool.guard(when: input == "", return: set)
  let #(name, rest) = skip_whitespace(input) |> parse_name("")
  let #(location, rest) = skip_whitespace(rest) |> parse_location

  PointDescription(name:, location:)
  |> set.insert(set, _)
  |> do_parse(rest, _)
}

fn parse_name(input: String, acc: String) -> #(String, String) {
  case input {
    "A" as c <> rest
    | "B" as c <> rest
    | "C" as c <> rest
    | "D" as c <> rest
    | "E" as c <> rest
    | "F" as c <> rest
    | "G" as c <> rest
    | "H" as c <> rest
    | "I" as c <> rest
    | "J" as c <> rest
    | "K" as c <> rest
    | "L" as c <> rest
    | "M" as c <> rest
    | "N" as c <> rest
    | "O" as c <> rest
    | "P" as c <> rest
    | "Q" as c <> rest
    | "R" as c <> rest
    | "S" as c <> rest
    | "T" as c <> rest
    | "U" as c <> rest
    | "V" as c <> rest
    | "W" as c <> rest
    | "X" as c <> rest
    | "Y" as c <> rest
    | "Z" as c <> rest -> parse_name(rest, acc <> c)
    _ -> #(acc, input)
  }
}

fn parse_natural(input, acc) -> #(Int, String) {
  case input {
    "0" as n <> rest
    | "1" as n <> rest
    | "2" as n <> rest
    | "3" as n <> rest
    | "4" as n <> rest
    | "5" as n <> rest
    | "6" as n <> rest
    | "7" as n <> rest
    | "8" as n <> rest
    | "9" as n <> rest -> parse_natural(rest, acc <> n)
    _ -> {
      let assert Ok(n) = acc |> int.parse
      #(n, input)
    }
  }
}

fn parse_location(input: String) -> #(Location, String) {
  case input {
    "is at" <> rest -> {
      let #(x, rest) = skip_whitespace(rest) |> parse_natural("")
      let #(y, rest) = skip_string(rest, ",") |> parse_natural("")
      #(At(x:, y:), rest)
    }
    "is between" <> rest -> {
      let #(ref1, rest) = skip_whitespace(rest) |> parse_name("")
      let #(ref2, rest) =
        skip_whitespace(rest)
        |> skip_string("and")
        |> skip_whitespace
        |> parse_name("")

      #(Between(ref1:, ref2:), rest)
    }
    "is" <> rest -> {
      let #(dx, rest) = skip_whitespace(rest) |> parse_integer
      let #(dy, rest) = skip_string(rest, ",") |> parse_integer

      let #(name, rest) =
        skip_whitespace(rest)
        |> skip_string("from")
        |> skip_whitespace
        |> parse_name("")

      #(From(dx:, dy:, name:), rest)
    }
    s -> panic as { "expected location, got\n\t" <> s }
  }
}

fn parse_integer(input: String) -> #(Int, String) {
  let #(sign, rest) = parse_sign(input)
  let #(int, rest) = parse_natural(rest, "")
  let int = case sign {
    True -> int
    False -> -int
  }

  #(int, rest)
}

fn parse_sign(rest: String) -> #(Bool, String) {
  case rest {
    "-" <> rest -> #(False, rest)
    "+" <> rest -> #(True, rest)
    _ -> panic as "expected sign"
  }
}

fn skip_whitespace(input: String) -> String {
  case input {
    " " <> rest | "\n" <> rest | "\t" <> rest -> skip_whitespace(rest)
    _ -> input
  }
}

fn skip_string(input: String, str: String) -> String {
  case input |> string.starts_with(str) {
    True -> input |> string.remove_prefix(str)
    False -> panic as { "input did not start with " <> str }
  }
}

