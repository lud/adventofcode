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

  def part_one(entrymap) do
    entrymap
    |> ensure_computed("SHOVEL")
    |> Map.fetch!("SHOVEL")
    |> then(fn {:xy, _, {x, y}} -> "#{x},#{y}" end)
  end

  def part_two(entrymap) do
    # alias AdventOfCode.Grid
    # entrymap = compute_all(entrymap)
    # grid = Map.new(entrymap, fn {name, {:xy, _, xy}} -> {xy, name} end)
    # Grid.print(grid, fn v -> "X" end)
    entrymap
    |> ensure_computed("X")
    |> Map.fetch!("X")
    |> then(fn {:xy, _, {x, y}} -> "#{x},#{y}" end)
  end

  defp compute_all(entrymap) do
    Enum.find_value(entrymap, fn
      {_, {:xy, _, _}} ->
        false

      {other, _} ->
        other |> dbg()
        other
    end)
    |> case do
      # all moputed
      nil ->
        entrymap

      not_computed ->
        next_map =
          try do
            entrymap = ensure_computed(entrymap, not_computed)
            Map.fetch!(entrymap, not_computed) |> dbg()
            entrymap
          catch
            {:missing, _} ->
              Map.delete(entrymap, not_computed)
          end

        compute_all(next_map)
    end
  end

  defp ensure_computed(entrymap, name) do
    case Map.fetch(entrymap, name) do
      {:ok, {_, deps, _} = entry} ->
        entrymap = Enum.reduce(deps, entrymap, &ensure_computed(&2, &1))
        put_compute(name, entry, entrymap)

      :error ->
        throw({:missing, name})
    end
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
end
