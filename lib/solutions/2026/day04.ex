defmodule AdventOfCode.Solutions.Y26.Day04 do
  alias AoC.Input

  @max_pattern_p1 8
  @pattern_sizes_p1 1..@max_pattern_p1

  def parse(input, :part_one) do
    input
    |> Input.stream!(trim: true)
    |> Enum.map(&String.graphemes/1)
  end

  def parse(input, :part_two) do
    input |> Input.read!() |> String.replace("\n", "") |> String.graphemes()
  end

  def part_one(problem) do
    problem
    |> Enum.map(&solve_one(&1, @pattern_sizes_p1))
    |> Enum.sum()
  end

  def part_two(problem) do
    solve_one(problem, 1..length(problem))
  end

  # Chunk the string into patterns of same length, overlap the patterns, and if
  # they are all fitting then fill in the blanks
  defp solve_one(barcode, pattern_sizes) do
    Enum.find(pattern_sizes, &repeats?(barcode, &1))
  end

  defp repeats?(barcode, pattern_size) do
    chunks = Enum.chunk_every(barcode, pattern_size, pattern_size, Stream.cycle(["?"]))

    case merge_chunks(chunks) do
      :nomatch -> false
      {:ok, _repeatable} -> true
    end
  end

  defp merge_chunks([a, b | t]) do
    case merge_chunks(a, b, []) do
      {:ok, common} -> merge_chunks([common | t])
      :error -> :nomatch
    end
  end

  defp merge_chunks([last]) do
    {:ok, last}
  end

  defp merge_chunks([same | as], [same | bs], acc) do
    merge_chunks(as, bs, [same | acc])
  end

  defp merge_chunks(["?" | as], [b | bs], acc) do
    merge_chunks(as, bs, [b | acc])
  end

  defp merge_chunks([a | as], ["?" | bs], acc) do
    merge_chunks(as, bs, [a | acc])
  end

  defp merge_chunks([_ | _], [_ | _], _) do
    :error
  end

  defp merge_chunks([], [], acc) do
    {:ok, :lists.reverse(acc)}
  end
end
