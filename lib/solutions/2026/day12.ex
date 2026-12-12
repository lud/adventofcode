defmodule AdventOfCode.Solutions.Y26.Day12 do
  alias AdventOfCode.Grid
  alias AoC.Input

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

    compute_costs({data, grid_size}, 0)
  end

  defp compute_costs({data, grid_size}, 0) do
    Enum.map(data, fn {key, {rec, mon}} ->
      IO.puts("deploying #{key}")
      deployed = deploy(rec, {data, grid_size})
      deployed_size = grid_size * grid_size
      tag = fn tag -> fn cells -> Enum.map(cells, fn {{x, y}, :p} -> {tag, {x, y}} end) end end
      wests = tag.(:w).(Enum.filter(deployed, fn {{x, _y}, :p} -> x == 0 end))
      easts = tag.(:e).(Enum.filter(deployed, fn {{x, _y}, :p} -> x == deployed_size - 1 end))
      norths = tag.(:n).(Enum.filter(deployed, fn {{_x, y}, :p} -> y == 0 end))
      souths = tag.(:s).(Enum.filter(deployed, fn {{_x, y}, :p} -> y == deployed_size - 1 end))

      # The cells at any level only exit by center tiles on sides. This is by
      # design in the puzzle. Puzzle is tailored to behave like this. Which
      # means next cells is only entered by the middle, and the only valid entry
      # point of the total gigantic maze is the center tile on the left, and
      # exits on the center tile on the right.

      all = :lists.flatten([wests, easts, norths, souths])

      get_neighs = fn xy -> Grid.neighbors4(deployed, xy) end

      # we will actuall try to enter in west and exit from west, but the result
      # will show that the only exit is another side.
      #
      # the two `middle_of_side?(xy_out, deployed_size)` filters were tested as
      # assertions on all possible valid paths before being added in the `for`
      # filters
      costs =
        for {dir_in, xy_in} = p_in <- all,
            {dir_out, xy_out} = p_out <- all,
            xy_in != xy_out,
            middle_of_side?(xy_in, deployed_size),
            middle_of_side?(xy_out, deployed_size),
            reduce: %{} do
          costs ->
            case Grid.bfs_distance(xy_in, xy_out, get_neighs) do
              {:error, :no_path} ->
                costs

              {:ok, cost} ->
                # old assertions that were actually right
                # true = middle_of_side?(xy_in, deployed_size)
                # true = middle_of_side?(xy_out, deployed_size)
                dir_cost = {dir_out, cost}
                Map.update(costs, dir_in, [dir_cost], &[dir_cost | &1])
            end
        end

      # xo = Grid.max_x(deployed)

      # exits = Enum.map(entrances, fn {xy, :p} -> brute_maze(xy, xo, deployed) end)
      # {key, exits}
    end)
  end

  defp middle_of_side?({x, y}, size) do
    max_coord = size - 1

    cond do
      x == 0 or x == size - 1 -> y == div(max_coord, 2)
      y == 0 or y == size - 1 -> x == div(max_coord, 2)
      true -> false
    end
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
