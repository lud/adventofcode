defmodule AdventOfCode.Solutions.Y26.Day03 do
  alias AdventOfCode.Grid
  alias AoC.Input

  def parse(input, _part) do
    {grid, _, _} =
      input
      |> Input.stream!()
      |> Grid.parse_lines(fn
        _, ?# -> {:ok, :tree}
        _, ?. -> :ignore
      end)

    grid
  end

  def part_one(problem) do
    positions = Map.keys(problem)

    verticals =
      for {xa, ya} <- positions, {xb, yb} <- positions, xb == xa, yb > ya do
        {{xa, ya}, {xb, yb}}
      end

    Enum.count(verticals, fn {{xa, ya}, {_xb, yb}} ->
      square_size = yb - ya

      Map.has_key?(problem, {xa + square_size, ya}) and
        Map.has_key?(problem, {xa + square_size, yb})
    end)
  end

  def part_two(problem) do
    positions = Map.keys(problem)
    pairs = build_pairs(positions)

    pairs
    |> Enum.flat_map(fn {{xa, ya} = a, {xb, yb} = b} ->
      dist_h = xb - xa
      dist_v = yb - ya
      c = {xc, yc} = {xb - dist_v, yb + dist_h}
      d = {_x, _y} = {xc - dist_h, yc - dist_v}

      if Map.has_key?(problem, c) and
           Map.has_key?(problem, d) do
        [Enum.sort([a, b, c, d])]
      else
        []
      end
    end)
    |> Enum.uniq()
    |> length()
  end

  defp build_pairs([h | rest]) do
    Enum.map(rest, &{h, &1}) ++ build_pairs(rest)
  end

  defp build_pairs([]) do
    []
  end
end
