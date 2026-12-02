defmodule AdventOfCode.Solutions.Y26.Day02Test do
  alias AoC.Input, warn: false
  alias AdventOfCode.Solutions.Y26.Day02, as: Solution, warn: false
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
    roygbv
    """

    assert 11 == solve(input, :part_one)

    input = ~S"""
    vbgyor
    """

    assert 30 == solve(input, :part_one)

    input = ~S"""
    vvvvvv
    """

    assert 35 == solve(input, :part_one)
  end

  # @part_one_solution CHANGE_ME
  #
  # test "part one solution" do
  #   assert {:ok, @part_one_solution} == AoC.run(2026, 2, :part_one)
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
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 2, :part_two)
  # end
end
