defmodule AdventOfCode.Solutions.Y26.Day02 do
  alias AoC.Input

  wps = String.graphemes("roygbv")

  wps2 = wps ++ wps

  @distances (for a <- wps, b <- wps, into: %{} do
                dist =
                  wps2
                  |> Enum.drop_while(fn x -> x != a end)
                  |> Enum.drop(1)
                  |> Enum.take_while(fn x -> x != b end)
                  |> length()
                  |> Kernel.+(1)

                {{a, b}, dist}
              end)

  @farthest Map.new(wps, fn c ->
              priority =
                @distances
                |> Enum.filter(fn {{a, _}, _} -> a == c end)
                |> Enum.sort_by(fn {{_, _}, d} -> d end, :desc)
                |> Enum.map(fn {{_, b}, _} -> b end)

              {c, priority}
            end)

  def parse(input, _part) do
    Input.read!(input) |> String.trim() |> String.graphemes()
  end

  def part_one(problem) do
    count_distance("r", problem, 0)
  end

  def part_two(problem) do
    pool = Enum.reduce(problem, %{}, fn c, map -> Map.update(map, c, 1, &(&1 + 1)) end)
    problem = rewrite("r", pool)
    part_one(problem)
  end

  defp count_distance(current, [next | nexts], acc) do
    count_distance(next, nexts, acc + Map.fetch!(@distances, {current, next}))
  end

  defp count_distance(_current, [], acc) do
    acc
  end

  defp rewrite(current, pool) when map_size(pool) > 0 do
    candidates = Map.fetch!(@farthest, current)
    {next, pool} = take_farthest(pool, candidates)
    [next | rewrite(next, pool)]
  end

  defp rewrite(_current, pool) when map_size(pool) == 0 do
    []
  end

  defp take_farthest(pool, [c | candidates]) do
    case pool do
      %{^c => 1} -> {c, Map.delete(pool, c)}
      %{^c => n} -> {c, Map.put(pool, c, n - 1)}
      _ -> take_farthest(pool, candidates)
    end
  end
end
