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
    compute_price(grid)
  end

  def part_two(grid) do
    grid = fill_grid(grid)
    Grid.print(grid)
    grid = complete_grid(grid)
    compute_price(grid)
  end

  defp compute_price(grid) do
    Enum.reduce(grid, 0, fn
      {xy, "."}, acc -> acc
      {xy, "#"}, acc -> acc
      {xy, v}, acc -> acc + printer_time(v, xy)
    end)
  end

  defp fill_grid(grid) do
    {grid, updated?} =
      Enum.reduce(grid, {grid, _updated? = false}, fn
        {xy, "."}, {grid, up?} ->
          case deduce_tile(grid, xy) do
            :impossible -> raise "impossible"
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
    from_dir = :__start__

    complete_grid("F", init_pos, from_dir, _backtracks = [], grid, 10000)
  end

  defp complete_grid(tile, pos, from_dir, backs, _, 0) do
    binding() |> IO.inspect(limit: :infinity, label: "binding()")
    raise "max iter"
  end

  defp complete_grid("#", _pos, _from_dir, _backs, _grid, max_iter) do
    raise "block"
  end

  defp complete_grid(tile, {0, 0}, from_dir, backs, grid, max_iter) when from_dir != :__start__ do
    "F" = tile
    :s = from_dir
    Grid.print(grid)

    if valid_grid?(grid) do
      grid
    else
      backtrack(backs, max_iter)
    end
  end

  defp complete_grid(tile, pos, from_dir, backs, grid, max_iter) when tile != "." do
    IO.puts("#{inspect(pos)}  #{tile} from #{from_dir}")
    dir = next_path(tile, from_dir)
    next_pos = Grid.translate(pos, dir)
    next_tile = Map.fetch!(grid, next_pos)
    complete_grid(next_tile, next_pos, Grid.opposite(dir), backs, grid, max_iter - 1)
  end

  defp complete_grid(".", pos, from_dir, backs, grid, max_iter) do
    Grid.print(grid)
    # if the current position can be deduced because we filled neighbor tiles
    # already it's not a backtracking step
    case deduce_tile(grid, pos) do
      :impossible ->
        backtrack(backs, max_iter)

      "." ->
        from_dir
        |> possible_tiles()
        |> Enum.flat_map(fn {next_dir, tile} ->
          next_pos = Grid.translate(pos, next_dir)
          next_tile = Map.get(grid, next_pos)
          next_from_dir = Grid.opposite(next_dir)

          case connection(next_tile, next_from_dir) do
            :unknown -> [{tile, next_tile, next_pos, next_from_dir}]
            true -> [{tile, next_tile, next_pos, next_from_dir}]
            :blocked -> []
          end
        end)
        |> case do
          [] ->
            raise "no tracks"

          [{tile, next_tile, next_pos, next_from_dir} | tracks] ->
            complete_grid(
              next_tile,
              next_pos,
              next_from_dir,
              [{tracks, pos, grid} | backs],
              Map.put(grid, pos, tile),
              max_iter - 1
            )
        end

      tile ->
        IO.puts("deduced #{tile} at #{inspect(pos)}")
        # just repeat the current step with the deduced tile
        complete_grid(tile, pos, from_dir, backs, Map.put(grid, pos, tile), max_iter)
    end
  end

  defp backtrack([node_split | backs], max_iter) do
    case node_split do
      {[{tile, next_tile, next_pos, next_from_dir} | tracks], pos, grid} ->
        complete_grid(
          next_tile,
          next_pos,
          next_from_dir,
          [{tracks, pos, grid} | backs],
          Map.put(grid, pos, tile),
          max_iter - 1
        )

      {[], _pos, _grid} ->
        backtrack(backs, max_iter)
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
  defp next_path("F", :__start__), do: :e

  defp possible_tiles(:n), do: [s: "|", e: "L", w: "J"]
  defp possible_tiles(:s), do: [n: "|", e: "F", w: "7"]
  defp possible_tiles(:w), do: [e: "-", s: "7", n: "J"]
  defp possible_tiles(:e), do: [w: "-", s: "F", n: "L"]

  def deduce_tile(grid, xy) do
    xy |> IO.inspect(limit: :infinity, label: "deducing")
    north = Map.get(grid, Grid.translate(xy, :n)) |> connection(:s)
    south = Map.get(grid, Grid.translate(xy, :s)) |> connection(:n)
    west = Map.get(grid, Grid.translate(xy, :w)) |> connection(:e)
    east = Map.get(grid, Grid.translate(xy, :e)) |> connection(:w)
    {north, south, west, east} |> dbg()

    deduced =
      case {north, south, west, east} do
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

    deduced |> dbg()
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
