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

  @part_one_solution "15286,14726"

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 7, :part_one)
  end

  @part_two_solution "11719,14667"

  test "part two solution" do
    assert {:ok, @part_two_solution} == AoC.run(2026, 7, :part_two)
  end
end
