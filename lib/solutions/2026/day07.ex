defmodule AdventOfCode.Solutions.Y26.Day07 do
  alias AoC.Input

  def parse(input, _part) do
    input
    |> Input.stream!(trim: true)
    |> Enum.map(&parse_line/1)
  end

  defp parse_line(line) do
    regexes = [
      ~r/^([A-Z]+) (is at) (\d+),(\d+)$/,
      ~r/^([A-Z]+) (is between) ([A-Z]+) and ([A-Z]+)$/,
      ~r/^([A-Z]+) (is) ([+-]\d+),([+-]\d+) from ([A-Z]+)$/
    ]

    regexes
    |> Enum.find_value(&Regex.run(&1, line, capture: :all_but_first))
    |> case do
      [name, "is at", rawx, rawy] -> {:xy, name, [], {String.to_integer(rawx), String.to_integer(rawy)}}
      [name, "is", rawx, rawy, dep] -> {:offset, name, [dep], {String.to_integer(rawx), String.to_integer(rawy)}}
      [name, "is between", dep1, dep2] -> {:halfway, name, [dep1, dep2], nil}
    end
  end

  defp parse_coords(raw) do
    [rawx, rawy] = String.split(raw, ",", parts: 2)
    {String.to_integer(rawx), String.to_integer(rawy)}
  end

  # def part_one(entries) do
  #   index = compute_index(entries, fn index -> Map.has_key?(index, "SHOVEL") end)
  #   {x, y} = Map.fetch!(index, "SHOVEL")
  #   "#{x},#{y}"
  # end

  def part_one(entries) do
    solve(entries, "SHOVEL")
  end

  def part_two(entries) do
    solve(entries, "X")
  end

  defp solve(entries, target) do
    # keep all keys and dependencies because some dependencies do not appear as keys
    # use "Real" type because the solver needs half integers
    declarations =
      entries
      |> Enum.flat_map(fn {_kind, name, deps, _val} -> [name | deps] end)
      |> Enum.uniq()
      |> Enum.map(&"(declare-const #{&1}_x Real)\n(declare-const #{&1}_y Real)\n")

    definitions =
      [
        declarations,
        Enum.map(entries, &entry_to_z3def/1),
        """
        (check-sat)
        (get-value (#{target}_x #{target}_y))
        """
      ]

    z3 = System.find_executable("z3")
    port = Port.open({:spawn_executable, z3}, [:binary, args: ["-in"]])
    send(port, {self(), {:command, definitions}})

    {x, y} = receive_result(port)
    true = Port.close(port)
    "#{x},#{y}"
  end

  defp entry_to_z3def({:xy, name, [], {x, y}}) do
    """
    (assert (= #{name}_x #{x}))
    (assert (= #{name}_y #{y}))
    """
  end

  defp entry_to_z3def({:halfway, mid, [left, right], nil}) do
    # left X plus right X is equal to twice middle X
    """
    (assert (= (* 2 #{mid}_x) (+ #{left}_x #{right}_x)))
    (assert (= (* 2 #{mid}_y) (+ #{left}_y #{right}_y)))
    """
  end

  defp entry_to_z3def({:offset, name, [dep], {dx, dy}}) do
    """
    (assert (= #{name}_x (+ #{dep}_x #{dx})))
    (assert (= #{name}_y (+ #{dep}_y #{dy})))
    """
  end

  defp receive_result(port) do
    receive do
      {^port, {:data, "sat\n"}} -> receive_result(port)
      {^port, {:data, "sat\n" <> result}} -> parse_result(result)
      {^port, {:data, result}} -> parse_result(result)
      other -> other |> dbg()
    end
  end

  defp parse_result(result) do
    String.trim(result)
    |> String.replace(~r/(\(|\))/, "")
    |> String.split("\n", trim: true)
    |> Enum.map(fn kv ->
      [_, v] = String.split(kv, " ", parts: 2, trim: true) |> dbg()
      {n, ".0"} = Integer.parse(v)
      n
    end)
    |> case(do: ([x, y] -> {x, y}))
    |> dbg()
  end
end
