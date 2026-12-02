import gleam/dict.{type Dict}
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

const length = 6

pub type Position {
  R
  O
  Y
  G
  B
  V
}

fn position_to_index(p: Position) {
  case p {
    R -> 0
    O -> 1
    Y -> 2
    G -> 3
    B -> 4
    V -> 5
  }
}

fn distance_to_next(current: Position, destination: Position) {
  let current = position_to_index(current)
  let destination = position_to_index(destination)

  case current, destination {
    _, _ if current >= destination -> destination - current + length
    _, _ -> destination - current
  }
}

fn sequence_distance(program: List(Position)) {
  list.fold(program, #(0, R), fn(start, dest) {
    #(start.0 + distance_to_next(start.1, dest), dest)
  }).0
}

pub fn parse(input: String) -> List(Position) {
  input
  |> string.to_graphemes()
  |> list.map(fn(char) {
    case char {
      "r" -> R
      "o" -> O
      "y" -> Y
      "g" -> G
      "b" -> B
      "v" -> V
      _ -> panic as "Invalid character"
    }
  })
}

pub fn pt_1(input: List(Position)) {
  sequence_distance(input)
}

pub fn pt_2(input: List(Position)) {
  count_positions(input) |> sort |> sequence_distance
}

fn count_positions(input: List(Position)) -> Dict(Position, Int) {
  use acc, element <- list.fold(input, dict.new())
  dict.upsert(acc, element, fn(v) {
    case v {
      Some(v) -> v + 1
      None -> 1
    }
  })
}

fn sort(counts: Dict(Position, Int)) -> List(Position) {
  //Assuming start on R
  list.flatten([
    expand(counts, R),
    expand(counts, V),
    expand(counts, B),
    expand(counts, G),
    expand(counts, Y),
    expand(counts, O),
  ])
}

fn expand(counts: Dict(Position, Int), key: Position) {
  list.repeat(key, result.unwrap(dict.get(counts, key), 0))
}
