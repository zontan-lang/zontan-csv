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

Measured 2026-11-30 on linux-arm64 (Docker), 200,000 records, median of 5, the pilot's tuned version, against `std.csv`
of that day: parse 1.09x to 1.16x, write 1.42x to 1.71x. Against Go: parse 0.64x and 1.07x, write 1.08x and 0.92x.
Later compiler and std work (`std.text.byte_index_of`) is not used by this version; re-run `bench/run.sh` before

## Licence

Apache-2.0 WITH LLVM-exception, as Zontan. See `LICENSE`.
