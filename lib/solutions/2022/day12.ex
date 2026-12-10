defmodule AdventOfCode.Solutions.Y22.Day12 do
  alias AdventOfCode.Grid
  alias AoC.Input

  @type input_path :: binary
  @type file :: input_path | %AoC.Input.TestInput{}
  @type part :: :part_one | :part_two
  @type input :: binary | File.Stream.t()
  @type problem :: any

  def read_file(file, _part) do
    Input.read!(file)
    # Input.stream!(file)
    # Input.stream_file_lines(file, trim: true)
  end

  def parse_input(input, _part) do
    input
    |> String.trim()
    |> String.split("\n")
    |> Enum.with_index()
    |> Enum.reduce({%{}, nil, nil}, fn {line, y}, acc ->
      line
      |> String.to_charlist()
      |> Enum.with_index()
      |> Enum.reduce(acc, fn
        {?S, x}, {grid, _, target} -> {Map.put(grid, {x, y}, ?a), {x, y}, target}
        {?E, x}, {grid, start, _} -> {Map.put(grid, {x, y}, ?z), start, {x, y}}
        {h, x}, {grid, start, target} -> {Map.put(grid, {x, y}, h), start, target}
      end)
    end)
  end

  def part_one({grid, start, target}) do
    {:ok, dist} = Grid.bfs_distance(start, target, &climbable_neighs(&1, grid, fn from, to -> to <= from + 1 end))
    dist
  end

  def part_two({grid, _start, target}) do
    {:ok, dist} =
      Grid.bfs_distance(
        target,
        &(Map.fetch!(grid, &1) == ?a),
        &climbable_neighs(&1, grid, fn from, to -> from <= to + 1 end)
      )

    dist
  end

  defp climbable_neighs(xy, grid, can_climb?) do
    h = Map.fetch!(grid, xy)

    xy
    |> Grid.cardinal4()
    |> Enum.filter(fn neigh ->
      case Map.fetch(grid, neigh) do
        {:ok, nh} -> can_climb?.(h, nh)
        :error -> false
      end
    end)
  end
end
