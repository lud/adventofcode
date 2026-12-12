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
    # Check that the "T" map middle-left entrance and middle-right exits are
    # also "T", so it means any expansion size, the top level (and the top level
    # only) enters from a "T" and exists from a "T"
    {t_rec, _} = Map.fetch!(data, "T")
    "T" = Map.fetch!(t_rec, {0, middle_coord(grid_size)})
    "T" = Map.fetch!(t_rec, {max_coord(grid_size), middle_coord(grid_size)})

    level_0_costs = compute_costs_mundane({data, grid_size})

    costs_map =
      Map.new(
        Enum.scan(1..expansions//1, {0, level_0_costs}, fn level, {_, prev} ->
          level_costs = {level, compute_costs_recurse({data, grid_size}, prev, level)}
        end)
      )
      # this is just for the tests...
      |> Map.put(0, level_0_costs)

    if expansions == 0 do
      solve0({data, grid_size}, level_0_costs)
    else
      raise "todo"
    end
  end

  defp solve0({data, grid_size}, costs) do
    costs
    |> Map.fetch!("T")
    |> Map.fetch!(:e)
    |> Map.fetch!(:w)
  end

  defp deployed_size(grid_size), do: grid_size ** 2
  defp max_coord(grid_size), do: grid_size - 1
  defp middle_coord(grid_size), do: div(max_coord(grid_size), 2)

  defp compute_costs_mundane({data, grid_size}) do
    Map.new(data, fn {key, {rec, mon}} ->
      IO.puts("deploying mundane #{key}")
      {key, compute_costs_mundane_one({rec, mon}, {data, grid_size})}
    end)
  end

  defp compute_costs_mundane_one({rec, mon}, {data, grid_size}) do
    deployed = deploy(rec, {data, grid_size}, fn {_rec, mun} -> mun end)
    deployed_size = deployed_size(grid_size)
    max_coord = max_coord(deployed_size)
    middle_coord = middle_coord(deployed_size)

    # The cells at any level only exit by center tiles on sides. This is by
    # design in the puzzle. Puzzle is tailored to behave like this. Which
    # means next cells is only entered by the middle, and the only valid entry
    # point of the total gigantic maze is the center tile on the left, and
    # exits on the center tile on the right.



    # we have verified that first fully deployed root grid (size=25 in tests)
    # only links centers of sides. So now we only look those.
    #
    # We will use the same assumption for higher levels though the code does
    # not prove it (and never has... we just know)
    west_xy = {0, middle_coord}
    east_xy = {max_coord, middle_coord}
    north_xy = {middle_coord, 0}
    south_xy = {middle_coord, max_coord}

    entrances = [w: west_xy, e: east_xy, n: north_xy, s: south_xy]

get_neighs = fn xy -> Grid.neighbors4(deployed, xy) end

    search = fn start, targets ->
      start
      |> Grid.bfs_reachable(get_neighs)
      |> Map.take(targets)
    end

    link_entrances(entrances, search)
  end

  defp compute_costs_recurse({data, grid_size}, prev_costs, level) do
    Map.new(data, fn {key, {rec, mon}} ->
      IO.puts("deploying recurse #{key} level #{level}")
      {key, compute_costs_recurse_one({rec, mon}, {data, grid_size}, prev_costs)}
    end)
  end

  IO.warn("@todo remove assertion")

  defp compute_costs_recurse_one({rec, mon}, {data, grid_size}, prev_costs) do
    max_coord = max_coord(grid_size)
    middle_coord = middle_coord(grid_size)

    west_xy = {0, middle_coord}
    east_xy = {max_coord, middle_coord}
    north_xy = {middle_coord, 0}
    south_xy = {middle_coord, max_coord}

    entrances = [w: west_xy, e: east_xy, n: north_xy, s: south_xy]

    search = fn start, targets ->

get_neighs = fn :xy -> :foo end

  start
      |> Grid.dijkstra_reachable(get_neighs)
      |> Map.take(targets)
    end

    link_entrances(entrances, search, %{})
  end

  defp link_entrances(entrances, search_fun, acc \\ %{})

  defp link_entrances([], _search, acc), do: acc
  defp link_entrances([_last], _search, acc), do: acc

  defp link_entrances([{dir_in, xy_in} | tail], search, acc) do
    reachable_costs = search.(xy_in, Enum.map(tail, fn {_dir, xy} -> xy end))

    acc =
      Enum.reduce(tail, acc, fn {dir_out, xy_out}, acc ->
        case Map.fetch(reachable_costs, xy_out) do
          {:ok, cost} ->
            acc
            |> Map.update(dir_in, %{dir_out => cost}, &Map.put(&1, dir_out, cost))
            |> Map.update(dir_out, %{dir_in => cost}, &Map.put(&1, dir_in, cost))

          :error ->
            acc
        end
      end)

    link_entrances(tail, search, acc)
  end

  defp middle_of_side?({x, y}, size) do
    max_coord = size - 1

    cond do
      x == 0 or x == size - 1 -> y == div(max_coord, 2)
      y == 0 or y == size - 1 -> x == div(max_coord, 2)
      true -> false
    end
  end

  def deploy(rec, {data, grid_size}, getter) do
    # exclusive max
    emax = grid_size - 1

    for x_slot <- 0..emax, y_slot <- 0..emax, reduce: %{} do
      grid ->
        id = Map.fetch!(rec, {x_slot, y_slot})
        # returns recursive or mundane data depending on what we need
        {rec, mun} = Map.fetch!(data, id)
        sub_cells = getter.({rec, mun})

        subs =
          Map.new(sub_cells, fn {{x, y}, data} ->
            xy = {x + x_slot * grid_size, y + y_slot * grid_size}
            {xy, data}
          end)

        Map.merge(grid, subs)
    end
  end
end
