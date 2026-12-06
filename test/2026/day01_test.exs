defmodule AdventOfCode.Solutions.Y26.Day01Test do
  alias AdventOfCode.Solutions.Y26.Day01, as: Solution, warn: false
  alias AoC.Input, warn: false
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
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """

    assert 186_276 == solve(input, :part_one)
  end

  @part_one_solution 294_403_265

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 1, :part_one)
  end

  test "part two example" do
    input = ~S"""
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """

    assert 193_050 == solve(input, :part_two)
  end

  # @part_two_solution CHANGE_ME
  #
  # test "part two solution" do
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 1, :part_two)
  # end
end
