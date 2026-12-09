defmodule AdventOfCode.Solutions.Y26.Day09 do
  alias AoC.Input
  alias AdventOfCode.Grid

  def parse(input, _part) do
    {grid, _, _} =
      Grid.parse_lines(Input.stream!(input, trim: true), fn char ->
        {:ok, <<char>>}
      end)

    grid
  end

  def part_one(grid) do
    grid

    grid = fill_grid(grid)

Grid.print(grid)

    Enum.reduce(grid, 0, fn
      {xy, "."}, acc -> acc
      {xy, "#"}, acc -> acc
      {xy, v}, acc -> acc + printer_time(v, xy)
    end)
  end

  defp fill_grid(grid) do
    {grid, updated?} =
      Enum.reduce(grid, {grid, _updated? = false}, fn
        {xy, "."}, {grid, up?} ->
          case deduce_tile(grid, xy) do
            "." -> {grid, up?}
            v -> {Map.put(grid, xy, v), _updated? = true}
          end

        _, acc ->
          acc
      end)

    if updated? do
      fill_grid(grid)
    else
      grid
    end
  end

  def position_factor({x, y}) do
    1 + 1000 * x + y
  end

  def printer_time(shape, xy) do
    base =
      case shape do
        "|" -> 2
        "-" -> 3
        "F" -> 5
        "7" -> 7
        "L" -> 11
        "J" -> 13
      end

    base * position_factor(xy)
  end

  def deduce_tile(grid, xy) do
    north = Map.get(grid, Grid.translate(xy, :n)) |> connection(:s)
    south = Map.get(grid, Grid.translate(xy, :s)) |> connection(:n)
    west = Map.get(grid, Grid.translate(xy, :w)) |> connection(:e)
    east = Map.get(grid, Grid.translate(xy, :e)) |> connection(:w)

    case {north, south, west, east} do
      {true, true, _, _} -> "|"
      {_, _, true, true} -> "-"
      {_, true, _, true} -> "F"
      {_, true, true, _} -> "7"
      {true, _, _, true} -> "L"
      {true, _, true, _} -> "J"
      {_, _, :blocked, :blocked} -> "|"
      {:blocked, :blocked, _, _} -> "-"
      {:blocked, _, :blocked, _} -> "F"
      {:blocked, _, _, :blocked} -> "7"
      {_, :blocked, :blocked, _} -> "L"
      {_, :blocked, _, :blocked} -> "J"
      _ -> "."
    end
  end

  # connection can be a boolean or a :blocked or :unknown
  defp connection(nil, _), do: :blocked
  defp connection("#", _), do: :blocked
  defp connection(".", _), do: :unknown
  defp connection("F", dir), do: if(dir == :s or dir == :e, do: true, else: :blocked)
  defp connection("7", dir), do: if(dir == :s or dir == :w, do: true, else: :blocked)
  defp connection("-", dir), do: if(dir == :e or dir == :w, do: true, else: :blocked)
  defp connection("|", dir), do: if(dir == :n or dir == :s, do: true, else: :blocked)
  defp connection("L", dir), do: if(dir == :n or dir == :e, do: true, else: :blocked)
  defp connection("J", dir), do: if(dir == :n or dir == :w, do: true, else: :blocked)

  # def part_two(problem) do
  #   problem
  # end
end
