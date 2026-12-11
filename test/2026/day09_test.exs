defmodule AdventOfCode.Solutions.Y26.Day09Test do
  alias AdventOfCode.Solutions.Y26.Day09, as: Solution, warn: false
  alias AoC.Input, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem])
  end

  defp parse_grid(input) do
    input
    |> Input.as_file()
    |> Solution.parse(:part_one)
  end

  test "part one example" do
    input = ~S"""
    ...#..
    ......
    F...F.
    L..7..
    ......
    ...#..
    """

    assert 290_521 == solve(input, :part_one)
  end

  test "part one example - tiny mainboard" do
    input = ~S"""
    F-7
    |#|
    L-J
    """

    assert 50_104 == solve(input, :part_one)
  end

  test "part one example - larger mainboard" do
    input = ~S"""
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
    """

    assert 1_853_455 == solve(input, :part_one)
  end

  test "part one example - position factor" do
    assert 1 == Solution.position_factor({0, 0})
    assert 2026 == Solution.position_factor({2, 25})
  end

  test "part one example - print time" do
    assert 26_338 == Solution.printer_time("J", {2, 25})
  end

  test "part one example - deduce tile" do
    grid =
      ~S"""
      F.7#..
      ......
      F...F.
      L..7..
      ......
      ...#..
      """
      |> parse_grid()

    assert {"-", {2, 0}, {0, 0}} == Solution.deduce_tile(grid, {1, 0})

    grid =
      ~S"""
      ...#..
      ......
      F...F.
      L..7..
      ......
      ...#..
      """
      |> parse_grid()

    assert {"F", {0, 1}, {1, 0}} == Solution.deduce_tile(grid, {0, 0})

    assert {"7", {2, 1}, {1, 0}} == Solution.deduce_tile(grid, {2, 0})

    grid =
      ~S"""
      F.7#..
      ......
      F...F.
      L..7..
      ......
      ...#..
      """
      |> parse_grid()

    assert {"-", {2, 0}, {0, 0}} == Solution.deduce_tile(grid, {1, 0})

    grid =
      ~S"""
      F-7#F7
      L.....
      F..JF.
      L..7..
      F.....
      L-J#LJ
      """
      |> parse_grid()

    assert "." == Solution.deduce_tile(grid, {1, 1})
  end

  @part_one_solution 8_037_864_807

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 9, :part_one)
  end

  @tag :skip
  test "part two example" do
    input = ~S"""
    F-7#F7
    L.....
    F..JF.
    L..7..
    F.....
    L-J#LJ
    """

    assert 662_985 == solve(input, :part_two)
  end

  @tag :skip
  test "part two example - larger mainboard" do
    input = ~S"""
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
    """

    assert 2_663_193 == solve(input, :part_two)
  end

  # @part_two_solution CHANGE_ME
  #
  # test "part two solution" do
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 9, :part_two)
  # end
end
