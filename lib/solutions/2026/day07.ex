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

  def part_one(entries) do
    index = compute_index(entries, fn index -> Map.has_key?(index, "SHOVEL") end)
    {x, y} = Map.fetch!(index, "SHOVEL")
    "#{x},#{y}"
  end

  def part_two(entries) do
    entries = dealias(entries)
    index = compute_index(entries, fn index -> Map.has_key?(index, "X") end)
    {:ok, {x, y}} = Map.fetch(index, "X")
    "#{x},#{y}"
  end

  defp dealias(entries) do
    # mutiple entries can point to a same alias, but we go multiple rounds so
    # that will be sorted out. Example:
    #
    # A is similar to B
    # B is similar to C
    #
    # all occurences of A will be defined as B
    # all occurences of B will be defined as C
    #
    # next round B being similar to C will be detected again

    aliasmap = build_alias_map(Enum.sort(entries), %{})
    new_entries = Enum.sort(Enum.map(entries, &replace_aliases(&1, aliasmap)))

    if new_entries == entries do
      new_entries
    else
      IO.puts("diff")
      dbg(new_entries -- entries)
      dealias(new_entries)
    end
  end

  defp build_alias_map([h | t], map) do
    {h_kind, h_name, h_deps, h_pos} = h

    aliases = Enum.filter(t, fn {kind, name, deps, pos} -> kind == h_kind and deps == h_deps and pos == h_pos end)

    case aliases do
      [] -> build_alias_map(t, map)
      [{_, single_name, _, _}] -> build_alias_map(t, Map.put(map, h_name, single_name))
    end
  end

  defp build_alias_map([], map) do
    map
  end

  defp replace_aliases({kind, name, deps, val} = entry, aliases) do
    name = Map.get(aliases, name, name)
    deps = Enum.map(deps, &Map.get(aliases, &1, &1))
    _next = {kind, name, deps, val}
  end

  # Some lines talk about dependencies multiple times. For instance:
  #
  #     DVSB is between JT and MWCQN
  #     DVSB is between PS and KJTGQN
  #
  # So each entry can give information. we will only remove an entry when all
  # it's operands (name and deps) are computed.
  #
  # We will stop computation if stop_condition is met or if a round did not add
  # any new index key
  defp compute_index(entries, stop_condition) do
    compute_index(entries, _index = %{}, stop_condition)
  end

  defp compute_index(entries, index, stop_condition) do
    {rest_entries, new_index} = compute_round(entries, index)

    if dbg(stop_condition.(index)) or dbg(new_index == index) do
      dbg(Enum.sort_by(rest_entries, &elem(&1, 1)), limit: :infinity)
      IO.puts("unknowns: #{inspect(length(rest_entries))}")
      index
    else
      compute_index(rest_entries, new_index, stop_condition)
    end
  end

  defp compute_round(entries, index) do
    Enum.flat_map_reduce(entries, index, fn entry, index ->
      case compute_once(entry, index) do
        {:keep, index} -> {[entry], index}
        {:done, index} -> {[], index}
      end
    end)
  end

  defp compute_once({:xy, name, [], xy}, index) do
    {:done, put_computed(index, name, xy)}
  end

  defp compute_once({:offset, left_name, [right_name], offset}, index) do
    left = Map.get(index, left_name)
    right = Map.get(index, right_name)

    case {left, right} do
      {{_, _}, {_, _}} ->
        IO.puts("already found offset")
        {:done, index}

      {nil, {_, _} = rightxy} ->
        {:done, put_computed(index, left_name, offset(rightxy, offset))}

      {{_, _} = leftxy, nil} ->
        {:done, put_computed(index, right_name, offset(leftxy, negate(offset)))}

      _ ->
        {:keep, index}
    end
  end

  # this one is the trick in this problem. any one from name/dep1/dep2 can be
  # found if we have the other 2.
  defp compute_once({:halfway, mid_name, [left_name, right_name], nil}, index) do
    left = Map.get(index, left_name)
    mid = Map.get(index, mid_name)
    right = Map.get(index, right_name)

    case {left, mid, right} do
      {{_, _}, {_, _}, {_, _}} ->
        raise "all found"

      {nil, {_, _} = midxy, {_, _} = rightxy} ->
        offset = to_offset(rightxy, midxy)
        leftxy = offset(midxy, offset) |> dbg()
        {:done, put_computed(index, left_name, leftxy)}

      {{_, _} = leftxy, nil, {_, _} = rightxy} ->
        midxy = halfway(leftxy, rightxy)
        {:done, put_computed(index, mid_name, midxy)}

      {{_, _} = leftxy, {_, _} = midxy, nil} ->
        offset = to_offset(leftxy, midxy)
        rightxy = offset(midxy, offset)
        {:done, put_computed(index, right_name, rightxy)}

      {nil, nil, {_, _}} ->
        {:keep, index}

      {{_, _}, nil, nil} ->
        {:keep, index}

      {nil, {_, _}, nil} ->
        {:keep, index}

      {nil, nil, nil} ->
        {:keep, index}
    end
  end

  defp negate({x, y}), do: {-x, -y}

  defp put_computed(map, k, v) do
    IO.puts("computed #{k}")
    Map.put(map, k, v)
  end

  defp to_offset({fromx, fromy}, {tox, toy}) do
    {tox - fromx, toy - fromy}
  end

  def offset({x, y}, {addx, addy}), do: {x + addx, y + addy}

  def halfway({xa, ya}, {xo, yo}) do
    addx = div(xo - xa, 2)
    0 = rem(xo - xa, 2)

    addy = div(yo - ya, 2)
    0 = rem(yo - ya, 2)

    offset({xa, ya}, {addx, addy})
  end
end
