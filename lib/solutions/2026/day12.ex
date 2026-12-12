defmodule AdventOfCode.Solutions.Y26.Day12 do
  alias AoC.Input
  alias AdventOfCode.Grid

  def parse(input, _part) do
    input
    |> Input.read!()
    |> String.split("\n\n\n")
    |> Map.new(&parse_room/1)
    |> dbg()
  end

  defp parse_room(~s(Room ") <> raw) do
    [name, grids] = String.split(raw, ~s(":\n\n))
    [raw_rec, raw_mun] = String.split(grids, "\n\n")
    rec = Grid.parse_lines(String.split(raw_rec, "\n"), fn c -> {:ok, <<c>>} end) |> dbg()

    mun =
      Grid.parse_lines(String.split(raw_mun, "\n"), fn
        ?. -> {:ok, :p}
        ?# -> :ignore
      end)

    {name, {rec, mun}}
  end

  def part_one(problem, expansions \\ 8) do
    problem
  end

  # def part_two(problem) do
  #   problem
  # end
end
