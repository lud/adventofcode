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

  # def part_two(problem) do
  #   problem
  # end
end
