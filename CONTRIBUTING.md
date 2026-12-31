# Contributing to LibXtract

Bug reports, fixes, tests and documentation improvements are welcome. This
file covers how to get a change accepted and the terms it is accepted under.

## Before you start

- Open an issue for a bug, a regression, a missing test or a documentation
  gap. Include the platform, the compiler, and the smallest input that shows
  the problem.
- For a new feature, open an issue first to discuss it. The library keeps a
  small, uniform API and not every feature belongs in it.
- Security problems: report them privately through GitHub's vulnerability
  reporting, and do not open a public issue. See `SECURITY.md`.

## Building and testing

The README covers the prerequisites and the CMake presets. Before opening a
pull request, run from the repository root:

```
cmake --preset default
cmake --build --preset default
ctest --preset default
cmake --build --preset default --target format-check
cmake --build --preset default --target analyze
cmake --build --preset default --target prose-check
```

The `analyze` target runs the clang static analyzer and must be clean for any
change under `src/`. The `format` target applies the project's clang-format
configuration; CI rejects a pull request that the `format-check` target fails
on. The `prose-check` target needs Vale and is described under
[Prose checks](#prose-checks).

## Code

### Language

LibXtract is written in **C99**. Declarations are placed at the top of the
block (C89 style) as a project convention; both the standard and the
convention are enforced by the build flags (`-std=c99 -pedantic
-Wdeclaration-after-statement -Wstrict-prototypes`). Thread-local storage
uses a portability macro that resolves to C11 `_Thread_local`,
`__declspec(thread)` (MSVC) or `__thread` (GCC/Clang).

### Initialisation

Initialise a variable at its declaration when the initial value is known and
meaningful (accumulators to zero, copies of parameters); otherwise declare it
uninitialised and assign on every path before use. Never defensively zero a
variable that is unconditionally assigned later: dead stores hide
missing-assignment bugs from the compiler. This is checked by
`-Wconditional-uninitialized` (clang builds) and by the `analyze` target,
which runs the clang static analyzer over the first-party sources and fails
on any finding. CI runs it on Linux and macOS.

### Formatting

Formatting follows the Allman brace style (the opening brace on its own
line) with four-space indentation, no tabs, and the pointer asterisk bound
to the variable (`const double *data`). It is the standard clang-format
`Microsoft` preset, captured in `.clang-format` (the only deviations are
disabling include sorting and line reflow). Build the `format-check` target
(or run `clang-format --dry-run --Werror <file>`) to check, and the `format`
target (or `clang-format -i <file>`) to apply it. CI runs clang-format
20.1.8, and other versions format some constructs differently; configure
with `-DXTRACT_CLANG_FORMAT=<path>` to run the targets with a chosen binary.

### Conventions

- Feature functions share the signature
  `int xtract_foo(xtract_context *ctx, const double *data, const ptrdiff_t N, const void *argv, double *result)`
  and return an `XTRACT_` status code.
- `src/features.json` has one record for each feature. The `features`
  target writes the feature enumeration (`include/xtract/xtract_features.h`)
  and the dispatch and descriptor tables (`src/features.c`) from it. To add
  or change a feature, edit the JSON file, build the target and commit the
  three files together. `ctest` fails when they disagree. A new record goes
  at the end of the file, so that every other feature keeps its number.
- A feature gives one kind of result: one layout and one unit, whatever its
  settings. Where a setting would change either, the result is two
  features, as the magnitude and power spectra are two features of one
  complex spectrum.
- Public declarations in `include/xtract/` carry a Doxygen block that states
  the contract: what the caller passes, what comes back, and the rules for
  using it. Leave the implementation out of the block, and match the
  wording of the surrounding blocks.
- Comments in `.c` files are block comments, and each one says something the
  code does not: a formula, a citation, a hidden constraint. Do not describe
  what the code used to do or why a change was made; that belongs in the
  commit message.
- Tests exercise the production code path against values derived from the
  documented formulae, not values copied from the current output.
- Bundled third-party code under `src/`, `tests/utest.h`, `bench/ubench.h`
  and `examples/simpletest/dr_wav.h` keeps its upstream style and licence.
  Do not reformat it or add a project header to it.

### The feature data file

`src/features.json` is where the library records what a caller needs to know
about each feature, and `cmake/features.cmake` refuses a record that does
not follow these rules. It has three lists.

`features` has one record for each feature, in the order of the
enumeration:

- `name` is the name of the function without the `xtract_` prefix. `title`
  and `description` are for a person to read, and `tags` lists what the
  feature assumes about its data.
- `definition`, which every feature has, is the mathematical definition the
  feature computes, in LaTeX, the body of a displayed formula. The
  documentation page of feature definitions (`doc/definitions.dox`) shows it
  with the sources and the validation level. Where the feature takes an
  object, the definition states what the feature does with the object given,
  and the builder's record defines the object.
- `sources` lists the published works that define the feature, the work
  that introduced the measure first with the `role` `origin`, then any work
  whose formulation the feature computes with the role `formulation`. Each
  gives the family names of its `authors` and the `year`, and may give the
  `title`, the `venue`, the `locator` of the definition in the work
  (`equation 7`) and a `permalink` (`doi:`, `hdl:` or `https://`). A feature the
  library defines itself has no `sources`, and its definition is the
  reference.
- `validation_level` states how far the results have been checked against
  values computed independently of the library, from 0 (not checked) to 3
  (certified by a machine-checked proof).
- `input` gives the `format` and the `unit` of the data, and `length`, the
  rule for N. `min` and `max` are the range of an element where the data has
  one: an element outside it is an argument error, and a NaN is outside
  every range. In a layout of coefficients and frequencies the range is that
  of a coefficient, and `frequencies` names the order the feature requires
  of the frequencies, `not_descending`, `ascending` or `equal_steps`, where
  it requires one: an array in another order is an argument error.
  `accepts` lists the quantities the feature's definition is stated for, the
  one its sources use first, and is left out when only the caller has such
  data. The function takes any array of the layout, and the
  validation level holds for these quantities only. `frames` is 2 for data
  that is two successive results of one feature.
- `arguments` has one record for each argument, and `argument_type` is the
  type of the elements of argv, `float` or `int`. The `kind` of an argument
  is `result`, `property`, `object` or `setting`:
  - a `result` names in `accepts` the quantity it is, and in `of` whether it
    is that of the `input` or of the `source` the input was made from;
  - a `property` names which `property` of the data it is;
  - an `object` lists in `built_by` the builders the feature's definition
    is stated for, the usual one first, and is the only argument of its
    feature. The function takes any object of the type, and the validation
    level holds for the objects these build;
  - a `setting` has a `default`. It can list the names of its `values`, and
    `sets` names a property of the result that its value becomes. A value
    that published works define is an object with its `name` and its
    `sources`, in the form a feature's have.
- `relation` is the rule the arguments must meet beside the range of each,
  such as `highest == 0.0 || highest > lowest`, and is left out when they
  need meet nothing more. A range includes both its ends, so an argument
  that must be above a bound has the bound as its `min` and states the rest
  in the relation, as `sample_rate > 0.0` does. It reads arguments and not
  N.
- `provides` lists the quantities the result is, other than the one that
  has the name of the feature. An entry can give the `part` of the result
  that is the quantity, and the quantity the feature must be `given` as its
  data.
- `result` gives the `kind`, `scalar` or `vector`, and the `unit`, with the
  range of a scalar or the `format` and the `length` of a vector.
- `invariance` states what a change of the data does to the result, and the
  tests check each law it states. `level` says how the result follows the
  level of the data: `unit`, by the power its unit states, which is the
  default; `log`, each element by a multiple of the logarithm of the level;
  or `unstated`. `offset` (a constant added to the data), `sign` (the data
  negated), `order` (the values of a series or the bins of a spectrum
  reordered), `reversal` and `swap` (the two frames exchanged) each state an
  effect: `unchanged`, `follows`, `negated`, `reordered` or `reversed`. A law
  is a law of the definition: it holds for finite data that the feature gives
  a result for, at every setting the feature accepts, with each argument that
  is a result or a property of the data taken of the changed data, and for
  `level` each setting in the unit of the data grown with it. An argument
  that is a result of the source is taken of the source of the changed data:
  the source negated for `sign`, the source at the level for `level`, and
  the source as it was for `order`. The library
  follows a law to rounding, and a result that counts or compares can differ
  where rounding moves a value across the comparison. A law that holds only
  under a condition is written `{"effect": "unchanged", "when":
  "no_equal_neighbours"}`, and `when` is `default_arguments` (every setting
  at its default), `no_equal_neighbours` (no value of a series equal to the
  one before it), `no_equal_values` (no two values of a series equal) or
  `values_above_the_threshold` (every value of a series above the setting
  named `threshold`, before the change and after it). State a law only where
  the definition gives it.

`quantities` has a record for each quantity that does not have the name of a
feature: its `name` and its `default`, the feature that usually provides it.

`builders` has a record for each function that builds an object: its `name`,
the `type` of the object and its `parameters`, which are properties and
settings. Its `title` and `description` are for a person to read. Where the
object has a formula, `definition` gives it and `sources` lists the works
that define the object, in the form a feature's have, and the page of
feature definitions shows both. A work that defines an object and what a
feature does with it is a source of both, with the `locator` of each part.
`tags` lists what the object assumes about the data it is applied to. A
builder also needs the pair of functions in `src/builders.c`
that call it with an array of values and free what it returns. Its
`relation` is the rule its parameters must meet beside their ranges, as a
feature's is for its arguments, and the test
`rules.a_builder_builds_exactly_where_its_relation_holds` builds each builder
that states one with every combination of a few values of its parameters in
their ranges. A builder that states a relation has no parameter named after
a function of a rule.

A `length` and a `relation` are written in the notation that the
documentation of `xtract_length_is_accepted()` states, a part of C that the
Common Expression Language and TinyExpr read with the same meaning, such as
`N >= 2 * lag + 1`. Whole numbers are evaluated as `long long`, and every
value a rule computes on the way must be in range for any N up to
`XTRACT_MAX_LENGTH` and any whole arguments in their ranges, as a small
multiple of one of them is. A result length that multiplies two arguments is
evaluated only where the relation is true, and the relation bounds them:
`levels <= XTRACT_MAX_SIDE` bounds `levels * levels`. An argument that a rule divides by
is tested before it in the same `&&`, as is the number it divides:
`N >= 0 && width >= 1 && N % width == 0`. The generator
checks the characters, the operators and the names of a rule, and the test
`rules.every_rule_a_descriptor_states_reads_in_the_notation_with_the_value_the_library_gives`
reads every rule by the notation, checks its types and evaluates it with the
arguments of a call against `xtract_length_is_accepted()`,
`xtract_result_length()` and `xtract_arguments_are_accepted()`. The test
`rules.a_feature_refuses_exactly_the_arguments_its_relation_and_its_rule_for_the_length_refuse`
calls each feature that states a relation with every combination of a few
values of its settings in their ranges.

### Reference values

`tests/reference/values` has one file for each source of values computed
independently of the library, and the test suite checks the library against
every record in them. `cmake/reference.cmake` writes the committed table
`tests/xttest_reference_values.c` from them and refuses a record that does
not follow these rules. After changing a file, build the `reference` target
and commit the result.

- `source` gives the `name` of the source, its `version`, its `url` when it
  has one, the `licence` of the values, `how` they were obtained, and the
  validation `level` they support: 1 for an independent implementation, 2
  for a value derived from the definition or certified published data, 3 for
  a value certified by a machine-checked proof. A source of level 1 also
  gives the `environment` of the run that computed its values: the operating
  system, the processor and the linear algebra libraries. The last digits
  of an implementation's value depend on all three, so each value is the
  implementation's in that environment.
- A record is one call of a `feature`. `data` names a series in
  `tests/reference/series` and is left out for a feature that takes no data.
  A series file gives the values of its `prefix`, then a `cycle` of values
  that follows the prefix `repeats` times. A series that does not repeat has
  only a `prefix`. `arguments` gives a value for each
  argument by its name in `src/features.json`. An argument that is an
  object is given as `built_by`, one of the builders the argument lists,
  and its `parameters`, each by its name, such as
  `"window": {"built_by": "init_window", "parameters": {"length": 5, "type": 2}}`,
  and the test builds the object from them. An optional object may be left
  out. `expected` lists every
  element of the result, or gives them in the form of a series file, by
  `prefix`, `cycle` and `repeats`. A record that varies a level may give
  `times` there alone, a power of two: its expected values are those of the
  record of its feature that varies `nothing`, which is in the same file
  and names the same builder, each times that number. For a feature that reads one value a call, the test
  gives the values of the series one a call to one object, and `expected` is
  the result of the last call.
- `tolerance` gives the most an element may differ from its expected value,
  `relative` to the largest magnitude among the expected values, and the
  `reason` it is that large. `call` says where the expected values come
  from: the call of a tool as it was run, or the equation of a work.
- `varies` says what the record varies from the record of its feature that
  varies `nothing`, which has the typical count of values and every setting
  at its default: `count_least` for the least count the feature accepts,
  `count_small`, `count_large`, `sign` for values of both signs, `constant`
  for one value throughout, `level_up` and `level_down` for the values of
  that record times a power of two, with any setting in the unit of the data
  at its default times that power unless that default is unbounded,
  `threshold` for an input just inside a
  comparison that decides between a result and no result, or `setting`,
  with `setting` naming the argument. A sign, a constant and a level are
  those of the amplitudes of a spectrum. A record may leave `varies` out,
  and the tests check one that has it against its data and its arguments.

A feature's `validation_level` in `src/features.json` is the highest level
among the sources that have a record of it, and the tests fail when the two
differ. The records of a feature of level 3 vary, between them, everything
that the table `coverage` in `tests/xttest_reference.c` requires of it,
and every setting: a record at its least value, unless the relation
refuses that value with the other arguments of every record, and one at its
greatest, where it has them, and one at another value off its default, or a
record at each of its named values. That holds for every setting of the
function that builds an object the feature takes as well, with the
builder's relation and the parameters of the records, and at the greatest
value on the same terms as at the least: `xtract_init_mel_filterbank` doesn't
need a record with a highest frequency of 0 Hz. Where the object of a feature
lists several builders, all of this holds for each of them among the
records that name it, and each has its own record that varies `nothing`. An end at `XTRACT_MAX_LENGTH` or
`-XTRACT_MAX_LENGTH` doesn't need a record, since a record there needs an
input or a result of that many elements. The table gives the typical and the
large count of each feature, and the reason for each feature that is exempt.
The tests fail when a record is missing.

The script that wrote a file of values is in
`tests/reference/generate`. It is run by hand, and the build and the tests
read only what it wrote. A script that runs another implementation writes
its whole file in one run and states the environment of that run, so every
value in the file comes from the environment the file states. Run in
another environment, it can write other last digits, and a value that moves
by more than the tolerance of its record needs an explanation before the
file is committed. `lean_series.py` there writes the series that the
records of several files of values share, each with a module of its name in
`spec/XtractSpec/Records/Series`: the values of a seeded series come from a
recurrence that the script states, and its name gives its length and its
seed. A script for a feature that the library computes by
its transform compiles `transform_bound.cpp` there with the C++ compiler on
the path, and the tolerance is the bound that the tool carries through the
library's operations.

A value of level 3 has a theorem in `spec`, a [Lean](https://lean-lang.org)
project that states each feature's definition and proves the laws that the
feature's `invariance` in `src/features.json` states, each under the
condition its entry gives. The theorem of the `level` law takes the data
times a level, with each argument in the unit of the data times the level
too, and supposes the level above 0 only where the law needs it, so that each
theorem states all it proves. A feature whose data and arguments have no unit
that the level reaches, such as one that takes a frequency or quantised levels,
has no theorem for it, and its module says so. The script that writes
such values writes a theorem for each record beside them, in
`spec/XtractSpec/Records`, which says of every expected value of the record
that it is the value of the definition at the stored data, or how far from it
at most. The theorem of a record that gives `times` follows from the theorem
of the other record by the feature's level law. The logarithm of a rational above 0, the exponential of a rational,
and the sine or the cosine of a rational or of a part of a turn are each
placed between the two rationals of a Taylor enclosure of
[LeanCert](https://github.com/alerad/leancert), which the kernel computes. To
check the theorems, install
[elan](https://github.com/leanprover/elan) and run `lake exe cache get` and
then `lake build` in `spec`, which fetches LeanCert and compiles it the first
time. The build fails when a proof depends on an axiom
other than the three standard axioms of Lean, so every proof is complete and
checked by the kernel. CI runs this on a pull request that changes `spec` or
those values, and on the push to `develop` that merges it. Each run starts
from the last build kept and checks again only the modules that the change
can affect, as `lake build` does locally.

The repository has no copy of the
[NIST Statistical Reference Datasets](https://www.itl.nist.gov/div898/strd/).
Configuring with `-DXTRACT_NIST_TESTS=ON` downloads the nine datasets for
univariate summary statistics from NIST into the build directory, and the
tests then also check the mean, the variance and the standard deviation
against their certified values. It needs Python 3 and a network connection.
CI does this in the `nist` job.

## Pull requests

- Branch from `develop` and name the branch `<type>/<short-description>`, where
  type is `feat`, `fix`, `chore` or `refactor`.
- Prefix the pull request title the same way: `fix: ...`, `feat: ...`.
- If the pull request resolves an issue, put `Closes #N` in the description
  so the issue closes on merge.
- Fill in the template. The Summary opens with "This PR" and a verb in lower
  case, and states what the change does and why in plain prose. Changes is
  one bullet per change.
- Keep a pull request to one change. A fix and an unrelated refactor are two
  pull requests.
- The maintainer merges. Do not merge your own pull request.

## Changelog

`CHANGELOG.md` records what each release changes for someone who uses the
library. Its entries are written in the pull request that makes the release,
so no other pull request touches it. The format is
[Common Changelog](https://common-changelog.org):

- A release is a `## [X.Y.Z] - YYYY-MM-DD` heading, newest first, with a
  compare link at the foot of the file.
- Under the heading come `###` sections from Changed, Added, Removed and
  Fixed, in that order. A release may carry one notice, a single line in
  italics directly under its heading, and has no other introductory text.
- An entry is one line: a phrase of at most 20 words with no closing full
  stop.
- An entry opens with a verb in the imperative, such as Add, Change, Fix or
  Remove. The verbs that the check accepts are listed under
  [Changelog format](https://github.com/jamiebullock/vale-style#changelog-format)
  in the vale-style README.
- An entry ends with a link to its pull request, in parentheses:
  `([#123](https://github.com/jamiebullock/LibXtract/pull/123))`.
- A change that breaks a caller's code or build opens with `**Breaking:**`
  and a lower-case verb, and comes first in its section.
- An entry says what changed for the user. The reason, the mechanism and the
  history are in the pull request.
- Record only what a user can observe: the API, behaviour, results, the
  build and install, the licence. Leave out CI, tests, tooling and
  refactoring.
- List a new function by name. Its arguments are documented in the header.
- A fix that changes a result or a return code for a call that already
  worked goes under Changed, because a caller may depend on the old value.
  Fixed holds crashes, memory errors and results that were unusable.
- A deprecation goes under Changed and opens with Deprecate.
- Correct or narrow an entry that is inaccurate. Do not add exceptions and
  qualifications to it.

An entry that explains the mechanism:

```
- Fix the phase from `xtract_spectrum` having the opposite sign on Linux
  and Windows, where the FFT returns the complex conjugate of the transform
  computed on macOS. The imaginary part is now negated there so that every
  platform agrees.
```

The same change as it belongs in the file:

```
- Change the phase sign of `xtract_spectrum` on Linux and Windows to match macOS ([#246](https://github.com/jamiebullock/LibXtract/pull/246))
```

An entry that restates the header:

```
- Add `xtract_median(data, N, NULL, result)`, which returns the median of
  the N values, or the mean of the two middle values when N is even.
```

The same change as it belongs in the file:

```
- Add `xtract_median` ([#229](https://github.com/jamiebullock/LibXtract/pull/229))
```

The `prose-check` target tests the rules that a script can test, and the
`version-check` target tests that `VERSION` is the newest release or a later
version, the one in development. CI runs both on every pull request.

## Prose checks

[Vale](https://vale.sh) checks the prose in the tree: the Markdown files,
the changelog, the comments in the sources and the licence headers. The
rules come from the [vale-style](https://github.com/jamiebullock/vale-style)
package, at the release that `.vale.ini` names, and the package's README
describes them. `.vale.ini` adds the project's own settings to them:

- `.vale/styles/config/vocabularies/LibXtract/accept.txt` holds the terms of
  the field and the names of authors that the dictionary does not. Add a
  word there when Vale reports a correct spelling.
- `.vale/styles/LibXtract/` holds the rules that apply to this project only.
- The bundled third-party code is not checked.

The `prose-check` target downloads the package and checks every file that
git tracks. An error fails the check, and CI rejects a pull request that it
fails on. A warning is reported and does not fail it. CI runs Vale 3.26.0;
configure with `-DXTRACT_VALE=<path>` to run the target with a chosen
binary.

CI also checks the title and the description of a pull request: the title
as the subject of a commit message, and the description against the
template. To run the same check before opening the pull request, write the
title to a file named `COMMIT_EDITMSG` and the description to a file named
`PR_BODY.md`, both outside the working tree, and pass the two paths to
`vale` from the repository root.

## Licensing of contributions

LibXtract is licensed under the zlib licence (see `LICENSE`). By submitting a
contribution, whether as a pull request, a patch or a code suggestion in an
issue, you agree that:

1. **Origin.** You wrote the contribution, or you have the right to submit it
   under the terms below. If it includes code you did not write, you say so
   in the pull request and identify its source and licence.
2. **Licence.** Your contribution is licensed under the zlib licence, the same
   terms as the rest of the project.
3. **Relicensing.** You grant the project's primary copyright holder,
   Jamie Bullock, permission to relicense your contribution, together with
   the rest of the project, under any licence approved by the Open Source
   Initiative. This exists so that the project can move to a different open
   source licence in future without tracking down every past contributor.
   It does not permit relicensing under proprietary terms.

You keep the copyright in your contribution. Nothing here is an assignment.

If you cannot agree to these terms, for example because your employer holds
the rights to your work, say so in the pull request and we will work out
whether the contribution can be accepted.

## Contributions made with AI tools

Contributions produced with the help of a code-generation tool are accepted
on the same terms. You are responsible for them exactly as if you had typed
them: you must have reviewed and understood the code, it must meet the
standards above, and the origin clause applies to any third-party code the
tool may have reproduced. Note in the pull request which tool was used.
