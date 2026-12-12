defmodule AdventOfCode.Grid do
  @moduledoc ~S"""
  Helpers to parse, print and walk 2D grids, and to search shortest paths in any
  graph.

  A grid is a map of `{x, y}` coordinates to values. `x` grows to the right and
  `y` grows downward, so north (`:n`) is the row above.

  The following example parses a small maze, keeping only the floor cells, then
  counts the steps from the top left corner to the bottom right corner.

      iex> alias AdventOfCode.Grid
      iex> {grid, _bounds, _meta} =
      ...>   Grid.parse_lines(["..#", "#..", "#.."], fn
      ...>     ?# -> :ignore
      ...>     ?. -> {:ok, :floor}
      ...>   end)
      iex> Grid.bfs_distance({0, 0}, {2, 2}, &Grid.neighbors4(grid, &1))
      {:ok, 4}

  ### Searching

  The search functions accept any term as a node. The neighbor function you pass
  defines the graph, so a node can be a coordinate, a coordinate with a facing
  direction, or a whole puzzle state.

  * `bfs_path/3`, `bfs_distance/3` and `bfs_reachable/2` work on unweighted
    graphs, where the neighbor function returns a list of nodes.
  * `dijkstra/3`, `astar_distance/4` and `astar_path/4` work on weighted
    graphs, where the neighbor function returns a list of `{node, step_cost}`
    tuples.

  ### Directions

  Directions are the atoms `:n`, `:s`, `:w` and `:e`, plus the diagonals `:ne`,
  `:nw`, `:se` and `:sw`. `translate/3` moves a coordinate in any of them.
  `rotate_clockwise/1`, `rotate_counter_clockwise/1`, `opposite/1` and
  `which_direction/2` work with the four cardinal directions.
  """

  @doc ~S"""
  Parses lines of text into a grid map, along with its bounds and metadata
  collected by the parser.

  `lines` is any enumerable of strings, such as the result of
  `String.split(text, "\n")` or a file stream. Newline characters are skipped,
  so lines read from a stream work as is. An empty line produces no cells, and
  the next line still gets the next `y` value.

  The parser is called once per character. With arity 1 it receives the
  character code. With arity 2 it receives the `{x, y}` coordinates and the
  character code. It returns one of:

  * `{:ok, value}` - stores `value` at `{x, y}`.
  * `{:ok, value, meta}` - stores `value` at `{x, y}` and merges `meta`, a
    keyword list or a map, into the metadata.
  * `{:ok, value, fun}` - stores `value` at `{x, y}` and replaces the metadata
    with `fun.(metadata)`.
  * `:ignore` - leaves the cell out of the grid.

  Returns `{grid, {0, max_x, 0, max_y}, meta}`. The bounds are inclusive indices
  computed from the lines, so ignored cells count in them. The metadata starts
  as an empty map.

  Raises a `RuntimeError` when the parser has no clause for a character, or
  returns any other value.

  The following example keeps the floor cells and records the start position in
  the metadata.

      iex> {grid, bounds, meta} =
      ...>   AdventOfCode.Grid.parse_lines(["S.#", "..#"], fn
      ...>     xy, ?S -> {:ok, :floor, start: xy}
      ...>     _xy, ?. -> {:ok, :floor}
      ...>     _xy, ?# -> :ignore
      ...>   end)
      iex> map_size(grid)
      4
      iex> bounds
      {0, 2, 0, 1}
      iex> meta
      %{start: {0, 0}}
  """
  def parse_lines(lines, char_parser)
      when is_function(char_parser, 1)
      when is_function(char_parser, 2) do
    {max_x, max_y, rows, meta} =
      lines
      |> Enum.with_index()
      |> Enum.reduce({0, 0, [], _meta = %{}}, fn
        {<<>>, _}, acc ->
          acc

        {line, y}, {max_x, _max_y, acc, meta} ->
          {best_x, pairs, meta} = parse_bin_line(line, y, char_parser, meta)
          {max(max_x, best_x), y, [pairs | acc], meta}
      end)

    {Map.new(:lists.flatten(rows)), {0, max_x, 0, max_y}, meta}
  end

  defp parse_bin_line(string, y, parse_char, meta) do
    {high_x, pairs, meta} =
      for <<c::utf8 <- string>>, c != ?\n, reduce: {0, [], meta} do
        {x, row, meta} ->
          case call_parser(parse_char, {x, y}, c) do
            :ignore ->
              {x + 1, row, meta}

            {:ok, v} ->
              {x + 1, [{{x, y}, v} | row], meta}

            {:ok, v, update_meta} when is_function(update_meta, 1) ->
              {x + 1, [{{x, y}, v} | row], update_meta.(meta)}

            {:ok, v, add_meta} ->
              {x + 1, [{{x, y}, v} | row], Map.merge(meta, Map.new(add_meta))}

            other ->
              raise "Invalid return value from parser function in AdventOfCode.Grid.parse_lines/2, expected {:ok, value}, {:ok, value, meta}, {:ok, value, update_fun} or :ignore, got: #{inspect(other)}"
          end
      end

    {high_x - 1, pairs, meta}
  end

  defp call_parser(parser, xy, c) when is_function(parser, 2) do
    parser.(xy, c)
  rescue
    _ in FunctionClauseError ->
      reraise RuntimeError,
              [
                message: "grid parser did not accept the arguments (#{inspect(xy)}, ?#{<<c::utf8>>})"
              ],
              __STACKTRACE__
  end

  defp call_parser(parser, _xy, c) when is_function(parser, 1) do
    parser.(c)
  rescue
    _ in FunctionClauseError ->
      reraise RuntimeError,
              [
                message: "grid parser did not accept the arguments (?#{<<c::utf8>>})"
              ],
              __STACKTRACE__
  end

  @doc """
  Returns the smallest `x` among the keys of a grid map, or in a list of `{x, y}`
  coordinates.

      iex> AdventOfCode.Grid.min_x([{3, 1}, {-2, 5}, {0, 0}])
      -2
  """
  def min_x([{x, _} | coords]), do: Enum.reduce(coords, x, &min_x/2)
  def min_x(map) when is_map(map), do: map |> Map.keys() |> min_x()

  @doc """
  Returns the largest `x` among the keys of a grid map, or in a list of `{x, y}`
  coordinates.

      iex> AdventOfCode.Grid.max_x(%{{3, 1} => :a, {-2, 5} => :b, {0, 0} => :c})
      3
  """
  def max_x(map) when is_map(map), do: map |> Map.keys() |> max_x()
  def max_x([{x, _} | coords]), do: Enum.reduce(coords, x, &max_x/2)

  @doc """
  Returns the smallest `y` among the keys of a grid map, or in a list of `{x, y}`
  coordinates.

      iex> AdventOfCode.Grid.min_y([{3, 1}, {-2, 5}, {0, 0}])
      0
  """
  def min_y(map) when is_map(map), do: map |> Map.keys() |> min_y()
  def min_y([{_, y} | coords]), do: Enum.reduce(coords, y, &min_y/2)

  @doc """
  Returns the largest `y` among the keys of a grid map, or in a list of `{x, y}`
  coordinates.

      iex> AdventOfCode.Grid.max_y([{3, 1}, {-2, 5}, {0, 0}])
      5
  """
  def max_y(map) when is_map(map), do: map |> Map.keys() |> max_y()
  def max_y([{_, y} | coords]), do: Enum.reduce(coords, y, &max_y/2)

  @doc false
  def max_x({a, _}, {b, _}), do: max(a, b)
  def max_x({a, _}, b) when is_integer(b), do: max(a, b)
  @doc false
  def min_x({a, _}, {b, _}), do: min(a, b)
  def min_x({a, _}, b) when is_integer(b), do: min(a, b)
  @doc false
  def max_y({_, a}, {_, b}), do: max(a, b)
  def max_y({_, a}, b) when is_integer(b), do: max(a, b)
  @doc false
  def min_y({_, a}, {_, b}), do: min(a, b)
  def min_y({_, a}, b) when is_integer(b), do: min(a, b)

  @doc """
  Returns the inclusive bounds `{min_x, max_x, min_y, max_y}` of the keys of a
  grid map.

      iex> AdventOfCode.Grid.bounds(%{{1, 2} => :a, {4, 0} => :b})
      {1, 4, 0, 2}
  """
  def bounds(map) when map_size(map) == 1 do
    [{x, y}] = Map.keys(map)
    {x, x, y, y}
  end

  def bounds(map) when is_map(map) do
    keys = Map.keys(map)
    {min_x(keys), max_x(keys), min_y(keys), max_y(keys)}
  end

  @doc "Same as `format/2`."
  @deprecated "use format/2"
  def format_map(map, print_char \\ &self_char/1) do
    format(map, print_char)
  end

  @doc ~S"""
  Formats a grid as iodata, one line per row, each line preceded by a newline.

  Every cell within `bounds/1` is passed to `print_char`, which returns iodata
  such as a string or a byte. Cells missing from the map are passed as `nil`.
  The default `print_char` writes single-byte string values as they are, and
  missing cells as spaces.

      iex> grid = %{{0, 0} => "#", {1, 0} => ".", {1, 1} => "#"}
      iex> grid |> AdventOfCode.Grid.format() |> IO.iodata_to_binary()
      "\n#.\n #"

  A custom `print_char` renders any kind of value.

      iex> grid = %{{0, 0} => :wall, {1, 0} => :floor}
      iex> grid
      ...> |> AdventOfCode.Grid.format(fn
      ...>   :wall -> "#"
      ...>   :floor -> "."
      ...> end)
      ...> |> IO.iodata_to_binary()
      "\n#."
  """
  def format(grid, print_char \\ &self_char/1) do
    {xl, xh, yl, yh} = bounds(grid)

    for y <- yl..yh do
      [
        "\n",
        for x <- xl..xh do
          print_char.(Map.get(grid, {x, y}))
        end
      ]
    end
  end

  @doc "Same as `print/2`."
  @deprecated "use print/2"
  def print_map(map, print_char \\ &self_char/1) do
    print(map, print_char)
  end

  @doc """
  Prints a grid to standard output with `format/2`, and returns the grid.

  Returning the grid lets you call it in the middle of a pipeline.

      grid
      |> Grid.print()
      |> solve()
  """
  def print(grid, print_char \\ &self_char/1) do
    IO.puts(format(grid, print_char))

    grid
  end

  defp self_char(nil), do: " "
  defp self_char(<<a>>), do: a

  @doc """
  Returns the shortest path from `start` to `target` in an unweighted graph.

  * `target` is a node, or a 1-arity function returning `true` for the target
    nodes.
  * `get_neighs` is a 1-arity function returning the list of neighbors of a
    node.

  Returns `{:ok, path}` where `path` lists the nodes from `start` to the reached
  target, both included, or `{:error, :no_path}` when no target can be reached.

      iex> graph = %{a: [:b, :c], b: [:d], c: [:d], d: []}
      iex> AdventOfCode.Grid.bfs_path(:a, :d, &Map.fetch!(graph, &1))
      {:ok, [:a, :b, :d]}
  """
  def bfs_path(start, target, get_neighs) do
    case bfs(start, target_fun(target), get_neighs) do
      {:found, node, _dist, seen} -> {:ok, unwind_path(seen, node, [])}
      {:exhausted, _seen} -> {:error, :no_path}
    end
  end

  @doc """
  Returns the number of steps from `start` to `target` in an unweighted graph.

  Takes the same arguments as `bfs_path/3`. Returns `{:ok, steps}`, or
  `{:error, :no_path}` when no target can be reached.

      iex> graph = %{a: [:b, :c], b: [:d], c: [:d], d: []}
      iex> AdventOfCode.Grid.bfs_distance(:a, &(&1 in [:c, :d]), &Map.fetch!(graph, &1))
      {:ok, 1}
  """
  def bfs_distance(start, target, get_neighs) do
    case bfs(start, target_fun(target), get_neighs) do
      {:found, _node, dist, _seen} -> {:ok, dist}
      {:exhausted, _seen} -> {:error, :no_path}
    end
  end

  @doc """
  Returns a map of every node reachable from `start` to its number of steps from
  `start`.

  `get_neighs` is a 1-arity function returning the list of neighbors of a node.
  The exploration runs until every reachable node is found, so the graph
  reachable from `start` must be finite. The map includes `start` with a
  distance of zero.

      iex> graph = %{a: [:b], b: [:a, :c], c: [], d: [:a]}
      iex> AdventOfCode.Grid.bfs_reachable(:a, &Map.fetch!(graph, &1))
      %{a: 0, b: 1, c: 2}
  """
  def bfs_reachable(start, get_neighs) do
    {:exhausted, seen} = bfs(start, fn _ -> false end, get_neighs)
    Map.new(seen, fn {node, {_parent, dist}} -> {node, dist} end)
  end

  defp bfs(start, target?, get_neighs) do
    seen = %{start => {:root, 0}}

    if target?.(start),
      do: {:found, start, 0, seen},
      else: bfs_level([start], [], 1, {target?, get_neighs}, seen)
  end

  defp bfs_level([], [], _dist, _ctx, seen) do
    {:exhausted, seen}
  end

  defp bfs_level([], next, dist, ctx, seen) do
    bfs_level(:lists.reverse(next), [], dist + 1, ctx, seen)
  end

  defp bfs_level([node | frontier], next, dist, {_, get_neighs} = ctx, seen) do
    bfs_expand(get_neighs.(node), node, frontier, next, dist, ctx, seen)
  end

  defp bfs_expand([], _parent, frontier, next, dist, ctx, seen) do
    bfs_level(frontier, next, dist, ctx, seen)
  end

  defp bfs_expand([node | nodes], parent, frontier, next, dist, ctx, seen) when is_map_key(seen, node) do
    bfs_expand(nodes, parent, frontier, next, dist, ctx, seen)
  end

  defp bfs_expand([node | nodes], parent, frontier, next, dist, {target?, _} = ctx, seen) do
    seen = Map.put(seen, node, {parent, dist})

    if target?.(node),
      do: {:found, node, dist, seen},
      else: bfs_expand(nodes, parent, frontier, [node | next], dist, ctx, seen)
  end

  defp unwind_path(seen, node, acc) do
    case Map.fetch!(seen, node) do
      {:root, _} -> [node | acc]
      {parent, _} -> unwind_path(seen, parent, [node | acc])
    end
  end

  @doc """
  Returns the lowest cost from `start` to `target` in a weighted graph.

  * `target` is a node, or a 1-arity function returning `true` for the target
    nodes.
  * `get_neighs` is a 1-arity function returning a list of `{neighbor,
    step_cost}` tuples for a node. Step costs are zero or positive.

  Returns `{:ok, cost}`, or `{:error, :no_path}` when no target can be reached.
  This is `astar_distance/4` with a heuristic that always returns zero.

      iex> edges = %{a: [{:b, 1}, {:c, 5}], b: [{:c, 1}], c: []}
      iex> AdventOfCode.Grid.dijkstra(:a, :c, &Map.fetch!(edges, &1))
      {:ok, 2}
  """
  def dijkstra(start, target, get_neighs) do
    astar_distance(start, target, get_neighs, fn _ -> 0 end)
  end

  @doc """
  Returns a map of every node reachable from `start` to its lowest total cost
  from `start` in a weighted graph.

  `get_neighs` is a 1-arity function returning a list of `{neighbor, step_cost}`
  tuples for a node, as in `dijkstra/3`. Step costs are zero or positive. The
  exploration runs until every reachable node is found, so the graph reachable
  from `start` must be finite. The map includes `start` with a cost of zero.

  In the following example, `:c` costs 2 through `:b` rather than 5 through the
  direct edge, and `:d` is absent because no edge leads to it.

      iex> edges = %{a: [{:b, 1}, {:c, 5}], b: [{:c, 1}], c: [], d: [{:a, 1}]}
      iex> AdventOfCode.Grid.dijkstra_reachable(:a, &Map.fetch!(edges, &1))
      %{a: 0, b: 1, c: 2}
  """
  def dijkstra_reachable(start, get_neighs) do
    {:exhausted, best} = astar(start, fn _ -> false end, get_neighs, fn _ -> 0 end)
    Map.new(best, fn {node, {_parent, cost}} -> {node, cost} end)
  end

  @doc """
  Returns the lowest cost from `start` to `target` in a weighted graph,
  exploring first the nodes that look closest to the target.

  Takes the same `target` and `get_neighs` as `dijkstra/3`. `heuristic` is a
  1-arity function returning an estimate of the remaining cost from a node to
  the target. The returned cost is the lowest one as long as the heuristic never
  overestimates the remaining cost.

  Returns `{:ok, cost}`, or `{:error, :no_path}` when no target can be reached.

  The following example crosses an unbounded grid where each step goes east or
  south, guided by the Manhattan distance to the target.

      iex> neighbors = fn {x, y} -> [{{x + 1, y}, 1}, {{x, y + 1}, 1}] end
      iex> heuristic = fn {x, y} -> abs(3 - x) + abs(2 - y) end
      iex> AdventOfCode.Grid.astar_distance({0, 0}, {3, 2}, neighbors, heuristic)
      {:ok, 5}
  """
  def astar_distance(start, target, get_neighs, heuristic) do
    case astar(start, target, get_neighs, heuristic) do
      {:found, _node, cost, _best} -> {:ok, cost}
      {:exhausted, _best} -> {:error, :no_path}
    end
  end

  def astar_path(start, target, get_neighs, heuristic) do
    case astar(start, target, get_neighs, heuristic) do
      {:found, node, _cost, best} -> {:ok, unwind_path(best, node, [])}
      {:exhausted, _best} -> {:error, :no_path}
    end
  end

  defp astar(start, target, get_neighs, heuristic) do
    open = :gb_sets.singleton({heuristic.(start), 0, start})
    astar_loop(open, {target_fun(target), get_neighs, heuristic}, %{start => {:root, 0}})
  end

  defp astar_loop(open, {target?, get_neighs, _} = ctx, best) do
    if :gb_sets.is_empty(open) do
      {:exhausted, best}
    else
      {{_estimate, neg_cost, node}, open} = :gb_sets.take_smallest(open)
      cost = -neg_cost
      {_, best_cost} = Map.fetch!(best, node)

      cond do
        cost > best_cost -> astar_loop(open, ctx, best)
        target?.(node) -> {:found, node, cost, best}
        true -> astar_expand(get_neighs.(node), node, cost, open, ctx, best)
      end
    end
  end

  defp astar_expand([], _parent, _cost, open, ctx, best) do
    astar_loop(open, ctx, best)
  end

  defp astar_expand([{neigh, step_cost} | neighs], parent, cost, open, {_, _, heuristic} = ctx, best) do
    neigh_cost = cost + step_cost

    case best do
      %{^neigh => {_, known}} when known <= neigh_cost ->
        astar_expand(neighs, parent, cost, open, ctx, best)

      _ ->
        open = :gb_sets.add({neigh_cost + heuristic.(neigh), -neigh_cost, neigh}, open)
        astar_expand(neighs, parent, cost, open, ctx, Map.put(best, neigh, {parent, neigh_cost}))
    end
  end

  defp target_fun(target) when is_function(target, 1), do: target
  defp target_fun(target), do: &(&1 === target)

  @doc """
  Returns the four orthogonal neighbors of a coordinate, in the order north,
  south, west, east.

      iex> AdventOfCode.Grid.cardinal4({1, 1})
      [{1, 0}, {1, 2}, {0, 1}, {2, 1}]
  """
  def cardinal4(xy) do
    [
      translate(xy, :n),
      translate(xy, :s),
      translate(xy, :w),
      translate(xy, :e)
    ]
  end

  @doc """
  Returns the eight neighbors of a coordinate, diagonals included, in the order
  north, north west, north east, south, south east, south west, west, east.

      iex> AdventOfCode.Grid.cardinal8({0, 0})
      [{0, -1}, {-1, -1}, {1, -1}, {0, 1}, {1, 1}, {-1, 1}, {-1, 0}, {1, 0}]
  """
  def cardinal8(xy) do
    [
      translate(xy, :n),
      translate(xy, :nw),
      translate(xy, :ne),
      translate(xy, :s),
      translate(xy, :se),
      translate(xy, :sw),
      translate(xy, :w),
      translate(xy, :e)
    ]
  end

  @doc """
  Returns the coordinates among `cardinal4/1` that are keys of the grid, in the
  same order.

  When a predicate is given, only the coordinates whose value in the grid passes
  the predicate are returned.

      iex> grid = %{{1, 0} => :wall, {0, 1} => :floor, {1, 1} => :floor, {2, 1} => :floor}
      iex> AdventOfCode.Grid.neighbors4(grid, {1, 1})
      [{1, 0}, {0, 1}, {2, 1}]
      iex> AdventOfCode.Grid.neighbors4(grid, {1, 1}, &(&1 == :floor))
      [{0, 1}, {2, 1}]
  """
  def neighbors4(grid, xy) do
    xy |> cardinal4() |> Enum.filter(&Map.has_key?(grid, &1))
  end

  def neighbors4(grid, xy, predicate) do
    xy |> cardinal4() |> filter_neighbors(grid, predicate)
  end

  @doc """
  Returns the coordinates among `cardinal8/1` that are keys of the grid, in the
  same order.

  When a predicate is given, only the coordinates whose value in the grid passes
  the predicate are returned.

      iex> grid = %{{0, 0} => :wall, {1, 0} => :floor, {1, 1} => :floor, {2, 2} => :floor}
      iex> AdventOfCode.Grid.neighbors8(grid, {1, 1})
      [{1, 0}, {0, 0}, {2, 2}]
      iex> AdventOfCode.Grid.neighbors8(grid, {1, 1}, &(&1 == :floor))
      [{1, 0}, {2, 2}]
  """
  def neighbors8(grid, xy) do
    xy |> cardinal8() |> Enum.filter(&Map.has_key?(grid, &1))
  end

  def neighbors8(grid, xy, predicate) do
    xy |> cardinal8() |> filter_neighbors(grid, predicate)
  end

  defp filter_neighbors(coords, grid, predicate) do
    Enum.filter(coords, fn xy ->
      case Map.fetch(grid, xy) do
        {:ok, value} -> predicate.(value)
        :error -> false
      end
    end)
  end

  @doc """
  Returns the list of direction atoms for `4` (cardinal directions) or `8`
  (diagonals included), in the format accepted by `translate/3`.
  """
  def directions(4), do: [:n, :s, :w, :e]
  def directions(8), do: [:n, :s, :w, :e, :ne, :nw, :se, :sw]

  @doc """
  Moves a coordinate `n` cells in the given direction. `n` defaults to 1.

      iex> AdventOfCode.Grid.translate({2, 3}, :n)
      {2, 2}
      iex> AdventOfCode.Grid.translate({2, 3}, :se, 2)
      {4, 5}
  """
  def translate(xy, direction, n \\ 1)
  def translate({x, y}, :n, n), do: {x, y - n}
  def translate({x, y}, :ne, n), do: {x + n, y - n}
  def translate({x, y}, :nw, n), do: {x - n, y - n}
  def translate({x, y}, :s, n), do: {x, y + n}
  def translate({x, y}, :se, n), do: {x + n, y + n}
  def translate({x, y}, :sw, n), do: {x - n, y + n}
  def translate({x, y}, :w, n), do: {x - n, y}
  def translate({x, y}, :e, n), do: {x + n, y}

  @doc """
  Returns the cardinal direction a quarter turn clockwise from the given one.

      iex> AdventOfCode.Grid.rotate_clockwise(:n)
      :e
  """
  def rotate_clockwise(:n), do: :e
  def rotate_clockwise(:e), do: :s
  def rotate_clockwise(:s), do: :w
  def rotate_clockwise(:w), do: :n

  @doc """
  Returns the cardinal direction a quarter turn counter clockwise from the given
  one.

      iex> AdventOfCode.Grid.rotate_counter_clockwise(:n)
      :w
  """
  def rotate_counter_clockwise(:n), do: :w
  def rotate_counter_clockwise(:w), do: :s
  def rotate_counter_clockwise(:s), do: :e
  def rotate_counter_clockwise(:e), do: :n

  @doc """
  Returns the cardinal direction opposite to the given one.

      iex> AdventOfCode.Grid.opposite(:w)
      :e
  """
  def opposite(:n), do: :s
  def opposite(:w), do: :e
  def opposite(:s), do: :n
  def opposite(:e), do: :w

  @doc """
  Returns the cardinal direction to go from a coordinate to an orthogonally
  adjacent one.

  Raises a `FunctionClauseError` when the two coordinates are not orthogonally
  adjacent.

      iex> AdventOfCode.Grid.which_direction({1, 1}, {1, 0})
      :n
  """
  def which_direction({x1, y}, {x2, y}) when x2 == x1 - 1, do: :w
  def which_direction({x1, y}, {x2, y}) when x2 == x1 + 1, do: :e
  def which_direction({x, y1}, {x, y2}) when y2 == y1 - 1, do: :n
  def which_direction({x, y1}, {x, y2}) when y2 == y1 + 1, do: :s
end
