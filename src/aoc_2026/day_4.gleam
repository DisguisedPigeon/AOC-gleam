import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/set
import gleam/string

pub type Bar {
  R
  O
  Y
  G
  B
  V
  Unknown
}

type Search {
  Search(generator: List(Bar), candidates: List(List(Bar)))
}

pub fn pt_1(input: String) {
  input
  |> parse_pt1
  |> list.map(find_barcode)
  |> int.sum
}

fn parse_pt1(input: String) -> List(List(Bar)) {
  string.split(input, "\n")
  |> list.map(fn(input) {
    let assert Ok(line) = string.split(input, "\n") |> list.first()

    string.to_graphemes(line)
    |> list.map(fn(char) {
      case char {
        "r" -> R
        "o" -> O
        "y" -> Y
        "g" -> G
        "b" -> B
        "v" -> V
        "?" -> Unknown
        _ -> panic as "Unknown char"
      }
    })
  })
}

fn find_barcode(input: List(Bar)) -> Int {
  let input_size = list.length(input)
  list.fold_until(input, Search([], []), fn(acc, e) {
    case acc.generator {
      [] ->
        list.Continue({
          let options = case e {
            Unknown -> [R, O, Y, G, B, V]
            _ -> [e]
          }

          let candidates = case acc.candidates {
            [] -> options |> list.map(fn(e) { [e] })
            _ -> {
              list.fold(acc.candidates, [], fn(acc, e) {
                [list.map(options, fn(option) { [option, ..e] }), ..acc]
              })
              |> list.flatten
            }
          }

          let generator =
            list.filter(candidates, fn(candidate) {
              candidate
              |> list.reverse
              |> list.repeat(input_size)
              |> list.flatten
              |> list.take(input_size)
              |> matches(input)
            })
            |> list.first

          case generator {
            Ok(generator) -> Search(generator:, candidates:)
            Error(Nil) -> Search([], candidates:)
          }
        })
      _ -> list.Stop(Search(acc.generator, []))
    }
  }).generator
  |> list.length
}

fn matches(pattern: List(Bar), input: List(Bar)) -> Bool {
  list.map2(pattern, input, fn(e1, e2) {
    case e1, e2 {
      _, _ if e1 == e2 -> True
      Unknown, _ -> True
      _, Unknown -> True
      _, _ -> False
    }
  })
  |> list.all(fn(e) { e })
}

pub fn pt_2(input: String) {
  let positions = parse_pt2([], input, 0)

  solve(positions, positions, dict.new(), 0)
}

fn solve(
  positions: List(#(Int, Bar)),
  orig_positions: List(#(Int, Bar)),
  set_characters: Dict(Int, Bar),
  size: Int,
) -> Int {
  case positions {
    [] -> size
    [#(real, character), ..tl] ->
      case dict.get(set_characters, real % size) {
        Ok(c) if c == character ->
          solve(tl, orig_positions, set_characters, size)
        Ok(_) -> solve(orig_positions, orig_positions, dict.new(), size + 1)
        Error(Nil) ->
          dict.insert(set_characters, real % size, character)
          |> solve(orig_positions, orig_positions, _, size)
      }
  }
}

fn parse_pt2(
  constraints: List(#(Int, Bar)),
  input: String,
  position: Int,
) -> List(#(Int, Bar)) {
  case input {
    "" -> constraints

    "\n" <> rest -> parse_pt2(constraints, rest, position)
    "?" <> rest -> parse_pt2(constraints, rest, position + 1)

    "r" <> rest ->
      [#(position, R), ..constraints] |> parse_pt2(rest, position + 1)
    "o" <> rest ->
      [#(position, O), ..constraints] |> parse_pt2(rest, position + 1)
    "y" <> rest ->
      [#(position, Y), ..constraints] |> parse_pt2(rest, position + 1)
    "g" <> rest ->
      [#(position, R), ..constraints] |> parse_pt2(rest, position + 1)
    "b" <> rest ->
      [#(position, B), ..constraints] |> parse_pt2(rest, position + 1)
    "v" <> rest ->
      [#(position, V), ..constraints] |> parse_pt2(rest, position + 1)
    _ -> panic as "Unknown char"
  }
}
