defmodule AdventOfCode.Solutions.Y26.Day06 do
  alias AoC.Input

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Enum.flat_map(&parse_line/1)
    |> Enum.reduce(%{}, fn {a, b}, acc ->
      acc
      |> Map.update(a, [b], &[b | &1])
      |> Map.update(b, [a], &[a | &1])
    end)
  end

  defp parse_line(line) do
    {left, "-" <> rest} = Integer.parse(line)
    rights = rest |> String.split(",") |> Enum.map(&String.to_integer/1)
    for d <- rights, do: {left, d}
  end

  def part_one(mesh) do
    mesh = shrink_middle(mesh)
    [n] = Map.keys(mesh)
    n
  end

  defp shrink_middle(mesh) do
    {keep, deleted} = Enum.split_with(mesh, fn {_, neighs} -> length(neighs) == 4 end)

    deleted_ids = Enum.map(deleted, &elem(&1, 0))
    keep = Map.new(keep, fn {id, neighs} -> {id, neighs -- deleted_ids} end)

    case map_size(keep) do
      1 -> keep
      _ -> shrink_middle(keep)
    end
  end

  def part_two(problem) do
    part_two(
      problem,
      %{
        1 => {47, 30},
        2 => {29, 59},
        3 => {56, 35}
      },
      2026
    )
  end

  # What I plan to do:
  #
  # - group Ids by number of connections. IDs in corners will be in group with 2
  #   connections.
  # - use dijkstra to find the shortest path between these corners. If map is a
  #   square we will have two shortest paths, if not, a single one. If two then
  #   take the first randomly. The diagonal will be longer.
  # - keep all nodes along that shortest path: they all are in the edge. We can
  #   verify they should all have 3 connections (except both corners)
  # - all those nodes will be "north".
  # - then take all nodes connected to one of them, they are north-1, then
  #   north-2, etc.
  # - plus those nodes keep their distance from the origin, this is their "east"
  #   value
  # - once all the mesh is assigned north and east values, find if north adds
  #   +X, -X, +Y or -Y and use the opposite X/Y for east and try +/-. This gives
  #   the "projection".

  def part_two(mesh, init_coords, target) do
    [north_west | rest_corners] =
      mesh
      |> Enum.map(fn {id, neighs} -> {id, length(neighs)} end)
      |> Enum.group_by(&elem(&1, 1), &elem(&1, 0))
      |> Map.fetch!(2)

    # This is the list of paths to the 3 other corners from north_west,
    # following a border, with the "east" value. One of them is longer, it's not
    # acually a border, it's a manhattant diagonal (following 2 borders with
    # test input but not sure if my algorithm can't take paths in the middle).
    borders = Enum.map(rest_corners, &follow_border(north_west, &1, mesh))

    # We take one arbitrarily, it's the north border with east positions
    [north_border | _] = Enum.sort_by(borders, &length/1)

    # start creating coordinates. east goes from 0 to ..., and our north border
    # has y=0, so going south Y increases. Not important since we'll flip all
    # the way
    #
    # - in this repo a "grid" is %{ {x,y} => data }
    # - here we have the opposite: %{ id => {x,y} }
    #
    # So we call that an index. Initialize it from our north border and loop to
    # build each row
    index = Map.new(north_border, fn {id, east} -> {id, {_x = east, 0}} end)
    index = build_index_from_north(index, _mesh_rest = Map.drop(mesh, Map.keys(index)))

    # finally we are only interested in our IDs 1,2,3 and target
    index = Map.take(index, [1, 2, 3, target])

    permutations = all_rotations(index) ++ all_rotations(flip_x(index))

    {x, y} = Enum.find_value(permutations, &check_permutation(&1, init_coords, target))

    "#{x},#{y}"
  end

  defp build_index_from_north(index, mesh_rest) when map_size(mesh_rest) == 0 do
    index
  end

  defp build_index_from_north(index, mesh_rest) when map_size(mesh_rest) > 0 do
    # Let's find our next row from north. It's all IDs that are not in the
    # index but touch the index. Each ID that touches one of the index will
    # inherit east, and get north + 1

    new_row_data =
      Enum.flat_map(mesh_rest, fn {id, neighs} ->
        if Map.has_key?(index, id) do
          []
        else
          # TODO refactor filter should always be zero or 1 result, so use
          # Enum.find()
          case Enum.find(neighs, &Map.has_key?(index, &1)) do
            nil ->
              []

            neigh ->
              {east, north} = Map.fetch!(index, neigh)
              [{id, {east, north + 1}}]
          end
        end
      end)

    index = Enum.reduce(new_row_data, index, fn {id, {x, y}}, index -> Map.put(index, id, {x, y}) end)

    build_index_from_north(index, Map.drop(mesh_rest, Map.keys(index)))
  end

  # returns a lst
  defp follow_border(origin, target, mesh) do
    follow_border(%{origin => {:root, 0}}, target, mesh, %{origin => {:root, 0}})
  end

  defp follow_border(opens, target, mesh, closed) when map_size(opens) > 0 do
    candidates =
      opens
      |> Enum.flat_map(fn
        {open_id, {_, dist}} ->
          mesh
          |> Map.fetch!(open_id)
          |> Enum.filter(&(not Map.has_key?(closed, &1)))
          |> case do
            [] -> []
            ids -> [Map.new(ids, fn next_id -> {next_id, {open_id, dist + 1}} end)]
          end
      end)
      |> Enum.reduce(%{}, fn map1, map2 ->
        # duplicate opens are backtrackigs and diverting from our border, we
        # don't care, we just have to keep lowest value to protect east distance
        Map.merge(map1, map2, fn _, {_, _} = a, {_, _} = b -> if a <= b, do: a, else: b end)
      end)

    # first time we encounter an ID is always the best path so opens is just
    # "unseen yet" and closed is added "unseen yet" too
    opens = Map.filter(candidates, fn {k, _} -> not Map.has_key?(closed, k) end)
    closed = Map.merge(closed, candidates, fn _, a, _ -> a end)

    follow_border(opens, target, mesh, closed)
  end

  defp follow_border(opens, target, _, closed) when opens == %{} do
    Stream.unfold(
      target,
      fn
        :root ->
          nil

        id ->
          {prev, dist} = Map.fetch!(closed, id)
          {{id, dist}, prev}
      end
    )
    |> Enum.reverse()
  end

  defp all_rotations(index) do
    rot_1 = Map.new(index, fn {id, {x, y}} -> {id, {-y, x}} end)
    rot_2 = Map.new(rot_1, fn {id, {x, y}} -> {id, {-y, x}} end)
    rot_3 = Map.new(rot_2, fn {id, {x, y}} -> {id, {-y, x}} end)

    [index, rot_1, rot_2, rot_3]
  end

  defp flip_x(index) do
    Map.new(index, fn {id, {x, y}} -> {id, {-x, y}} end)
  end

  defp check_permutation(index, init_coords, target) do
    {x1, y1} = Map.fetch!(init_coords, 1)
    {xa1, ya1} = Map.fetch!(index, 1)
    {addx, addy} = {x1 - xa1, y1 - ya1}
    index = Map.new(index, fn {id, {x, y}} -> {id, {x + addx, y + addy}} end)

    if Map.fetch!(index, 2) == Map.fetch!(init_coords, 2) and Map.fetch!(index, 3) == Map.fetch!(init_coords, 3) do
      Map.fetch!(index, target)
    else
      nil
    end
  end
end
