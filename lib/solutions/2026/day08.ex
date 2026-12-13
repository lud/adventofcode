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
    solve({seed, start, len}, 0)
  end

  def part_two({seed, start, len}) do
    solve({seed, start, len}, 100_000_000_000_000)
  end

  defp solve({seed, start, len}, add) do
    blocks = generate_positions({seed, start + add, len})
    init_index = start - 1 + add

    Enum.join(
      Enum.map(init_index..(init_index + len - 1), fn index ->
        seed_index = resolve_index(index, blocks)
        String.at(seed, seed_index)
      end)
    )
  end

  # Generate positions of the string by tracking the previous positions.
  #
  # we want to generate positions so we have at least a letter covering
  # start+len
  defp generate_positions({seed, start, len}) do
    size = 1
    total_len = String.length(seed)
    dest_block = {0, total_len, size}
    target_len = start + len
    generate_positions(total_len + size, target_len, [dest_block])
  end

  defp generate_positions(total_len, target_len, blocks) when total_len > target_len do
    blocks
  end

  defp generate_positions(total_len, target_len, [prev_block | _] = blocks) do
    {prev_start, prev_len, prev_size} = prev_block
    size = prev_size + 1
    block = {prev_start + 1, _append_index = total_len, size}
    generate_positions(total_len + size, target_len, [block | blocks])
  end

  defp resolve_index(index, [{from, dest, len} = block | blocks]) when index in dest..(dest + len - 1)//1 do
    index |> dbg()
    block |> dbg()
    index = translate_index(index, block)
    resolve_index(index, blocks)
  end

  defp resolve_index(index, [{from, dest, len} = block | blocks]) when index < dest + len - 1 do
    resolve_index(index, blocks)
  end

  defp resolve_index(index, []) do
    index
  end

  defp translate_index(index, {from, dest, len}) do
    offset = index - dest

    # from block is "abcd" start, index 10..13, len is 4
    # max index is `from + len - 1` = 10 + 4 - 1 → 13

    # the block is reversed on copy so we need to apply this offset from the
    # last index of the block
    max_prev_index = from + len - 1
    max_prev_index - offset
  end
end
