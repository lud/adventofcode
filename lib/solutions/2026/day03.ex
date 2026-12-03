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

    Enum.count(verticals, fn {{xa, ya}, {xb, yb}} ->
      square_size = yb - ya

      Map.has_key?(problem, {xa + square_size, ya}) and
        Map.has_key?(problem, {xa + square_size, yb})
    end)
    |> dbg()
  end

  # def part_two(problem) do
  #   problem
  # end
end
