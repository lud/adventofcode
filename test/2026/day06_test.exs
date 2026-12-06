defmodule AdventOfCode.Solutions.Y26.Day06Test do
  alias AoC.Input, warn: false
  alias AdventOfCode.Solutions.Y26.Day06, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part, args \\ []) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem | args])
  end

  test "part one example" do
    input = ~S"""
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """

    assert 6 == solve(input, :part_one)
  end

  @part_one_solution 1555

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 6, :part_one)
  end

  test "part two example" do
    input = ~S"""
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """

    assert "12,22" ==
             solve(input, :part_two, [
               _positions = %{1 => {11, 20}, 2 => {10, 22}, 3 => {12, 20}},
               _target = 7
             ])
  end

  # @part_two_solution CHANGE_ME
  #
  # test "part two solution" do
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 6, :part_two)
  # end
end
