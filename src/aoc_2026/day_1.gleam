import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string

pub fn parse(input: String) -> dict.Dict(Int, Int) {
  let lines = input |> string.split("\n")
  list.fold(lines, [], fn(acc, element) {
    let assert Ok(v) = int.parse(element)
    [v, ..acc]
  })
  |> list.fold(dict.new(), fn(acc, element) {
    use v <- dict.upsert(acc, element)
    case v {
      Some(v) -> v + 1
      None -> 1
    }
  })
}

pub fn pt_1(input: dict.Dict(Int, Int)) {
  let #(#(best, _best_freq), #(second, _second_freq), #(third, _third_freq)) =
    dict.fold(input, #(#(-1, 0), #(-1, 0), #(-1, 0)), fn(acc, key, freq) {
      case acc {
        #(#(-1, _placeholder), _, _) -> #(#(key, freq), acc.1, acc.2)
        #(#(_best, best_freq), _second, _third) if freq >= best_freq -> {
          #(#(key, freq), acc.0, acc.1)
        }

        #(_, #(-1, _placeholder), _) -> #(acc.0, #(key, freq), acc.2)
        #(_best, #(_second, second_freq), _third) if freq >= second_freq -> {
          #(acc.0, #(key, freq), acc.1)
        }

        #(_, _, #(-1, _placeholder)) -> #(acc.0, acc.1, #(key, freq))
        #(_best, _second, #(_third, third_freq)) if freq >= third_freq -> {
          #(acc.0, acc.1, #(key, freq))
        }

        _ -> acc
      }
    })
  best * second * third
}

pub fn pt_2(input: dict.Dict(Int, Int)) {
  let #(#(best, _best_freq), #(second, _second_freq), #(third, _third_freq)) =
    dict.fold(input, #(#(-1, 0), #(-1, 0), #(-1, 0)), fn(acc, key, freq) {
      case acc {
        #(#(-1, _placeholder), _, _) -> #(#(key, freq), acc.1, acc.2)

        #(#(_best, best_freq), _second, _third) if freq < best_freq -> {
          #(#(key, freq), acc.0, acc.1)
        }

        #(_, #(-1, _placeholder), _) -> #(acc.0, #(key, freq), acc.2)

        #(_best, #(_second, second_freq), _third) if freq < second_freq -> {
          #(acc.0, #(key, freq), acc.1)
        }

        #(_, _, #(-1, _placeholder)) -> #(acc.0, acc.1, #(key, freq))

        #(_best, _second, #(_third, third_freq)) if freq < third_freq -> {
          #(acc.0, acc.1, #(key, freq))
        }

        _ -> acc
      }
    })
  best * second * third
}
