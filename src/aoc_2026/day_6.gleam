import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn parse(input: String) -> Dict(Int, Set(Int)) {
  string.split(input, "\n")
  |> list.map(string.split_once(_, "-"))
  |> list.flat_map(fn(e) {
    case e {
      Ok(#(origin, destinations)) -> {
        let assert Ok(origin) = int.parse(origin)

        let assert Ok(destinations) =
          string.split(destinations, ",")
          |> list.map(int.parse)
          |> result.all

        list.map(destinations, fn(destination) {
          #(destination, set.from_list([origin]))
        })
        |> list.prepend(#(origin, set.from_list(destinations)))
      }
      Error(_) -> panic as "Error splitting, no - found in some line"
    }
  })
  |> list.fold(dict.new(), fn(acc, e) {
    let #(origin, destination) = e

    use saved_destinations <- dict.upsert(acc, origin)
    case saved_destinations {
      option.None -> destination
      option.Some(saved_destinations) ->
        set.union(destination, saved_destinations)
    }
  })
}

pub fn pt_1(input: Dict(Int, Set(Int))) {
  let edge =
    dict.fold(input, set.new(), fn(acc, k, v) {
      case set.size(v) != 4 {
        True -> set.insert(acc, k)
        False -> acc
      }
    })

  center(edge, input)
}

fn center(edge: Set(Int), unions: Dict(Int, Set(Int))) {
  let #(unions, edge) =
    set.fold(edge, #(unions, set.new()), fn(acc, origin) {
      let #(unions, edge) = acc
      let assert Ok(destinations) = dict.get(unions, origin)
      let unions = dict.drop(unions, [origin])
      let edge = set.union(edge, destinations)

      #(unions, edge)
    })

  case dict.size(unions) {
    1 -> dict.fold(unions, -1, fn(_, k, _) { k })
    _ -> {
      let edge = set.filter(edge, dict.has_key(unions, _))
      center(edge, unions)
    }
  }
}

fn find_distances(
  connections: Dict(Int, Set(Int)),
  frontier: Set(Int),
  distances: Dict(Int, Int),
  distance: Int,
) -> Dict(Int, Int) {
  case set.size(frontier) {
    0 -> distances
    _ -> {
      let #(distances, next_ring) =
        set.fold(frontier, #(distances, set.new()), fn(acc, id) {
          let #(distances, next_ring) = acc
          let assert Ok(neighbors) = dict.get(connections, id)
          #(
            dict.insert(distances, id, distance),
            set.union(next_ring, neighbors),
          )
        })
      let next_ring =
        set.filter(next_ring, fn(id) { !dict.has_key(distances, id) })
      find_distances(connections, next_ring, distances, distance + 1)
    }
  }
}

pub fn pt_2(connections: Dict(Int, Set(Int))) -> String {
  // find the 4 corners and the perimeter
  let #(corners, edge_count) =
    dict.fold(connections, #(set.new(), 0), fn(acc, id, neighbors) {
      let #(corners, edge_count) = acc
      case set.size(neighbors) {
        2 -> #(set.insert(corners, id), edge_count + 1)
        3 -> #(corners, edge_count + 1)
        _ -> acc
      }
    })

  // find the size of a side
  let side_length = edge_count / 4

  // set the known values for the example and the main problem
  let #(target, anchor_one, anchor_two, anchor_three) = case side_length {
    2 -> #(7, #(11, 20), #(10, 22), #(12, 20))
    _ -> #(2026, #(47, 30), #(29, 59), #(56, 35))
  }

  let assert [first_corner, ..other_corners] = set.to_list(corners)
    as "expected corners in the grid"

  // Find all distances from corner 1
  let distances_from_first_corner =
    find_distances(connections, set.from_list([first_corner]), dict.new(), 0)

  // Find second corner (must be side_length away from first)
  let assert Ok(second_corner) =
    list.find(other_corners, fn(id) {
      dict.get(distances_from_first_corner, id) == Ok(side_length)
    })
    as "expected an adjacent corner"

  // Find all distances from corner 2
  let distances_from_second_corner =
    find_distances(connections, set.from_list([second_corner]), dict.new(), 0)

  // ~coordinate system from the corners
  let local_position = fn(id) {
    let assert Ok(first_distance) = dict.get(distances_from_first_corner, id)
      as { "expected a distance for light " <> int.to_string(id) }
    let assert Ok(second_distance) = dict.get(distances_from_second_corner, id)
      as { "expected a distance for light " <> int.to_string(id) }

    let x = { first_distance - second_distance + side_length } / 2
    #(x, first_distance - x)
  }

  let local_one = local_position(1)
  let local_two = local_position(2)
  let local_three = local_position(3)

  let assert Ok(#(x, y)) =
    list.find_map(
      [
        fn(x, y) { #(x, y) },
        fn(x, y) { #(-x, y) },
        fn(x, y) { #(x, -y) },
        fn(x, y) { #(-x, -y) },
        fn(x, y) { #(y, x) },
        fn(x, y) { #(-y, x) },
        fn(x, y) { #(y, -x) },
        fn(x, y) { #(-y, -x) },
      ],
      fn(orient) {
        let #(x, y) = orient(local_one.0, local_one.1)
        let offset_x = anchor_one.0 - x
        let offset_y = anchor_one.1 - y
        let locate = fn(position: #(Int, Int)) {
          let #(x, y) = orient(position.0, position.1)
          #(x + offset_x, y + offset_y)
        }
        case
          locate(local_two) == anchor_two && locate(local_three) == anchor_three
        {
          True -> Ok(locate(local_position(target)))
          False -> Error(Nil)
        }
      },
    )
    as "expected an orientation that fits all three anchors"

  int.to_string(x) <> "," <> int.to_string(y)
}
