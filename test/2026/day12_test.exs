defmodule AdventOfCode.Solutions.Y26.Day12Test do
  alias AoC.Input, warn: false
  alias AdventOfCode.Grid
  alias AdventOfCode.Solutions.Y26.Day12, as: Solution, warn: false
  use ExUnit.Case, async: true

  defp solve(input, part, args \\ []) do
    problem =
      input
      |> Input.as_file()
      |> Solution.parse(part)

    apply(Solution, part, [problem | args])
  end

  @tag :skip
  test "part one example" do
    input = ~S"""
    Room "T":

    92tt9
    2929t
    TTt2T
    ttt29
    99t9t

    ##.##
    ##..#
    ..#..
    #...#
    ##.##


    Room "t":

    t9tt9
    9t2tt
    t9t9t
    tt22t
    9tt29

    ##.##
    ##..#
    ..#..
    #..##
    ##.##


    Room "9":

    92229
    ttt9t
    t2ttt
    t9t29
    9tt9t

    ##.##
    ###.#
    ..#..
    #.###
    ##.##


    Room "2":

    92299
    222t2
    222t2
    9t222
    29229

    ##.##
    #..##
    ..#..
    ##..#
    ##.##
    """

    assert 40 == solve(input, :part_one, [_expansions = 0])
    flunk("ok so far")
    assert 19_472_200 == solve(input, :part_one)
  end

  test "part one example - mundane deployment" do
    input = ~S"""
    Room "T":

    92tt9
    2929t
    TTt2T
    ttt29
    99t9t

    ##.##
    ##..#
    ..#..
    #...#
    ##.##


    Room "t":

    t9tt9
    9t2tt
    t9t9t
    tt22t
    9tt29

    ##.##
    ##..#
    ..#..
    #..##
    ##.##


    Room "9":

    92229
    ttt9t
    t2ttt
    t9t29
    9tt9t

    ##.##
    ###.#
    ..#..
    #.###
    ##.##


    Room "2":

    92299
    222t2
    222t2
    9t222
    29229

    ##.##
    #..##
    ..#..
    ##..#
    ##.##
    """

    {data, _grid_size} = problem = input |> Input.as_file() |> Solution.parse(:part_one)
    {rec, _mundane} = Map.fetch!(data, "T")

    expected = ~S"""
    ##.####.####.####.####.##
    ###.##..####..###..####.#
    ..#....#....#....#....#..
    #.#####..##..###..###.###
    ##.####.####.####.####.##
    ##.####.####.####.####.##
    #..#####.##..#####.###..#
    ..#....#....#....#....#..
    ##..##.#####..##.####..##
    ##.####.####.####.####.##
    ##.####.####.####.####.##
    ##..###..###..##..####..#
    ..#....#....#....#....#..
    #...##...##..####..##...#
    ##.####.####.####.####.##
    ##.####.####.####.####.##
    ##..###..###..##..#####.#
    ..#....#....#....#....#..
    #..###..###..####..##.###
    ##.####.####.####.####.##
    ##.####.####.####.####.##
    ###.####.###..####.###..#
    ..#....#....#....#....#..
    #.####.####..###.####..##
    ##.####.####.####.####.##
    """

    assert parse_mundane(expected) == Solution.deploy(rec, problem)
  end

  defp parse_mundane(text) do
    {grid, _bounds, _meta} =
      text
      |> String.split("\n")
      |> Grid.parse_lines(fn
        ?. -> {:ok, :p}
        ?# -> :ignore
      end)

    grid
  end

  # @part_one_solution CHANGE_ME
  #
  # test "part one solution" do
  #   assert {:ok, @part_one_solution} == AoC.run(2026, 12, :part_one)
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
  #   assert {:ok, @part_two_solution} == AoC.run(2026, 12, :part_two)
  # end
end
