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
    seed |> dbg()
    loop(seed, start, len, 1)
  end

  def part_two({seed, start, len}) do
    "nope"
    # search_repeat(seed, start, len, 1)

    # loop(seed, 100_000_000_000_000 + start, len, 1)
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

  # look for a step where the string would be composed of two identique halfs
  defp search_repeat(string, start, len, step) do
    step |> IO.inspect(limit: :infinity, label: "step")
    re = ~r/^.*(.+)\1+$/

    case Regex.run(re, string, capture: :all_but_first) |> dbg() do
      nil -> search_repeat(expand(string, step), start, len, step + 1)
    end
  end
end
