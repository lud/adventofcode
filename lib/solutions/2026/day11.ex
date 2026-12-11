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
    |> :lists.reverse()
    |> Enum.reduce([2026], fn instr, accs ->
      IO.puts("--------------")
      instr |> IO.inspect(limit: :infinity, label: "instr")
      accs |> IO.inspect(limit: :infinity, label: "accs")
      possible_numbers(instr, accs)
    end)
  end

  defp possible_numbers({op, n, guard}, possibles) do
    possibles
    |>
    Enum.flat_map( fn pos ->backward(pos, op, n) end)
    |> Enum.filter(fn prev ->  pass?(prev, guard) end)
  end

  # defp possible_numbers(_, possibles) do
  #   possibles
  # end

  # - pos  = prev + n
  # - prev = pos - n
  defp backward(pos, :add, n) when is_integer(pos), do: [pos - n]

  # - pos  = 4765 - prev
  # - prev =
  defp backward(pos, :rev, n) when is_integer(pos), do: pos - n
end
