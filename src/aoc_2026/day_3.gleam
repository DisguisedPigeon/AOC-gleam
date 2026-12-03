import gleam/list
import gleam/set.{type Set}
import gleam/string

pub type Point {
  Point(x: Int, y: Int)
}

pub fn parse(input: String) -> Set(Point) {
  input
  |> string.split("\n")
  |> list.map(string.to_graphemes)
  |> list.index_fold(set.new(), fn(acc, row, i) {
    list.index_fold(row, acc, fn(acc, char, j) {
      case char {
        "#" -> set.insert(acc, Point(i, j))
        "." -> acc
        _ -> panic as "Unknown character"
      }
    })
  })
}

pub fn pt_1(coords: Set(Point)) {
  // for each pair of coordinates
  set.fold(coords, 0, fn(acc, fst) {
    set.fold(coords, acc, fn(acc, snd) {
      case fst, snd {
        // A square looks like this
        // #(x,y). #(x + (t-y), y)
        // . . . . .
        // . . . . .
        // . . . . .
        // #(x,t). #(x + (t-y), t)
        //
        // (t-y) is the height (side length), thus we move right that distance
        // to check for points.
        // 
        // Since we check every pair, we are sure we will hit all top-left sides
        // of squares with x,y and bottom-left with z,t.
        //
        Point(x:, y:), Point(x: z, y: t) if x == z && y > t ->
          case
            set.contains(coords, Point(x: x + t - y, y: y)),
            set.contains(coords, Point(x: x + t - y, y: t))
          {
            True, True -> acc + 1
            _, _ -> acc
          }
        _, _ -> acc
      }
    })
  })
}

pub fn pt_2(coords: Set(Point)) {
  {
    // This one is more math-y
    //
    // A square has four equidistant corners and four perpendicular sides.
    set.fold(coords, 0, fn(acc, fst) {
      set.fold(coords, acc, fn(acc, snd) {
        case fst, snd {
          // Ignore size 0
          _, _ if fst == snd -> acc
          // Given a pair P1, P2:
          p1, p2 -> {
            // We can define a vector P1P2 by subtracting P2 - P1.
            // This is has the direction and length of the side of the square.
            let p1p2 = Point(x: p2.x - p1.x, y: p2.y - p1.y)

            // We then calculate a perpendicular to that vector, by swapping
            // coordinates and inverting one of them. This has the same size
            // and is perpendicular to the first side.
            let perpend = Point(x: -p1p2.y, y: p1p2.x)

            // The points we want can be found following that new direction
            // from the original points.
            let p3 = Point(x: p1.x + perpend.x, y: p1.y + perpend.y)
            let p4 = Point(x: p2.x + perpend.x, y: p2.y + perpend.y)

            // We don't need to care about going the other way, since we will
            // also eventually calculate for the vector p2p1.

            case set.contains(coords, p3), set.contains(coords, p4) {
              True, True -> acc + 1
              _, _ -> acc
            }
          }
        }
      })
    })
    // We find every square four times, once per corner
    / 4
  }
}
