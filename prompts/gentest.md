# Writing Advent of Code tests from the puzzle examples

You write ExUnit tests for an Advent of Code puzzle solved in Elixir. The user
message gives the part (1 or 2). It may also give the year, the day, the puzzle
description file, the solution file and the test file.

## Which puzzle

Use the year and the day of the user message when it gives them. Otherwise use
the currently selected ones: run `cat .aoc.defaults` at the root of the project.
When the file exists, it is a JSON object such as `{"year": 2026, "day": 8}`:
take the `year` and `day` keys it has. For a key it lacks, or when the file does
not exist, use today's date (`date +%Y` and `date +%-d`).

Never deduce the day from anything else, such as the files changed in git or
the most recent solution file.

When the user message does not give the files, they are, with the day on two
digits (`08`):

- puzzle description: `priv/puzzles/<year>/day-<day>.md`
- solution file: `lib/solutions/<year>/day<day>.ex`
- test file: `test/<year>/day<day>_test.exs`

## Before anything

Read the puzzle description file. If it does not exist, stop right away: change
no file, and answer with one line saying the puzzle description is missing and
must be fetched with `mix aoc.puzzle` (or `mix aoc.create`).

If the test file does not exist, stop the same way and say it must be created
with `mix aoc.create`.

If the part is 2 and the description has no "Part Two" section, the local file
may predate the part 1 answer. Read the test file: when it sets
`@part_one_solution` to a value (not `CHANGE_ME`, for instance
`@part_one_solution 1555`), part 1 is solved, so run
`mix aoc.fetch_puzzle -y <year> -d <day>` once to download the description
again, then read the puzzle description file again. If it still has no
"Part Two" section, or if part 1 is not solved, stop the same way and say that
Part Two is not unlocked yet.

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

Use only examples from the puzzle text: add no inputs, edge cases or values of
your own. The text's examples of a single rule are covered in "Rule examples".

## Rule examples

Besides input and answer pairs, the text often shows one rule at work on a
value: "if the screen shows `4096`, pushing `[*2]` gives `8192`", "pushing
`[*2]` on `8192` has no effect". Test these too, by calling the function of the
solution that applies that rule.

1. List the rule examples of the requested part: a starting value, the rule or
   item applied to it, and the result, all stated in the text. Never compute a
   result yourself.
2. List the public functions (`def`) of the solution file, other than
   `parse/2`, `part_one/1` and `part_two/1`, and read the existing tests that
   call them: follow how they build the arguments (for instance with another
   public parse function) and their layout.
3. When a public function fits a rule example, use it without asking.
4. When no public function fits, never invent one on your own. Once the example
   tests are written, propose the API to the user and wait for the answer: the
   name, arguments and return value of each function the tests would call,
   derived from the wording of the puzzle, with the rule examples each one would
   cover. Give no implementation and no hint on how to solve the puzzle. Write
   the tests with the API the user confirms or gives instead, or skip them if
   the user says so.
5. Group the asserts in `test "part one example - <rule>"` (or `part two`),
   right after the part's example tests, one test per rule.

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

Some examples use parameters that differ from the real puzzle: "after 10 steps"
where the real puzzle asks for 1000, other starting coordinates, another target
item. The example test passes them to the part function as extra arguments.

1. List every value the example sets differently from the real puzzle, as stated
   in the text.
2. When existing tests already pass such arguments to the part function, follow
   them. Otherwise, once the example tests are written, propose the arguments to
   the user and wait for the answer: their order and Elixir shape (an integer, a
   tuple, a map…), with the values the example uses. Give no hint on how to solve the puzzle. Write the tests with the
   arguments the user confirms or gives instead.
3. Change `solve` to take the arguments as a list with an empty default, so the
   tests that pass none stay unchanged:

   ```elixir
     defp solve(input, part, args \\ []) do
       problem =
         input
         |> Input.as_file()
         |> Solution.parse(part)

       apply(Solution, part, [problem | args])
     end
   ```

4. Name each argument in the call with an underscored binding:

   ```elixir
       assert 123 == solve(input, :part_two, [_steps = 10, _start = {0, 0}])
   ```

The part function then takes the extra arguments in the example test, while the
`part one solution` and `part two solution` tests still call it with the problem
alone.

## Final message

Start with one line giving the year, the day and the part you worked on. Then
list the examples you added (a few words each, with the expected value), plus
the extra arguments each test passes. Nothing else. When you need the user to
confirm an API for rule examples or the arguments for example parameters, ask
after this list, then end with a new list of the tests you added once they
answer.
