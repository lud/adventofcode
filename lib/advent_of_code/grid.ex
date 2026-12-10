defmodule AdventOfCode.Grid do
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

  def min_x(list) when is_list(list), do: Enum.reduce(list, &min_x/2)
  def min_x(map) when is_map(map), do: map |> Map.keys() |> min_x()

  def max_x(map) when is_map(map), do: map |> Map.keys() |> max_x()
  def max_x(list) when is_list(list), do: Enum.reduce(list, &max_x/2)

  def min_y(map) when is_map(map), do: map |> Map.keys() |> min_y()
  def min_y(list) when is_list(list), do: Enum.reduce(list, &min_y/2)

  def max_y(map) when is_map(map), do: map |> Map.keys() |> max_y()
  def max_y(list) when is_list(list), do: Enum.reduce(list, &max_y/2)

  def max_x({a, _}, {b, _}), do: max(a, b)
  def max_x({a, _}, b) when is_integer(b), do: max(a, b)
  def min_x({a, _}, {b, _}), do: min(a, b)
  def min_x({a, _}, b) when is_integer(b), do: min(a, b)
  def max_y({_, a}, {_, b}), do: max(a, b)
  def max_y({_, a}, b) when is_integer(b), do: max(a, b)
  def min_y({_, a}, {_, b}), do: min(a, b)
  def min_y({_, a}, b) when is_integer(b), do: min(a, b)

  @doc """
  Returns {min_x, max_x, min_y, max_y} for the given map.

      {xa, xo, ya, yo} = Grid.bounds(grid)
  """
  def bounds(map) when map_size(map) == 1 do
    [{x, y}] = Map.keys(map)
    {x, x, y, y}
  end

  def bounds(map) when is_map(map) do
    keys = Map.keys(map)
    {min_x(keys), max_x(keys), min_y(keys), max_y(keys)}
  end

  @deprecated "use format/2"
  def format_map(map, print_char \\ &self_char/1) do
    format(map, print_char)
  end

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

  @deprecated "use print/2"
  def print_map(map, print_char \\ &self_char/1) do
    print(map, print_char)
  end

  def print(grid, print_char \\ &self_char/1) do
    IO.puts(format(grid, print_char))

    grid
  end

  defp self_char(nil), do: " "
  defp self_char(<<a>>), do: a

  def bfs_path(start, target, get_neighs) do
    case bfs(start, target_fun(target), get_neighs) do
      {:found, node, seen} -> {:ok, unwind_path(seen, node, [])}
      {:exhausted, _seen} -> {:error, :no_path}
    end
  end

  def bfs_distance(start, target, get_neighs) do
    case bfs(start, target_fun(target), get_neighs) do
      {:found, node, seen} -> {:ok, seen |> Map.fetch!(node) |> elem(1)}
      {:exhausted, _seen} -> {:error, :no_path}
    end
  end

  def bfs_reachable(start, get_neighs) do
    {:exhausted, seen} = bfs(start, fn _ -> false end, get_neighs)
    Map.new(seen, fn {node, {_parent, dist}} -> {node, dist} end)
  end

  defp bfs(start, target?, get_neighs) do
    seen = %{start => {:root, 0}}

    if target?.(start),
      do: {:found, start, seen},
      else: bfs_loop(:queue.from_list([{start, 0}]), {target?, get_neighs}, seen)
  end

  defp bfs_loop(queue, {_, get_neighs} = ctx, seen) do
    case :queue.out(queue) do
      {:empty, _} -> {:exhausted, seen}
      {{:value, {node, dist}}, queue} -> bfs_expand(get_neighs.(node), node, dist + 1, queue, ctx, seen)
    end
  end

  defp bfs_expand([], _parent, _dist, queue, ctx, seen) do
    bfs_loop(queue, ctx, seen)
  end

  defp bfs_expand([node | nodes], parent, dist, queue, ctx, seen) when is_map_key(seen, node) do
    bfs_expand(nodes, parent, dist, queue, ctx, seen)
  end

  defp bfs_expand([node | nodes], parent, dist, queue, {target?, _} = ctx, seen) do
    seen = Map.put(seen, node, {parent, dist})

    if target?.(node),
      do: {:found, node, seen},
      else: bfs_expand(nodes, parent, dist, :queue.in({node, dist}, queue), ctx, seen)
  end

  defp unwind_path(seen, node, acc) do
    case Map.fetch!(seen, node) do
      {_, 0} -> [node | acc]
      {parent, _} -> unwind_path(seen, parent, [node | acc])
    end
  end

  def dijkstra(start, target, get_neighs) do
    astar(start, target, get_neighs, fn _ -> 0 end)
  end

  def astar(start, target, get_neighs, heuristic) do
    open = :gb_sets.singleton({heuristic.(start), 0, start})
    astar_loop(open, {target_fun(target), get_neighs, heuristic}, %{start => 0})
  end

  defp astar_loop(open, {target?, get_neighs, heuristic} = ctx, best) do
    if :gb_sets.is_empty(open) do
      {:error, :no_path}
    else
      {{_estimate, neg_cost, node}, open} = :gb_sets.take_smallest(open)
      cost = -neg_cost

      cond do
        cost > Map.fetch!(best, node) ->
          astar_loop(open, ctx, best)

        target?.(node) ->
          {:ok, cost}

        true ->
          {open, best} =
            Enum.reduce(get_neighs.(node), {open, best}, fn {neigh, step_cost}, {open, best} = acc ->
              neigh_cost = cost + step_cost

              case best do
                %{^neigh => known} when known <= neigh_cost ->
                  acc

                _ ->
                  open = :gb_sets.add({neigh_cost + heuristic.(neigh), -neigh_cost, neigh}, open)
                  {open, Map.put(best, neigh, neigh_cost)}
              end
            end)

          astar_loop(open, ctx, best)
      end
    end
  end

  defp target_fun(target) when is_function(target, 1), do: target
  defp target_fun(target), do: &(&1 === target)

  def cardinal4(xy) do
    [
      translate(xy, :n),
      translate(xy, :s),
      translate(xy, :w),
      translate(xy, :e)
    ]
  end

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

  def directions(4), do: [:n, :s, :w, :e]
  def directions(8), do: [:n, :s, :w, :e, :ne, :nw, :se, :sw]

  def translate(xy, direction, n \\ 1)
  def translate({x, y}, :n, n), do: {x, y - n}
  def translate({x, y}, :ne, n), do: {x + n, y - n}
  def translate({x, y}, :nw, n), do: {x - n, y - n}
  def translate({x, y}, :s, n), do: {x, y + n}
  def translate({x, y}, :se, n), do: {x + n, y + n}
  def translate({x, y}, :sw, n), do: {x - n, y + n}
  def translate({x, y}, :w, n), do: {x - n, y}
  def translate({x, y}, :e, n), do: {x + n, y}

  def rotate_clockwise(:n), do: :e
  def rotate_clockwise(:e), do: :s
  def rotate_clockwise(:s), do: :w
  def rotate_clockwise(:w), do: :n
  def rotate_counter_clockwise(:n), do: :w
  def rotate_counter_clockwise(:w), do: :s
  def rotate_counter_clockwise(:s), do: :e
  def rotate_counter_clockwise(:e), do: :n
  def opposite(:n), do: :s
  def opposite(:w), do: :e
  def opposite(:s), do: :n
  def opposite(:e), do: :w

  def which_direction({x1, y}, {x2, y}) when x2 == x1 - 1, do: :w
  def which_direction({x1, y}, {x2, y}) when x2 == x1 + 1, do: :e
  def which_direction({x, y1}, {x, y2}) when y2 == y1 - 1, do: :n
  def which_direction({x, y1}, {x, y2}) when y2 == y1 + 1, do: :s
end
