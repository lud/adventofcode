defmodule AdventOfCode.Solutions.Y26.Day05 do
  alias AoC.Input

  def parse(input, _part) do
    ~r/(?:\[([^\]]+)\])+\s*/
    |> Regex.scan(Input.read!(input), capture: :all_but_first)
    |> :lists.flatten()
    |> Enum.map(&parse_button/1)
    |> dbg()
  end

  def parse_button(<<n>> = btn) when n in ?0..?9 do
    String.to_integer(btn)
  end

  def parse_button(<<?*, n::binary>> = btn) do
    {:*, String.to_integer(n)}
  end

  def parse_button(<<?/, n::binary>> = btn) do
    {:/, String.to_integer(n)}
  end

  def parse_button("oct") do
    :oct
  end

  def parse_button("bksp") do
    :bksp
  end

  def parse_button(<<a, "->", b>> = btn) when a in ?0..?9 and b in ?0..?9 do
    {:->, String.to_integer(<<a>>), String.to_integer(<<b>>)}
  end

  def part_one(buttons) do
    init = MapSet.new([0])

    {all, _} =
      Enum.reduce(1..3, {init, init}, fn _, {all, next} ->
        news = apply_all(next, buttons)
        next = MapSet.difference(news, all)
        all = MapSet.union(all, news)
        {all, next}
      end)

    Enum.sum(all)
  end

  def part_two(buttons) do
    init = MapSet.new([0])

    Stream.cycle([nil])
    |> Enum.reduce_while({init, init}, fn _, {all, next} ->
      news = apply_all(next, buttons)
      next = MapSet.difference(news, all)
      all = MapSet.union(all, news)

      case MapSet.size(next) do
        0 -> {:halt, all}
        _ -> {:cont, {all, next}}
      end
    end)
    |> Enum.sum()
    |> dbg()
  end

  defp apply_all(states, buttons) do
    for s <- states, b <- buttons, reduce: MapSet.new() do
      nexts ->
        next = apply_button(s, b)
        MapSet.put(nexts, next)
    end
  end

  def apply_button(v, op) do
    case apply_button_raw(v, op) do
      n when n > 9999 -> v
      n -> n
    end
  end

  defp apply_button_raw(v, n) when is_integer(n) do
    v * 10 + n
  end

  defp apply_button_raw(v, {:*, n}) do
    v * n
  end

  defp apply_button_raw(v, {:/, n}) do
    div(v, n)
  end

  defp apply_button_raw(v, {:->, a, b} = x) do
    v
    |> Integer.digits()
    |> Enum.map(fn
      ^a -> b
      n -> n
    end)
    |> Integer.undigits()
  end

  defp apply_button_raw(v, :oct) do
    v
    |> Integer.to_string(8)
    |> String.to_integer()
  end

  defp apply_button_raw(v, :bksp) do
    div(v, 10)
  end
end
