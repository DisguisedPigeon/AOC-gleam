import gleam/dict
import gleam/int
import gleam/list
import gleam/string

pub type Parameters {
  Parameters(seed: String, start: Int, length: Int)
}

pub fn parse(input: String) -> Parameters {
  let assert [Ok(#(_, seed)), Ok(#(_, start)), Ok(#(_, length))] =
    input
    |> string.split("\n")
    |> list.map(string.split_once(_, ":"))

  let seed = string.drop_start(seed, 1)
  let assert Ok(start) = string.drop_start(start, 1) |> int.parse
  let assert Ok(length) = string.drop_start(length, 1) |> int.parse

  Parameters(seed:, start:, length:)
}

pub fn pt_1(input: Parameters) {
  let generated = generate(input.seed, input.start + input.length, 1)
  let temp = generated |> string.drop_start(input.start - 1)
  let len = string.length(temp)
  temp |> string.drop_end(len - input.length)
}

fn generate(seed, length, step) -> String {
  case string.length(seed) > length {
    False -> generate(update(seed, step), length, step + 1)
    True -> seed
  }
}

fn update(seed: String, step: Int) -> String {
  let from = seed |> string.drop_start(step - 1)
  let from_length = string.length(from)
  let to = from |> string.drop_end(from_length - step)
  seed <> string.reverse(to)
}


//Stolen from gleam discord
pub fn pt_2(input: Parameters) {
  let Parameters(seed:, start:, length:) = input
  let input = Parameters(seed:, start: start + 100_000_000_000_000, length:)
  let characters =
    string.to_utf_codepoints(input.seed)
    |> list.index_fold(dict.new(), fn(acc, c, i) {
      dict.insert(acc, i + 1, string.from_utf_codepoints([c]))
    })
  let size = dict.size(characters)
  int.range(input.start, input.start + input.length, "", fn(password, position) {
    let assert Ok(char) = dict.get(characters, seed_position(position, size))
    password <> char
  })
}

fn seed_position(position: Int, seed_length: Int) -> Int {
  case position <= seed_length {
    True -> position
    False -> {
      let distance = position - seed_length
      let k = { int_square_root(8 * distance - 7) + 1 } / 2
      seed_position(k + k * { k + 1 } / 2 - distance, seed_length)
    }
  }
}

fn int_square_root(n: Int) -> Int {
  do_int_square_root(n, n)
}

fn do_int_square_root(n: Int, x: Int) -> Int {
  case { x + n / x } / 2 {
    y if y >= x -> x
    y -> do_int_square_root(n, y)
  }
}
