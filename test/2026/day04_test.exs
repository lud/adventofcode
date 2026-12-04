defmodule AdventOfCode.Solutions.Y26.Day04Test do
  alias AoC.Input, warn: false
  alias AdventOfCode.Solutions.Y26.Day04, as: Solution, warn: false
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
    rgbrgbrgbr
    """

    assert 3 == solve(input, :part_one)

    input = ~S"""
    ?rv
    """

    assert 2 == solve(input, :part_one)

    input = ~S"""
    o??v???y
    """

    assert 5 == solve(input, :part_one)

    input = ~S"""
    ??bg?v??
    """

    assert 4 == solve(input, :part_one)

    input = ~S"""
    ??b?????
    """

    assert 1 == solve(input, :part_one)

    input = ~S"""
    ???
    """

    assert 1 == solve(input, :part_one)

    input = ~S"""
    rgbrgbrgbr
    ?rv
    o??v???y
    ??bg?v??
    ??b?????
    ???
    """

    assert 16 == solve(input, :part_one)
  end

  # @part_one_solution CHANGE_ME
  #
  # test "part one solution" do
  #   assert {:ok, @part_one_solution} == AoC.run(2026, 4, :part_one)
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
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 4, :part_two)
  # end
end
