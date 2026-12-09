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
    # start with dots that have the most already set neighbors (sorted asc by
    # number of neighbor dots)

    clusters = build_clusters(grid)

    dot_xys =
      Enum.sort_by(dot_xys(grid), fn xy ->
        xy |> Grid.cardinal4() |> Enum.count(&(Map.get(grid, &1) == "."))
      end)

    complete_grid(dot_xys, grid, clusters, [])

    raise "not found"
  catch
    {:found, grid} -> compute_price(grid)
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

    fill_grid(grid, dot_xys)
  end

  IO.warn("@todo remove assertion")

  defp fill_grid(grid, xys) do
    {neighs, grid} =
      Enum.flat_map_reduce(xys, grid, fn xy, grid ->
        "." = Map.fetch!(grid, xy)

        case deduce_tile(grid, xy) do
          :impossible -> throw(:impossible)
          "." -> {[], grid}
          v -> {Grid.cardinal4(xy), Map.put(grid, xy, v)}
        end
      end)

    neighs = neighs |> Enum.uniq() |> Enum.filter(&(Map.get(grid, &1) == "."))

    case neighs do
      [] -> grid
      [_ | _] -> fill_grid(grid, Enum.uniq(neighs))
    end
  catch
    :impossible -> :impossible
  end

  defp dot_xys(grid) do
    Enum.flat_map(grid, fn
      {xy, "."} -> [xy]
      _ -> []
    end)
  end

  defp complete_grid([xy | dots], grid, clusters, tried) do
    IO.puts(:lists.reverse(tried))
    possible_tiles = possible_tiles(grid, xy) |> dbg()

    Enum.each(possible_tiles, fn {tile, neigh1, neigh2} ->
      grid = Map.put(grid, xy, tile)

      # case update_clusters(clusters,)

      neighs = xy |> Grid.cardinal4() |> Enum.filter(&(Map.get(grid, &1) == "."))

      case fill_grid(grid, neighs) do
        :impossible ->
          :ok

        grid ->
          sub_dots = dot_xys(grid)
          complete_grid(sub_dots, grid, clusters, [tile | tried])
      end
    end)
  end

  defp complete_grid([], grid, _, _) do
    if valid_grid?(grid) do
      throw({:found, grid})
    else
      # unchecked from enum each
      :ok
    end
  end

  defp out_dir("-", :e), do: :w
  defp out_dir("-", :w), do: :e
  defp out_dir("|", :n), do: :s
  defp out_dir("|", :s), do: :n
  defp out_dir("7", :s), do: :w
  defp out_dir("7", :w), do: :s
  defp out_dir("F", :e), do: :s
  defp out_dir("F", :s), do: :e
  defp out_dir("J", :n), do: :w
  defp out_dir("J", :w), do: :n
  defp out_dir("L", :e), do: :n
  defp out_dir("L", :n), do: :e
  defp out_dir("F", :__start__), do: :e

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
    north_xy = Grid.translate(xy, :n)
    south_xy = Grid.translate(xy, :s)
    west_xy = Grid.translate(xy, :w)
    east_xy = Grid.translate(xy, :e)
    north = Map.get(grid, north_xy) |> connection(:s)
    south = Map.get(grid, south_xy) |> connection(:n)
    west = Map.get(grid, west_xy) |> connection(:e)
    east = Map.get(grid, east_xy) |> connection(:w)

    possible =
      []
      |> add_possible("|", north_xy, south_xy, north, south, west, east)
      |> add_possible("-", west_xy, east_xy, west, east, north, south)
      |> add_possible("F", south_xy, east_xy, south, east, north, west)
      |> add_possible("7", south_xy, west_xy, south, west, north, east)
      |> add_possible("L", north_xy, east_xy, north, east, south, west)
      |> add_possible("J", north_xy, west_xy, north, west, south, east)
  end

  defp add_possible(list, tile, neigh1, neigh2, conn1, conn2, noconn1, noconn2)
       when conn1 != :blocked and conn2 != :blocked and noconn1 != true and noconn2 != true do
    [{tile, neigh1, neigh2} | list]
  end

  defp add_possible(list, _, _, _, _, _, _, _) do
    list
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

  # -- Clusters ---------------------------------------------------------------

  # cluster is a map of %{left_end => right_end, right_end => left_end} for each
  # continuous path. Clusters of a single tile are a single `tile => :single`
  # entry.

  defp build_clusters(grid) do
    Enum.reduce(grid, {_clusters = %{}, _seen = %{}}, fn
      {xy, v}, acc when v in [".", "#"] ->
        acc

      {xy, v}, {_, seen} = acc when is_map_key(seen, xy) ->
        acc

      {xy, v}, {clusters, seen} ->
        [left_dir, right_dir] = connections(v)
        [left | _] = used_left = walk_end(grid, xy, v, left_dir, [])
        [right | _] = used_right = walk_end(grid, xy, v, right_dir, [])

        clusters =
          case {left, right} do
            {same, same} -> Map.put(clusters, same, :single)
            _ -> Map.merge(clusters, %{left => right, right => left})
          end

        seen = Enum.reduce(used_left, seen, &Map.put(&2, &1, true))
        seen = Enum.reduce(used_right, seen, &Map.put(&2, &1, true))

        {clusters, seen}
    end)
  end

  defp walk_end(grid, xy, tile, out_dir, acc) do
    if tile == ".", do: raise("bug")
    next_xy = Grid.translate(xy, out_dir)

    case Map.fetch!(grid, next_xy) do
      "." -> [xy | acc]
      next_tile -> walk_end(grid, next_xy, next_tile, out_dir(next_tile, Grid.opposite(out_dir)), [xy | acc])
    end
  end

  # ----------

  defp valid_grid?(grid) do
    Enum.all?(grid, fn
      {_xy, "."} -> false
      {_xy, "#"} -> true
      {xy, tile} -> Enum.all?(connections(tile), &connected?(grid, xy, &1))
    end) and single_loop?(grid)
  end

  defp connected?(grid, xy, dir) do
    neighbor = Map.get(grid, Grid.translate(xy, dir))
    connection(neighbor, Grid.opposite(dir)) == true
  end

  defp single_loop?(grid) do
    expected_count = Enum.count(grid, fn {_, v} -> v != "#" end)
    actual_count = walk_count(grid, {0, 0}, :s)
    expected_count == actual_count
  end

  defp walk_count(grid, xy, in_dir, count \\ 0)

  defp walk_count(grid, {0, 0}, in_dir, count) when count > 0 do
    count |> dbg()
  end

  defp walk_count(grid, xy, in_dir, count) do
    tile = Map.fetch!(grid, xy) |> dbg()
    out_dir = out_dir(tile, in_dir) |> dbg()
    next_xy = Grid.translate(xy, out_dir)
    walk_count(grid, next_xy, Grid.opposite(out_dir), count + 1)
  end
end
