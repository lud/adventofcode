defmodule AdventOfCode.Solutions.Y26.Day07 do
  alias AoC.Input

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Enum.map(&parse_line/1)
  end

  defp parse_line(line) do
    regexes = [
      ~r/^([A-Z]+) (is at) (\d+),(\d+)$/,
      ~r/^([A-Z]+) (is between) ([A-Z]+) and ([A-Z]+)$/,
      ~r/^([A-Z]+) (is) ([+-]\d+),([+-]\d+) from ([A-Z]+)$/
    ]

    regexes
    |> Enum.find_value(&Regex.run(&1, line, capture: :all_but_first))
    |> case do
      [name, "is at", rawx, rawy] -> {:xy, name, [], {String.to_integer(rawx), String.to_integer(rawy)}}
      [name, "is", rawx, rawy, dep] -> {:offset, name, [dep], {String.to_integer(rawx), String.to_integer(rawy)}}
      [name, "is between", dep1, dep2] -> {:halfway, name, [dep1, dep2], nil}
    end
  end

  defp parse_coords(raw) do
    [rawx, rawy] = String.split(raw, ",", parts: 2)
    {String.to_integer(rawx), String.to_integer(rawy)}
  end

  def part_one(problem) do
    problem |> dbg()
  end

  def offset({x, y}, {addx, addy}), do: {x + addx, y + addy}

  def halfway({xa, ya}, {xo, yo}) do
    addx = div(xo - xa, 2)
    0 = rem(xo - xa, 2)

    addy = div(yo - ya, 2)
    0 = rem(yo - ya, 2)

    offset({xa, ya}, {addx, addy})
  end

  # def part_two(problem) do
  #   problem
  # end
end
