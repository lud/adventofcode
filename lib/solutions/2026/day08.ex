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

  def part_two({_seed, _start, _len}) do
    "nope"
  end

  defp loop(string, start, len, step) do
    IO.puts("step #{step}: #{String.slice(string, 0..400)}")
    string = expand(string, step)
    # for(<<chunk::size(5)-binary <- string>>, do: chunk) |> dbg()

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
end
