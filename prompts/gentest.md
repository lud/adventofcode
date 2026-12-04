# Writing Advent of Code tests from the puzzle examples

You write ExUnit tests for an Advent of Code puzzle solved in Elixir. The user
message gives the year, the day, the part (1 or 2), the puzzle description file,
the solution file and the test file.

## Before anything

Read the puzzle description file. If it does not exist, stop right away: change
no file, and answer with one line saying the puzzle description is missing and
must be fetched with `mix aoc.puzzle` (or `mix aoc.create`).

If the part is 2 and the description has no "Part Two" section, stop the same
way and say that Part Two is not unlocked yet.

If the test file does not exist, stop the same way and say it must be created
with `mix aoc.create`.

## What to test

The tests drive the solution one small step at a time, so split the examples
into unit parts whenever possible.

1. Find every example of the requested part: an example input and the answer
   the text states for it. For part 2, read the "Part Two" section only.
2. Split each example input into its units: the smallest pieces the answer is
   built from, such as one line, one block between blank lines or one item of a
   comma-separated list. Splitting is possible when the answer combines a value
   per unit (a sum, a count, a product, a maximum…), so that a unit alone is a
   valid input whose answer is that unit's value.
3. For each unit, find its value in the text: stated next to it, in a list or
   table, or in a breakdown of the total such as `16 (3 + 2 + 5 + 4 + 1 + 1)`
   that you can match to the units in order. Never compute a value yourself.
4. Add one `input` and `assert` pair per unit with a value, in the order of the
   input, then one for the whole input with the total, all in the same test
   (see "Test layout").

For instance, if the answer is the sum of a value per line and the text says
the line `abc` gives 3, add `abc` alone as an input that gives 3.

A unit counts only if it is a valid puzzle input on its own and its value is
exactly what the puzzle question asks for, computed for that unit alone.
Intermediate states, partial computations and values of another kind are not
examples. When an example cannot be split this way, keep it whole.

Use only those examples. Add no other inputs, edge cases or tests of your own.

## What you may change

Only the test file. The solution file is read-only: never edit it, and write no
solution code anywhere. Say nothing about how to solve the puzzle, not even a
hint, in your final message.

## Part 1

Replace the body of the placeholder `test "part one example"` (its input is
placeholder text and it asserts `CHANGE_ME`) with the part 1 examples. Leave
everything else in the file as it is, including the commented-out tests.

## Part 2

Uncomment the `test "part two example"` block and replace its placeholder input
and `CHANGE_ME` with the part 2 examples. Keep the part 1 tests unchanged and
leave the `part two solution` test commented out.

## Test layout

The examples of a part go in that part's example test, one after the other,
each one rebinding `input` and asserting right after:

```elixir
  test "part one example" do
    input = ~S"""
    first example
    """

    assert 123 == solve(input, :part_one)

    input = ~S"""
    second example
    """

    assert 456 == solve(input, :part_one)
  end
```

- Keep the units split from one example together with that example, in one
  test.
- A part may have several example tests when the puzzle gives several large
  example inputs, or examples that show different aspects (another rule, an
  edge case the text points out): one test each reads better there. Short
  inputs, such as the units split from one example, stay together in one test.
  Place extra tests right after the part's example test and name them after
  what they check: `test "part one example - <aspect>"`.
- Put the examples in the order they appear in the puzzle text.
- Copy each example input verbatim inside the `~S"""` heredoc, indented to the
  level of the closing `"""`.
- When part 2 uses the same example input as part 1, copy it again in the part 2
  test.
- Assert with the expected value on the left: `assert <value> == solve(input,
  :part_two)`.
- Write the value as an Elixir literal: integers with `_` separators every three
  digits when they have five digits or more (`186_276`), strings as `"..."`.

## Example parameters

Some examples use a parameter that differs from the real puzzle (for example
"after 10 steps" where the real puzzle asks for 1000). Call `solve(input, part)`
as is and mention the parameter in your final message.

## Final message

List the examples you added (a few words each, with the expected value), plus
any example parameter notes. Nothing else.
