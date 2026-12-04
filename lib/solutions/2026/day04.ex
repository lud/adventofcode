defmodule AdventOfCode.Solutions.Y26.Day04 do
  alias AoC.Input

  @max_pattern 8
  @pattern_sizes 1..@max_pattern
  @filler for(_ <- 0..10, do: "?") |> dbg()

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Enum.map(&String.graphemes/1)
  end

  def part_one(problem) do
    problem
    |> Enum.map(&solve_one/1)
    |> Enum.sum()
  end

  # Chunk the string into patterns of same length, overlap the patterns, and if
  # they are all fitting then fill in the blanks
  defp solve_one(barcode) do
    Enum.find(@pattern_sizes, &repeats?(barcode, &1)) |> dbg()
  end

  defp repeats?(barcode, pattern_size) do
    barcode |> dbg()
    chunks = Enum.chunk_every(barcode, pattern_size, pattern_size, @filler)

    case reduce_chunks(chunks) do
      :nomatch ->
        false

      {:ok, repeatable} ->
        repeatable |> dbg()
        true
    end
  end

  defp reduce_chunks([a, b | t]) do
    case merge_chunks(a, b, []) do
      {:ok, common} -> reduce_chunks([common | t])
      :error -> :nomatch
    end
  end

  defp reduce_chunks([last]) do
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

  defp merge_chunks([a | as], [b | bs], acc) do
    {a, b} |> dbg()
    :error
  end

  defp merge_chunks([], [], acc) do
    {:ok, :lists.reverse(acc)}
  end

  # def part_two(problem) do
  #   problem
  # end
end
