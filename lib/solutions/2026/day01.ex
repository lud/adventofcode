defmodule AdventOfCode.Solutions.Y26.Day01 do
  alias AoC.Input

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Enum.map(&String.to_integer/1)
  end

  def part_one(problem) do
    problem
    |> Enum.frequencies()
    |> Enum.sort_by(&elem(&1, 1), :desc)
    |> Enum.take(3)
    |> Enum.map(&elem(&1, 0))
    |> Enum.reduce(&Kernel.*/2)
  end

  # def part_two(problem) do
  #   problem
  # end
end
