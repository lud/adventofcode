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

  def part_one(problem) do
    problem
  end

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

  def deduce_tile(grid, xy) do

  end

  # def part_two(problem) do
  #   problem
  # end
end
