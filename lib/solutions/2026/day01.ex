defmodule AdventOfCode.Solutions.Y26.Day01 do
  alias AoC.Input

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Enum.map(&String.to_integer/1)
  end

  def part_one(problem) do
    three_by(problem, :desc)
  end

  def part_two(problem) do
    three_by(problem, :asc)
  end

  defp three_by(problem, direction) do
    problem
    |> Enum.frequencies()
    |> Enum.sort_by(&elem(&1, 1), direction)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.reduce(&Kernel.*/2)
  end
end
