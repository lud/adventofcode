defmodule AdventOfCode.Solutions.Y26.Day08 do
  alias AoC.Input

  def parse(input, _part) do
    [seed, start, len] =
      input
      |> Input.read!()
      |> String.trim()
      |> String.split("\n")
      |> Enum.map(fn line ->
        line |> String.trim() |> String.split(": ") |> Enum.at(1)
      end)

    {seed, String.to_integer(start), String.to_integer(len)}
  end

  def part_one({seed, start, len}) do
    loop(seed, start, len, 1)
  end

  defp loop(string, start, len, step) do
    step |> IO.inspect(limit: :infinity, label: "step")
    string = expand(string, step)

    if String.length(string) >= start + len - 1 do
      String.slice(string, start - 1, len)
    else
      loop(string, start, len, step + 1)
    end
  end

  defp expand(string, step) do
    add = String.slice(string, step - 1, step)
    string <> String.reverse(add)
  end

  # def part_two(problem) do
  #   problem
  # end
end
