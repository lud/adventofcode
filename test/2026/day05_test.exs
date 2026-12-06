defmodule AdventOfCode.Solutions.Y26.Day05Test do
  alias AoC.Input, warn: false
  alias AdventOfCode.Solutions.Y26.Day05, as: Solution, warn: false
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
    [9] [*9] [/2] [1->9] [oct] [bksp]
    """

    assert 4268 == solve(input, :part_one)
  end

  test "part one example - single buttons" do
    append = Solution.parse_button("3")
    assert 3 == Solution.apply_button(0, append)
    assert 33 == Solution.apply_button(3, append)

    multiply = Solution.parse_button("*11")
    assert 0 == Solution.apply_button(0, multiply)
    assert 1353 == Solution.apply_button(123, multiply)

    divide = Solution.parse_button("/7")
    assert 16 == Solution.apply_button(118, divide)
    assert 2 == Solution.apply_button(16, divide)

    assert 808 == Solution.apply_button(101, Solution.parse_button("1->8"))
    assert 8 == Solution.apply_button(0, Solution.parse_button("0->8"))

    oct = Solution.parse_button("oct")
    assert 173 == Solution.apply_button(123, oct)
    assert 255 == Solution.apply_button(173, oct)

    bksp = Solution.parse_button("bksp")
    assert 2 == Solution.apply_button(26, bksp)
    assert 0 == Solution.apply_button(2, bksp)
    assert 0 == Solution.apply_button(0, bksp)
  end

  @part_one_solution 21665

  test "part one solution" do
    assert {:ok, @part_one_solution} == AoC.run(2026, 5, :part_one)
  end

  # test "part two example" do
  #   input = ~S"""
  #   [9] [*9] [/2] [1->9] [oct] [bksp]
  #   """

  #   assert 35_332_647 == solve(input, :part_two)
  # end

  test "part two example - four digits limit" do
    multiply = Solution.parse_button("*2")
    assert 8192 == Solution.apply_button(4096, multiply)
    assert 8192 == Solution.apply_button(8192, multiply)
  end

  # @part_two_solution CHANGE_ME
  #
  # test "part two solution" do
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 5, :part_two)
  # end
end
