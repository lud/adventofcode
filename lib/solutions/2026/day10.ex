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
    problem
    |> Enum.map(fn {grid, bots_xys} ->
      Enum.reduce(bots_xys, 0, fn bot_xy, sum ->
        shelter_xy = find_shelter(grid, bot_xy)

        {:ok, distance} =
          Grid.bfs_distance(bot_xy, shelter_xy, fn xy ->
            xy
            |> Grid.cardinal4()
            |> Enum.filter(fn nxy ->
              cell = Map.get(grid, nxy)
              cell == :path or cell == :shelter
            end)
          end)

        sum + distance
      end)
    end)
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

  # def part_two(problem) do
  #   problem
  # end
end
