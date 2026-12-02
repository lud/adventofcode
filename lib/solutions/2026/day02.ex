defmodule AdventOfCode.Solutions.Y26.Day02 do
  alias AoC.Input

  wps = String.graphemes("roygbv")

  wps2 = (wps ++ wps) |> dbg()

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

  def parse(input, _part) do
    Input.read!(input) |> String.trim() |> String.graphemes()
  end

  def part_one(problem) do
    count_distance("r", problem, 0)
  end

  defp count_distance(current, [next | nexts], acc) do
    count_distance(next, nexts, acc + Map.fetch!(@distances, {current, next}))
  end

  defp count_distance(_current, [], acc) do
    acc
  end

  # def part_two(problem) do
  #   problem
  # end
end
