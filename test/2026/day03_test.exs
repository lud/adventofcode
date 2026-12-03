defmodule AdventOfCode.Solutions.Y26.Day03Test do
  alias AoC.Input, warn: false
  alias AdventOfCode.Solutions.Y26.Day03, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem])
  end

  test "part one example" do
    input = ~S"""
    #...#
    .....
    .....
    .....
    #...#
    """

    assert 1 == solve(input, :part_one)

    input = ~S"""
    .#..#
    .....
    .....
    .#..#
    .....
    """

    assert 1 == solve(input, :part_one)

    input = ~S"""
    #####
    #####
    #####
    #####
    #####
    """

    assert 30 == solve(input, :part_one)
  end

  @part_one_solution 405

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 3, :part_one)
  end

  test "part two example" do
    input = ~S"""
    .#...
    ....#
    .....
    #....
    ...#.
    """

    assert 1 == solve(input, :part_two)

    input = ~S"""
    #..#..#
    .......
    .......
    #..#..#
    .......
    .......
    #..#..#
    """

    assert 6 == solve(input, :part_two)

    input = ~S"""
    #######
    #######
    #######
    #######
    #######
    #######
    #######
    """

    assert 196 == solve(input, :part_two)
  end

  @part_two_solution 2433

  test "part two solution" do
    assert {:ok, @part_two_solution} == AoC.run(2026, 3, :part_two)
  end
end
