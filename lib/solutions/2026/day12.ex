defmodule AdventOfCode.Solutions.Y26.Day12 do
  alias AoC.Input
  alias AdventOfCode.Grid

  def parse(input, _part) do
    data =
      input
      |> Input.read!()
      |> String.split("\n\n\n")
      |> Map.new(&parse_room/1)

    grid_size =
      data
      |> Enum.take(1)
      |> hd()
      |> then(fn {_k, {rec, _}} ->
        {_, xo, _, yo} = Grid.bounds(rec)
        true = xo == yo
        xo + 1
      end)

    # remove grid size

    {data, grid_size}
  end

  defp parse_room(~s(Room ") <> raw) do
    [name, grids] = String.split(raw, ~s(":\n\n))
    [raw_rec, raw_mun] = String.split(grids, "\n\n")
    {rec, _, _} = Grid.parse_lines(String.split(raw_rec, "\n"), fn c -> {:ok, <<c>>} end) |> dbg()

    {mun, {xa, xo, ya, yo}, _} =
      Grid.parse_lines(String.split(raw_mun, "\n"), fn
        ?. -> {:ok, :p}
        ?# -> :ignore
      end)

    {name, {rec, mun}}
  end

  def part_one({data, grid_size}, expansions \\ 8) do
    {init_deploy_rec, _} = Map.fetch!(data, "T")
  end

  # def part_two(problem) do
  #   problem
  # end
end
