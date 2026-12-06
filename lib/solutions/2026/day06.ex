defmodule AdventOfCode.Solutions.Y26.Day06 do
  alias AoC.Input

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Enum.flat_map(&parse_line/1)
    |> Enum.reduce(%{}, fn {a, b}, acc ->
      acc

      acc
      |> Map.update(a, [b], &[b | &1])
      |> Map.update(b, [a], &[a | &1])
    end)
    |> dbg()
  end

  defp parse_line(line) do
    {left, "-" <> rest} = Integer.parse(line)
    rights = rest |> String.split(",") |> Enum.map(&String.to_integer/1)
    for d <- rights, do: {left, d}
  end

  def part_one(mesh) do
    mesh = shrink_middle(mesh)
    [n] = Map.keys(mesh)
    n
  end

  defp shrink_middle(mesh) do
    {keep, deleted} =
      Enum.partition(mesh, fn {k, neighs} ->
        keep? = length(neighs) == 4
      end)
      |> dbg()

    deleted_ids = Enum.map(deleted, &elem(&1, 0)) |> dbg()
    keep = Map.new(keep, fn {id, neighs} -> {id, neighs -- deleted_ids} end)

    case map_size(keep) |> dbg() do
      1 -> keep
      _ -> shrink_middle(keep)
    end
  end

  def part_two(problem) do
    part_two(
      problem,
      %{
        1 => {47, 30},
        2 => {29, 59},
        3 => {56, 35}
      },
      2026
    )
  end

  # What I plan to do:
  #
  # - group Ids by number of connections. IDs in corners will be in group with 2
  #   connections.
  # - use dijkstra to find the shortest path between these corners. If map is a
  #   square we will have two shortest paths, if not, a single one. If two then
  #   take the first randomly. The diagonal will be longer.
  # - keep all nodes along that shortest path: they all are in the edge. We can
  #   verify they should all have 3 connections (except both corners)
  # - all those nodes will be "north".
  # - then take all nodes connected to one of them, they are north-1, then
  #   north-2, etc.
  # - plus those nodes keep their distance from the origin, this is their "east"
  #   value
  # - once all the mesh is assigned north and east values, find if north adds
  #   +X, -X, +Y or -Y and use the opposite X/Y for east and try +/-. This gives
  #   the "projection".

  def part_two(mesh, init_coords, target) do
    mesh
    |> Enum.map(fn {id, neighs} -> {id, length(neighs)} end)
    |> dbg()
    |> Enum.group_by(&elem(&1, 1), &elem(&1, 0))
  end
end
