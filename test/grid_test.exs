defmodule AdventOfCode.GridTest do
  alias AdventOfCode.Grid
  use ExUnit.Case, async: true

  doctest AdventOfCode.Grid

  @maze ~S"""
  S.#....
  .##.##.
  ....#E.
  """

  defp maze do
    {grid, _, _} =
      @maze
      |> String.split("\n")
      |> Grid.parse_lines(fn
        ?# -> :ignore
        c -> {:ok, c}
      end)

    grid
  end

  defp maze_neighs(grid) do
    fn xy -> xy |> Grid.cardinal4() |> Enum.filter(&Map.has_key?(grid, &1)) end
  end

  defp weighted(edges) do
    fn node -> Map.get(edges, node, []) end
  end

  describe "parse_lines" do
    test "merges a keyword list returned by the parser into the meta" do
      assert {_, _, %{start: {1, 0}}} =
               Grid.parse_lines([".S."], fn
                 xy, ?S -> {:ok, :floor, start: xy}
                 _, ?. -> {:ok, :floor}
               end)
    end

    test "applies a function returned by the parser to the meta" do
      assert {grid, _, %{bots: bots}} =
               Grid.parse_lines(["@.", ".@"], fn
                 xy, ?@ -> {:ok, :floor, &Map.update(&1, :bots, [xy], fn bots -> [xy | bots] end)}
                 _, ?. -> {:ok, :floor}
               end)

      assert [{0, 0}, {1, 1}] = Enum.sort(bots)
      assert %{{0, 0} => :floor, {1, 0} => :floor, {0, 1} => :floor, {1, 1} => :floor} == grid
    end
  end

  describe "min and max coordinates" do
    test "return the coordinate values of a single coordinate list" do
      assert -7 == Grid.min_x([{-7, 2}])
      assert -7 == Grid.max_x([{-7, 2}])
      assert 2 == Grid.min_y([{-7, 2}])
      assert 2 == Grid.max_y([{-7, 2}])
    end

    test "return the coordinate values of a single cell grid" do
      grid = %{{-7, 2} => :floor}
      assert -7 == Grid.min_x(grid)
      assert -7 == Grid.max_x(grid)
      assert 2 == Grid.min_y(grid)
      assert 2 == Grid.max_y(grid)
    end
  end

  describe "bfs_path" do
    test "returns the shortest path from start to target, both included" do
      grid = maze()
      assert {:ok, path} = Grid.bfs_path({0, 0}, {5, 2}, maze_neighs(grid))

      assert [{0, 0} | _] = path
      assert {5, 2} = List.last(path)
      assert 14 = length(path)

      path
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.each(fn [a, b] -> assert b in Grid.cardinal4(a) end)
    end

    test "accepts a predicate as the target" do
      grid = maze()
      assert {:ok, path} = Grid.bfs_path({0, 0}, &(Map.get(grid, &1) == ?E), maze_neighs(grid))
      assert {5, 2} = List.last(path)
    end

    test "returns the start alone when it is the target" do
      assert {:ok, [{0, 0}]} = Grid.bfs_path({0, 0}, {0, 0}, maze_neighs(maze()))
    end

    test "returns an error when the target cannot be reached" do
      assert {:error, :no_path} = Grid.bfs_path({0, 0}, {10, 10}, maze_neighs(maze()))
    end
  end

  describe "bfs_distance" do
    test "returns the number of steps to the target" do
      assert {:ok, 13} = Grid.bfs_distance({0, 0}, {5, 2}, maze_neighs(maze()))
    end

    test "accepts a predicate as the target" do
      grid = maze()
      assert {:ok, 13} = Grid.bfs_distance({0, 0}, &(Map.get(grid, &1) == ?E), maze_neighs(grid))
    end

    test "returns zero when the start is the target" do
      assert {:ok, 0} = Grid.bfs_distance({0, 0}, {0, 0}, maze_neighs(maze()))
    end

    test "returns an error when the target cannot be reached" do
      assert {:error, :no_path} = Grid.bfs_distance({0, 0}, {10, 10}, maze_neighs(maze()))
    end
  end

  describe "bfs_reachable" do
    test "returns the distance to every reachable node, start included" do
      grid = maze()
      reachable = Grid.bfs_reachable({0, 0}, maze_neighs(grid))

      assert map_size(grid) == map_size(reachable)
      assert 0 = Map.fetch!(reachable, {0, 0})
      assert 1 = Map.fetch!(reachable, {1, 0})
      assert 13 = Map.fetch!(reachable, {5, 2})
    end

    test "excludes nodes that cannot be reached" do
      neighs = weighted(%{a: [:b], b: [:a], c: [:a]})
      assert %{a: 0, b: 1} == Grid.bfs_reachable(:a, neighs)
    end
  end

  describe "dijkstra" do
    test "prefers the cheaper path over the one with fewer steps" do
      neighs = weighted(%{a: [b: 10, c: 1], c: [d: 1], d: [b: 1]})
      assert {:ok, 3} = Grid.dijkstra(:a, :b, neighs)
    end

    test "lowers the cost of a node already discovered with a higher cost" do
      neighs = weighted(%{a: [b: 5, c: 1], c: [b: 1], b: [t: 1]})
      assert {:ok, 3} = Grid.dijkstra(:a, :t, neighs)
    end

    test "accepts a predicate as the target" do
      neighs = weighted(%{a: [b: 2, c: 1], b: [t1: 1], c: [t2: 5]})
      assert {:ok, 3} = Grid.dijkstra(:a, &(&1 in [:t1, :t2]), neighs)
    end

    test "returns zero when the start is the target" do
      assert {:ok, 0} = Grid.dijkstra(:a, :a, weighted(%{a: [b: 1]}))
    end

    test "returns an error when the target cannot be reached" do
      assert {:error, :no_path} = Grid.dijkstra(:a, :z, weighted(%{a: [b: 1], b: [a: 1]}))
    end
  end

  describe "astar_distance" do
    test "finds the cheapest path when the heuristic underestimates" do
      neighs = weighted(%{a: [b: 10, c: 1], c: [d: 1], d: [b: 1]})
      heuristic = fn node -> Map.fetch!(%{a: 3, b: 0, c: 2, d: 1}, node) end
      assert {:ok, 3} = Grid.astar_distance(:a, :b, neighs, heuristic)
    end

    test "explores the node with the lowest estimate first" do
      neighs = weighted(%{a: [b: 1, c: 1], b: [t1: 1], c: [t2: 1]})
      heuristic = fn node -> Map.fetch!(%{a: 2, b: 100, c: 1, t1: 0, t2: 0}, node) end
      target = fn node -> send(self(), {:visited, node}) && node in [:t1, :t2] end

      assert {:ok, 2} = Grid.astar_distance(:a, target, neighs, heuristic)
      refute_received {:visited, :b}
    end

    test "returns an error when the target cannot be reached" do
      neighs = weighted(%{a: [b: 1], b: [a: 1]})
      assert {:error, :no_path} = Grid.astar_distance(:a, :z, neighs, fn _ -> 0 end)
    end
  end

  describe "astar_path" do
    test "returns the cheapest path from start to target, both included" do
      neighs = weighted(%{a: [b: 10, c: 1], c: [d: 1], d: [b: 1]})
      heuristic = fn node -> Map.fetch!(%{a: 3, b: 0, c: 2, d: 1}, node) end
      assert {:ok, [:a, :c, :d, :b]} = Grid.astar_path(:a, :b, neighs, heuristic)
    end

    test "follows zero cost steps back to the start" do
      neighs = weighted(%{a: [b: 0], b: [c: 0], c: [t: 1]})
      assert {:ok, [:a, :b, :c, :t]} = Grid.astar_path(:a, :t, neighs, fn _ -> 0 end)
    end

    test "returns the start alone when the start is the target" do
      assert {:ok, [:a]} = Grid.astar_path(:a, :a, weighted(%{a: [b: 1]}), fn _ -> 0 end)
    end

    test "returns an error when the target cannot be reached" do
      neighs = weighted(%{a: [b: 1], b: [a: 1]})
      assert {:error, :no_path} = Grid.astar_path(:a, :z, neighs, fn _ -> 0 end)
    end
  end

  describe "neighbors4" do
    test "passes nil values to the predicate and skips missing keys" do
      grid = %{{1, 0} => nil, {1, 1} => :floor}
      assert [{1, 0}] == Grid.neighbors4(grid, {1, 1}, &is_nil/1)
    end
  end

  describe "neighbors8" do
    test "passes nil values to the predicate and skips missing keys" do
      grid = %{{0, 0} => nil, {1, 1} => :floor}
      assert [{0, 0}] == Grid.neighbors8(grid, {1, 1}, &is_nil/1)
    end
  end
end
