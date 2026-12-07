defmodule AdventOfCode.Solutions.Y26.Day07Test do
  alias AoC.Input, warn: false
  alias AdventOfCode.Solutions.Y26.Day07, as: Solution, warn: false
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
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    """

    assert "10185,13797" == solve(input, :part_one)
  end

  test "part one example - offset" do
    assert {121, 464} == Solution.offset({123, 456}, {-2, 8})
    assert {10_623, 13_546} == Solution.offset({10_606, 13_707}, {17, -161})
    assert {10_410, 13_777} == Solution.offset({10_501, 13_717}, {-91, 60})
  end

  test "part one example - halfway" do
    assert {122, 460} == Solution.halfway({123, 456}, {121, 464})
    assert {10_501, 13_717} == Solution.halfway({10_379, 13_888}, {10_623, 13_546})
    assert {10_185, 13_797} == Solution.halfway({9960, 13_817}, {10_410, 13_777})
  end

  # @part_one_solution CHANGE_ME
  #
  # test "part one solution" do
  #   assert {:ok, @part_one_solution} == AoC.run(2026, 7, :part_one)
  # end

  # test "part two example" do
  #   input = ~S"""
  #   This is an
  #   example input.
  #   replace with
  #   an example from
  #   the AoC website.
  #   """
  #
  #   assert CHANGE_ME == solve(input, :part_two)
  # end

  # @part_two_solution CHANGE_ME
  #
  # test "part two solution" do
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 7, :part_two)
  # end
end
