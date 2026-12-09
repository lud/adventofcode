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

    grid = fill_grid(grid)

    Grid.print(grid)

    Enum.reduce(grid, 0, fn
      {xy, "."}, acc -> acc
      {xy, "#"}, acc -> acc
      {xy, v}, acc -> acc + printer_time(v, xy)
    end)
  end

  def part_two(grid) do
    grid = fill_grid(grid)
    Grid.print(grid)

    grid = complete_grid(grid)
  end

  defp fill_grid(grid) do
    {grid, updated?} =
      Enum.reduce(grid, {grid, _updated? = false}, fn
        {xy, "."}, {grid, up?} ->
          case deduce_tile(grid, xy) do
            "." -> {grid, up?}
            v -> {Map.put(grid, xy, v), _updated? = true}
          end

        _, acc ->
          acc
      end)

    if updated? do
      fill_grid(grid)
    else
      grid
    end
  end

  # - start at {0,0}, go East, whenever the tile is unknown create a new
  #   backtrack state and chose
  defp complete_grid(grid) do
    "F" = Map.fetch!(grid, {0, 0})
    # we want to go east so we fake coming on 0,0 from the south. from_dir means
    # the direction we are coming from from the point of view of the current
    # tile
    init_pos = {0, 0}
    from_dir = :s

    complete_grid("F", init_pos, from_dir, _backtracks = [], grid, 100)
  end

  defp complete_grid(tile, pos, from_dir, backs, _, 0) do
    binding() |> IO.inspect(limit: :infinity, label: "binding()")
    raise "max iter"
  end

  defp complete_grid(".", _pos, _from_dir, _backs, _grid, max_iter) do
    raise "branch"
  end

  defp complete_grid("#", _pos, _from_dir, _backs, _grid, max_iter) do
    raise "block"
  end

  defp complete_grid(tile, pos, from_dir, backs, grid, max_iter) do
    IO.puts("#{inspect(pos)}  #{tile} from #{from_dir}")
    dir = next_path(tile, from_dir) |> dbg()
    next_pos = Grid.translate(pos, dir)

    case Map.fetch!(grid, next_pos) do
      "." ->
        case possible_tiles(Grid.opposite(dir), next_pos, grid) |> dbg() do
          {:choice, [h | tracks]} ->
            complete_grid(
              h,
              next_pos,
              Grid.opposite(dir),
              [{tracks, grid} | backs],
              Map.put(grid, next_pos, h),
              max_iter - 1
            )
        end

      "#" ->
        raise "dead end"

      next_tile ->
        complete_grid(next_tile, next_pos, Grid.opposite(dir), backs, grid, max_iter - 1)
    end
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

  defp possible_tiles(dir = :n, pos, grid) do
    possibles = possible_tiles(dir)

    possibles
    |> Enum.flat_map(fn {next_dir, next_tile} ->
      other_tile = Map.get(grid, Grid.translate(pos, next_dir)) |> dbg()

      case connection(other_tile, Grid.opposite(dir)) do
        :unknown -> [next_tile]
        true -> [next_tile]
        :blocked -> []
      end
    end)
    |> case do
      [] -> raise "no tracks"
      [_ | _] = tracks -> {:choice, tracks}
    end
    |> dbg()
  end

  defp possible_tiles(:n), do: [s: "|", e: "L", w: "J"]

  def deduce_tile(grid, xy) do
    north = Map.get(grid, Grid.translate(xy, :n)) |> connection(:s)
    south = Map.get(grid, Grid.translate(xy, :s)) |> connection(:n)
    west = Map.get(grid, Grid.translate(xy, :w)) |> connection(:e)
    east = Map.get(grid, Grid.translate(xy, :e)) |> connection(:w)

    case {north, south, west, east} do
      {true, true, _, _} -> "|"
      {_, _, true, true} -> "-"
      {_, true, _, true} -> "F"
      {_, true, true, _} -> "7"
      {true, _, _, true} -> "L"
      {true, _, true, _} -> "J"
      {_, _, :blocked, :blocked} -> "|"
      {:blocked, :blocked, _, _} -> "-"
      {:blocked, _, :blocked, _} -> "F"
      {:blocked, _, _, :blocked} -> "7"
      {_, :blocked, :blocked, _} -> "L"
      {_, :blocked, _, :blocked} -> "J"
      _ -> "."
    end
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
end
