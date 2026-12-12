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
    {rec, _, _} = Grid.parse_lines(String.split(raw_rec, "\n"), fn c -> {:ok, <<c>>} end)

    {mun, {xa, xo, ya, yo}, _} =
      Grid.parse_lines(String.split(raw_mun, "\n"), fn
        ?. -> {:ok, :p}
        ?# -> :ignore
      end)

    {name, {rec, mun}}
  end

  def part_one({data, grid_size}, expansions \\ 8) do
    {init_rec, _} = Map.fetch!(data, "T")
    deployed = deploy(init_rec, {data, grid_size})
    entrances = Enum.filter(deployed, fn {{x, _}, :p} -> x == 0 end)
    xo = Grid.max_x(deployed)
    # exits =
    Enum.map(entrances, fn xy -> brute_maze(xy, xo, deployed) end)
  end

  defp brute_maze(init, xo, grid) do
    target = fn {{x, y}, :p} ->
      x == xo
    end

    get_neighs = fn {{x, y}, :p} ->
      Grid.cardinal4({x, y}) |> Enum.filter(&Map.has_key?(grid, &1))

    end

    heuristic = fn {{x, y}, :p} ->
      xo - x
    end

    Grid.astar(init, target, get_neighs, heuristic)
  end

  def deploy(rec, {data, grid_size}) do
    # exclusive max
    emax = grid_size - 1

    for x_slot <- 0..emax, y_slot <- 0..emax, reduce: %{} do
      grid ->
        id = Map.fetch!(rec, {x_slot, y_slot})
        {_rec, mun} = Map.fetch!(data, id)

        mun =
          Map.new(mun, fn {{x, y}, data} ->
            xy = {x + x_slot * grid_size, y + y_slot * grid_size}
            {xy, data}
          end)

        Map.merge(grid, mun)
    end
  end
end
