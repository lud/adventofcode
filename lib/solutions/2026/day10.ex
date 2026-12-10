defmodule AdventOfCode.Solutions.Y26.Day10 do
  alias AoC.Input
  alias AdventOfCode.Grid

  def parse(input, _part) do
    input
    |> Input.read!()
    |> String.split("\n\n", trim: true)
    |> Enum.map(&parse_grid/1)
  end

  defp parse_grid(raw) do
    {grid, _, %{bots: bots}} =
      raw
      |> String.split("\n", trim: true)
      |> Grid.parse_lines(fn
        _xy, ?# -> :ignore
        _xy, ?. -> {:ok, :path}
        _xy, ?S -> {:ok, :shelter}
        xy, ?@ -> {:ok, :path, &Map.update(&1, :bots, [xy], fn bots -> [xy | bots] end)}
      end)

    {grid, bots}
  end

  def part_one(problem) do
    solve(problem, fn {grid, bots_xys} ->
      Enum.reduce(bots_xys, 0, fn bot_xy, sum ->
        shelter_xy = find_shelter(grid, bot_xy)

        {:ok, distance} = Grid.bfs_distance(bot_xy, shelter_xy, fn xy -> cell_neighbors(xy, grid) end)

        sum + distance
      end)
    end)
  end

  defp cell_neighbors(xy, grid) do
    xy
    |> Grid.cardinal4()
    |> Enum.filter(fn nxy ->
      cell = Map.get(grid, nxy)
      cell == :path or cell == :shelter
    end)
  end

  def part_two(problem) do
    solve(problem, fn {grid, bots_xys} ->
      bots_xys |> dbg()
      shelters_xys = Enum.map(bots_xys, &find_shelter(grid, &1))

      # maps of distance to shelter
      dist_maps = Enum.map(shelters_xys, fn xy -> Grid.bfs_reachable(xy, &cell_neighbors(&1, grid)) end)

      get_neighs = fn bots ->
        Enum.map(Grid.directions(4), &{broadcast(grid, bots, &1), 1})
      end

      heuristic = fn bots_xys ->
        Enum.max(Enum.zip_with(bots_xys, dist_maps, fn bot_xy, ditst_map -> Map.fetch!(ditst_map, bot_xy) end))
      end

      {:ok, count} = Grid.astar(_start_position = bots_xys, _target_position = shelters_xys, get_neighs, heuristic)
      count
    end)
  end

  defp solve(problem, sum_fun) do
    problem
    |> Enum.map(sum_fun)
    |> Enum.product()
  end

  defp find_shelter(grid, bot_xy) do
    Grid.bfs_reachable(bot_xy, fn xy ->
      xy
      |> Grid.cardinal4()
      |> Enum.filter(fn nxy ->
        case Map.get(grid, nxy) do
          :path -> true
          nil -> false
          :shelter -> throw({:shelter, nxy})
        end
      end)
    end)

    raise "no shelter"
  catch
    {:shelter, shelter_xy} -> shelter_xy
  end

  def broadcast(grid, bots, direction) do
    Enum.map(bots, fn xy ->
      next_xy = Grid.translate(xy, direction)
      if Map.has_key?(grid, next_xy), do: next_xy, else: xy
    end)
  end
end
