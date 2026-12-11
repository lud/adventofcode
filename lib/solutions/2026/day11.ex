defmodule AdventOfCode.Solutions.Y26.Day11 do
  alias AoC.Input

  def parse(input, _part) do
    input |> Input.stream!(trim: true) |> Enum.map(&parse_instruction/1)
  end

  def parse_instruction("acc = " <> rest) do
    rest |> dbg()

    re = ~r/(acc|-*\d+) ([+-]) (acc|-*\d+)(?: if acc ([><]) (-*\d+))*/

    case Regex.run(re, rest, capture: :all_but_first) |> dbg() do
      ["acc", "+", n | guard] -> {:add, String.to_integer(n), parse_guard(guard)}
      [n, "-", acc | guard] -> {:rev, String.to_integer(n), parse_guard(guard)}
    end
  end

  def execute({op, n, guard}, acc) do
    if pass?(acc, guard), do: exec(op, n, acc), else: acc
  end

  defp pass?(acc, nil), do: true
  defp pass?(acc, {:<, n}) when is_integer(n), do: acc < n
  defp pass?(acc, {:>, n}) when is_integer(n), do: acc > n

  defp exec(:add, n, acc), do: acc + n
  defp exec(:rev, n, acc), do: n - acc

  defp parse_guard([]), do: nil
  defp parse_guard(["<", n]), do: {:<, String.to_integer(n)}
  defp parse_guard([">", n]), do: {:>, String.to_integer(n)}

  def part_one(problem) do
    Enum.reduce(problem, 2026, &execute(&1, &2))
  end

  def part_two(problem) do
    problem
    |> Enum.with_index(1)
    |> :lists.reverse()
    |> Enum.reduce([2026..2026//1], fn {instr, i}, accs ->
      i |> IO.inspect(limit: :infinity, label: "i")
      accs = possible_numbers(instr, accs) |> dbg()
      accs = merge_possibles(accs)
      accs
    end)
    |> Enum.sum_by(&Range.size/1)
    |> dbg()
  end

  defp possible_numbers({op, n, guard}, possibles) do
    Enum.flat_map(possibles, fn pos ->
      prev = backward(pos, op, n)
      prevs = prev |> pass_range(guard)
      keep = pos |> nopass_range(guard)
      nexts = Enum.filter([prevs, keep], &(Range.size(&1) != 0))
    end)
  end

  defp pass_range(range, nil), do: range
  defp pass_range(a..z//1, {:<, n}), do: a..lt(z, n)//1
  defp pass_range(a..z//1, {:>, n}), do: gt(a, n)..z//1

  defp nopass_range(range, nil), do: 999..0//1
  defp nopass_range(a..z//1, {:<, n}), do: gte(a, n)..z//1
  defp nopass_range(a..z//1, {:>, n}), do: a..lte(z, n)//1

  defp lt(x, n), do: min(n - 1, x)
  defp lte(x, n), do: min(n, x)
  defp gt(x, n), do: max(n + 1, x)
  defp gte(x, n), do: max(n, x)

  # defp possible_numbers(_, possibles) do
  #   possibles
  # end

  # - pos  = prev + n
  # - prev = pos - n
  defp backward(a..z//1, :add, n), do: (a - n)..(z - n)//1

  # - pos  = n - prev
  # - n    = pos + prev
  # - prev = n - pos
  defp backward(a..z//1, :rev, n), do: (n - z)..(n - a)//1

  defp merge_possibles(poses), do: merge(Enum.sort_by(poses, fn a.._//1 -> a end))

  defp merge([last]), do: [last]
  defp merge([a1..z1, a2..z2 | rest]) when a2 == z1 + 1, do: merge([a1..z2//1 | rest])
  defp merge([a1..z1, a2..z2 | rest]) when a2 >= a1 and a2 <= z1, do: merge([a1..max(z1, z2)//1 | rest])
  defp merge([h | rest]), do: [h | merge(rest)]
end
