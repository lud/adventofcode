defmodule AdventOfCode.Solutions.Y26.Day09 do
  alias AoC.Input
  alias AdventOfCode.Grid

  def parse(input, _part) do
    {grid, _, _} =
      Grid.parse_lines(Input.stream!(input, trim: true), fn char ->
        {:ok, <<char>>}
      end)

    grid
  end

  def part_one(grid) do
    grid
    |> fill_grid()
    |> compute_price()
  end

  def part_two(grid) do
    grid = fill_grid(grid)
    dot_xys = Enum.sort(dot_xys(grid))
    complete_grid(dot_xys, grid)

    # grid = complete_grid(grid)
    # compute_price(grid)
  end

  defp compute_price(grid) do
    Enum.reduce(grid, 0, fn
      {xy, "."}, acc -> acc
      {xy, "#"}, acc -> acc
      {xy, v}, acc -> acc + printer_time(v, xy)
    end)
  end

  defp fill_grid(grid) do
    dot_xys = dot_xys(grid)

    fill_grid(dot_xys, grid)
  end

  IO.warn("@todo remove assertion")

  defp fill_grid(xys, grid) do
    {neighs, grid} =
      Enum.flat_map_reduce(xys, grid, fn xy, grid ->
        "." = Map.fetch!(grid, xy)

        case deduce_tile(grid, xy) do
          :impossible -> raise "impossible"
          "." -> {[], grid}
          v -> {Grid.cardinal4(xy), Map.put(grid, xy, v)}
        end
      end)

    neighs = neighs |> Enum.uniq() |> Enum.filter(&(Map.get(grid, &1) == "."))

    case neighs do
      [] -> grid
      [_ | _] -> fill_grid(Enum.uniq(neighs), grid)
    end
  end

  defp dot_xys(grid) do
    Enum.flat_map(grid, fn
      {xy, "."} -> [xy]
      _ -> []
    end)
  end

  defp complete_grid([xy | dots], grid) do
    possible_tiles = possible_tiles(grid, xy)
  end

  defp next_path("-", :e), do: :w
  defp next_path("-", :w), do: :e
  defp next_path("|", :n), do: :s
  defp next_path("|", :s), do: :n
  defp next_path("7", :s), do: :w
  defp next_path("7", :w), do: :s
  defp next_path("F", :e), do: :s
  defp next_path("F", :s), do: :e
  defp next_path("J", :n), do: :w
  defp next_path("J", :w), do: :n
  defp next_path("L", :e), do: :n
  defp next_path("L", :n), do: :e
  defp next_path("F", :__start__), do: :e

  defp possible_tiles(:n), do: [s: "|", e: "L", w: "J"]
  defp possible_tiles(:s), do: [n: "|", e: "F", w: "7"]
  defp possible_tiles(:w), do: [e: "-", s: "7", n: "J"]
  defp possible_tiles(:e), do: [w: "-", s: "F", n: "L"]

  def deduce_tile(grid, xy) do
    north = Map.get(grid, Grid.translate(xy, :n)) |> connection(:s)
    south = Map.get(grid, Grid.translate(xy, :s)) |> connection(:n)
    west = Map.get(grid, Grid.translate(xy, :w)) |> connection(:e)
    east = Map.get(grid, Grid.translate(xy, :e)) |> connection(:w)

    case {north, south, west, east} do
      {_, true, true, true} -> :impossible
      {true, _, true, true} -> :impossible
      {true, true, _, true} -> :impossible
      {true, true, true, _} -> :impossible
      {true, true, _, _} -> "|"
      {_, _, true, true} -> "-"
      {_, true, _, true} -> "F"
      {_, true, true, _} -> "7"
      {true, _, _, true} -> "L"
      {true, _, true, _} -> "J"
      {_, :blocked, :blocked, :blocked} -> :impossible
      {:blocked, _, :blocked, :blocked} -> :impossible
      {:blocked, :blocked, _, :blocked} -> :impossible
      {:blocked, :blocked, :blocked, _} -> :impossible
      {_, _, :blocked, :blocked} -> "|"
      {:blocked, :blocked, _, _} -> "-"
      {:blocked, _, :blocked, _} -> "F"
      {:blocked, _, _, :blocked} -> "7"
      {_, :blocked, :blocked, _} -> "L"
      {_, :blocked, _, :blocked} -> "J"
      _ -> "."
    end
  end

  def possible_tiles(grid, xy) do
    raise "todo return tiles that could fit in the current slot"
  end

  # connection can be a boolean or a :blocked or :unknown
  defp connection(nil, _), do: :blocked
  defp connection("#", _), do: :blocked
  defp connection(".", _), do: :unknown
  defp connection("F", dir), do: if(dir == :s or dir == :e, do: true, else: :blocked)
  defp connection("7", dir), do: if(dir == :s or dir == :w, do: true, else: :blocked)
  defp connection("-", dir), do: if(dir == :e or dir == :w, do: true, else: :blocked)
  defp connection("|", dir), do: if(dir == :n or dir == :s, do: true, else: :blocked)
  defp connection("L", dir), do: if(dir == :n or dir == :e, do: true, else: :blocked)
  defp connection("J", dir), do: if(dir == :n or dir == :w, do: true, else: :blocked)

  defp connections("F"), do: [:s, :e]
  defp connections("7"), do: [:s, :w]
  defp connections("-"), do: [:e, :w]
  defp connections("|"), do: [:n, :s]
  defp connections("L"), do: [:n, :e]
  defp connections("J"), do: [:n, :w]

  def position_factor({x, y}) do
    1 + 1000 * x + y
  end

  def printer_time(shape, xy) do
    base =
      case shape do
        "|" -> 2
        "-" -> 3
        "F" -> 5
        "7" -> 7
        "L" -> 11
        "J" -> 13
      end

    base * position_factor(xy)
  end

  defp valid_grid?(grid) do
    Enum.all?(grid, fn
      {_xy, "."} -> false
      {_xy, "#"} -> true
      {xy, tile} -> Enum.all?(connections(tile), &connected?(grid, xy, &1))
    end)
  end

  defp connected?(grid, xy, dir) do
    neighbor = Map.get(grid, Grid.translate(xy, dir))
    connection(neighbor, Grid.opposite(dir)) == true
  end
end
