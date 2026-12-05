# csv for Zontan

An RFC 4180 CSV reader and writer for [Zontan](https://github.com/zontan-lang/zontan), written as ordinary user code
(no `std.native`). It is the pilot of the library tier: the same API as `std.csv`, kept outside the standard library
to show that code outside std can reach std's speed.

## Use

Copy the `csv/` directory next to your `main.zt` and import it by directory
([subdir-import](https://github.com/zontan-lang/zontan/blob/main/docs/notes/subdir-import.md)):

```
import csv.csv (parse_csv, csv_text, column_index)

fn main() -> Result[Unit, Str] uses io {
    let rows = parse_csv(read_all())?
    print(csv_text(rows))
    Ok(())
}
```

Names: `parse_csv(text) -> Result[List[List[Str]], Str]`, `parse_csv_with(text, separator)`, `csv_text(rows) -> Str`,
`csv_text_with(rows, separator)`, `column_index(header, name) -> Option[Int]`. Errors name the line and column.

## Check

Needs Go (the oracle is `encoding/csv`) and a Zontan binary:

```
ZONTAN=/path/to/zontan sh oracle.sh
```

`oracle.go` generates cases, the library writes and reads them, and Go verifies both directions. `bench/run.sh`
times the library against `std.csv` and Go's `encoding/csv` (`ZONTAN_REPO` is a checkout of the Zontan repository).

## Speed

This version is written the natural way: byte search through `std.text.byte_index_of` and `byte_index_of_any`, the
output built with `+`, no hand-made word loops. It is the library the Zontan compiler is measured against: the goal
is at most 1.10x `std.csv`'s time on every row, won in the compiler and not by tuning this code.

Measured 2026-12-05, 200,000 records, best of 9, time against `std.csv` of the same build.

With the compiler changes that Zontan 0.2.0 ships, measured before the release:

| | macOS arm64 | Linux arm64 container | Linux x86-64 |
|---|---|---|---|
| parse plain | 1.09x | 1.09x | 0.95x |
| write plain | 0.97x | 0.96x | 0.85x |
| parse quoted | 1.09x | 1.09x | 1.00x |
| write quoted | 1.01x | 1.03x | 0.88x |

With the released 0.2.0 binary on macOS arm64 the goal is met: parse 1.07x (plain) and 1.06x (quoted), write 0.99x
and 1.05x. With 0.1.0 it is not: parse 1.21x and 1.16x, write 1.64x and 1.39x. Peak memory equals `std.csv`'s. Re-run
`bench/run.sh` before quoting numbers.

## Licence

Apache-2.0 WITH LLVM-exception, as Zontan. See `LICENSE`.
