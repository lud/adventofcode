defmodule AdventOfCode.Solutions.Y26.Day07 do
  alias AoC.Input

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Map.new(&parse_line/1)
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
      [name, "is at", rawx, rawy] -> {name, {:xy, [], {String.to_integer(rawx), String.to_integer(rawy)}}}
      [name, "is", rawx, rawy, dep] -> {name, {:offset, [dep], {String.to_integer(rawx), String.to_integer(rawy)}}}
      [name, "is between", dep1, dep2] -> {name, {:halfway, [dep1, dep2], nil}}
    end
  end

  defp parse_coords(raw) do
    [rawx, rawy] = String.split(raw, ",", parts: 2)
    {String.to_integer(rawx), String.to_integer(rawy)}
  end

  def part_one(problem) do
    problem
    |> ensure_computed("SHOVEL")
    |> Map.fetch!("SHOVEL")
    |> then(fn {:xy, _, {x, y}} -> "#{x},#{y}" end)
  end

  defp ensure_computed(entrymap, name) do
    entry = {_, deps, _} = Map.fetch!(entrymap, name) |> dbg()
    entrymap = Enum.reduce(deps, entrymap, &ensure_computed(&2, &1))
    put_compute(name, entry, entrymap)
  end

  defp put_compute(name, entry, entrymap) do
    case entry do
      {:xy, [], xy} ->
        entrymap

      {:offset, [dep], addxy} ->
        {:xy, [], origin} = Map.fetch!(entrymap, dep)
        xy = offset(origin, addxy)

        Map.put(entrymap, name, {:xy, [], xy})

      {:halfway, [dep1, dep2], nil} ->
        {:xy, [], origin1} = Map.fetch!(entrymap, dep1)
        {:xy, [], origin2} = Map.fetch!(entrymap, dep2)
        xy = halfway(origin1, origin2)
        Map.put(entrymap, name, {:xy, [], xy})
    end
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
