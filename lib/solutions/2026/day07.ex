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
    problem
    |> discard_orphans()
    |> order_by_deps()
    |> compute_all()
    |> Map.fetch!("SHOVEL")
    |> then(fn {x, y} -> "#{x},#{y}" end)
  end

  defp discard_orphans(entries) do
    existing = Map.new(entries, fn {_, name, _, _} -> {name, true} end) |> dbg()

    {keep, discard} =
      Enum.split_with(entries, fn {_, _, deps, _} ->
        Enum.all?(deps, &Map.has_key?(existing, &1))
      end)

    discard |> dbg()
    keep
  end

  # This function does not actually compute anything. The computed variable
  # simulate what would be computed from previous batches.
  defp order_by_deps(entries) do
    order_by_deps(entries, _postponed = [], _to_compute = [], _computed = %{})
  end

  defp order_by_deps(entries, postponed, to_compute, computed)

  defp order_by_deps([{:xy, name, _, _} = h | t], postponed, to_compute, computed) do
    order_by_deps(t, postponed, [h | to_compute], Map.put(computed, name, true))
  end

  defp order_by_deps([{_, name, deps, _} = h | t], postponed, to_compute, computed) do
    computable? =
      case deps do
        [d] -> Map.has_key?(computed, d)
        [d1, d2] -> Map.has_key?(computed, d1) and Map.has_key?(computed, d2)
      end

    if computable? do
      order_by_deps(t, postponed, [h | to_compute], Map.put(computed, name, true))
    else
      order_by_deps(t, [h | postponed], to_compute, computed)
    end
  end

  defp order_by_deps([], [_ | _] = postponed, to_compute, computed) do
    IO.puts("postponed: #{length(postponed)}")
    order_by_deps(postponed, [], to_compute, computed)
  end

  defp order_by_deps([], [], to_compute, computed) do
    :lists.reverse(to_compute)
  end

  # entries are sorted
  defp compute_all(entries, index \\ %{})

  defp compute_all([h | t], index) do
    case h do
      {:xy, name, [], xy} ->
        compute_all(t, Map.put(index, name, xy))

      {:offset, name, [dep], addxy} ->
        origin = Map.fetch!(index, dep)
        xy = offset(origin, addxy)

        compute_all(t, Map.put(index, name, xy))

      {:halfway, name, [dep1, dep2], nil} ->
        origin1 = Map.fetch!(index, dep1)
        origin2 = Map.fetch!(index, dep2)
        xy = halfway(origin1, origin2)
        compute_all(t, Map.put(index, name, xy))
    end
  end

  defp compute_all([], index) do
    index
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
