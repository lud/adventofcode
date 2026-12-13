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

    {data, grid_size}
  end

  defp parse_room(~s(Room ") <> raw) do
    [name, grids] = String.split(raw, ~s(":\n\n))
    [raw_rec, raw_mun] = String.split(grids, "\n\n")
    {rec, _, _} = Grid.parse_lines(String.split(raw_rec, "\n"), fn c -> {:ok, <<c>>} end)

    {mun, _, _} =
      Grid.parse_lines(String.split(raw_mun, "\n"), fn
        ?. -> {:ok, ?.}
        ?# -> {:ok, ?#}
      end)

    {name, {rec, mun}}
  end

  def part_one({data, grid_size}, expansions \\ 8) do
    # Initial computation of the level 0 costs
    #
    # level_0_costs = compute_costs_mundane({data, grid_size})

    # Mundane costs are now computed using the recursion, they compute door
    # directions from previous costs as well. The inner map data simply has a
    # cost of zero and a corresponding direction for all directions (that is
    # coming from :w in a ?. cell leads to that same cell on [:n,:s,:e] with a
    # cost of zero) and our cell translate(xy, dir) finds the next ?. cell when
    # it exists
    cell_costs = %{?. => all_doors_linked(), ?# => %{}}

    mundane_costs = compute_costs_recurse({data, grid_size}, cell_costs, fn {_rec, mun} -> mun end)

    costs_map =
      Enum.reduce(0..expansions//1, mundane_costs, fn _level, prev ->
        compute_costs_recurse({data, grid_size}, prev, fn {rec, _mun} -> rec end)
      end)

    costs_map
    |> Map.fetch!("T")
    |> Map.fetch!(:e)
    |> Map.fetch!(:w)
  end

  defp all_doors_linked do
    %{
      n: %{s: 0, w: 0, e: 0},
      s: %{w: 0, n: 0, e: 0},
      w: %{s: 0, n: 0, e: 0},
      e: %{s: 0, w: 0, n: 0}
    }
  end

  defp max_coord(grid_size), do: grid_size - 1
  defp middle_coord(grid_size), do: div(max_coord(grid_size), 2)

  defp compute_costs_recurse({data, grid_size}, prev_costs, get_grid) do
    Map.new(data, fn {key, room} ->
      {key, compute_costs_recurse_one(get_grid.(room), grid_size, prev_costs)}
    end)
  end

  defp compute_costs_recurse_one(grid, grid_size, prev_costs) do
    max_coord = max_coord(grid_size)
    middle_coord = middle_coord(grid_size)

    west_xy = {0, middle_coord}
    east_xy = {max_coord, middle_coord}
    north_xy = {middle_coord, 0}
    south_xy = {middle_coord, max_coord}

    entrances = [{west_xy, :w}, {east_xy, :e}, {north_xy, :n}, {south_xy, :s}]

    get_neighs = fn {xy, dir_in} ->
      tile = Map.fetch!(grid, xy)
      cost_map = Map.fetch!(prev_costs, tile)
      costs_from = Map.get(cost_map, dir_in, %{})

      Enum.flat_map(costs_from, fn {dir_out, cost} ->
        neigh_xy = Grid.translate(xy, dir_out)

        if Map.has_key?(grid, neigh_xy) do
          # the next tile is inside the grid, we return that and flip the
          # direction so it's now from the next tile point of view
          neigh_dir_in = Grid.opposite(dir_out)

          [{{neigh_xy, neigh_dir_in}, cost + 1}]
        else
          # The map does not have the next tile. So here we will move to the
          # next entrances of the same tile we are in. We are at the bounds and
          # by reversing the direction we will now bounce back into the current
          # level map. It's fine cause maps are small and it's very fast anyway.
          # We could detect that and stop it if needed
          [{{xy, dir_out}, cost}]
        end
      end)
    end

    search = fn start, targets ->
      start
      |> Grid.dijkstra_reachable(get_neighs)
      |> Map.take(targets)
    end

    link_entrances(entrances, search)
  end

  defp link_entrances(entrances, search) do
    Map.new(entrances, fn {_, dir_in} = start ->
      reachable_costs = search.(start, entrances)

      costs_from =
        for {{_, dir_out}, cost} <- reachable_costs, dir_out != dir_in, into: %{} do
          {dir_out, cost}
        end

      {dir_in, costs_from}
    end)
  end

  # -- Initial computation of the level 0 costs -------------------------------

  # defp compute_costs_mundane({data, grid_size}) do
  #   Map.new(data, fn {key, {rec, mon}} ->
  #     IO.puts("deploying mundane #{key}")
  #     {key, compute_costs_mundane_one({rec, mon}, {data, grid_size})}
  #   end)
  # end
  #
  # defp compute_costs_mundane_one({rec, _mon}, {data, grid_size}) do
  #   deployed = deploy(rec, {data, grid_size}, fn {_rec, mun} -> mun end)
  #   deployed_size = deployed_size(grid_size)
  #   max_coord = max_coord(deployed_size)
  #   middle_coord = middle_coord(deployed_size)
  #
  #   # The cells at any level only exit by center tiles on sides. This is by
  #   # design in the puzzle. Puzzle is tailored to behave like this. Which
  #   # means next cells is only entered by the middle, and the only valid entry
  #   # point of the total gigantic maze is the center tile on the left, and
  #   # exits on the center tile on the right.
  #
  #   # we have verified that first fully deployed root grid (size=25 in tests)
  #   # only links centers of sides. So now we only look those.
  #   #
  #   # We will use the same assumption for higher levels though the code does
  #   # not prove it (and never has... we just know)
  #   west_xy = {0, middle_coord}
  #   east_xy = {max_coord, middle_coord}
  #   north_xy = {middle_coord, 0}
  #   south_xy = {middle_coord, max_coord}
  #
  #   entrances = [{west_xy, :w}, {east_xy, :e}, {north_xy, :n}, {south_xy, :s}]
  #
  #   get_neighs = fn xy -> Grid.neighbors4(deployed, xy) end
  #
  #   search = fn {start_xy, _dir}, targets ->
  #     reachable = Grid.bfs_reachable(start_xy, get_neighs)
  #
  #     for {xy, _dir} = node <- targets, Map.has_key?(reachable, xy), into: %{} do
  #       {node, Map.fetch!(reachable, xy)}
  #     end
  #   end
  #
  #   link_entrances(entrances, search)
  # end
  #
  # defp deployed_size(grid_size), do: grid_size ** 2
  #
  # defp deploy(rec, {data, grid_size}, getter) do
  #   # exclusive max
  #   emax = grid_size - 1
  #
  #   for x_slot <- 0..emax, y_slot <- 0..emax, reduce: %{} do
  #     grid ->
  #       id = Map.fetch!(rec, {x_slot, y_slot})
  #       # returns recursive or mundane data depending on what we need
  #       {rec, mun} = Map.fetch!(data, id)
  #       sub_cells = getter.({rec, mun})
  #
  #       subs =
  #         Map.new(sub_cells, fn {{x, y}, data} ->
  #           xy = {x + x_slot * grid_size, y + y_slot * grid_size}
  #           {xy, data}
  #         end)
  #
  #       Map.merge(grid, subs)
  #   end
  # end
end
