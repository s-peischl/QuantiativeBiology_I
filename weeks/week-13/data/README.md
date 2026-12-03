# Rottensand grasshopper counts, 2019 + 2024, long table (week 13)

`rottensand_2019_2024.csv` (3500 rows, 13 columns) is made by
`scripts/make_rottensand_2019_2024.R` from the two raw files in
`weeks/week-12/data/`. Source, permission (course owners, Nov 2026) and
raw structure: see `weeks/week-12/data/README.md`.

What the script does, per year (same steps as the week-12 notebook):

1. whole plots (`quarter == "tot"`) that were visited;
2. per-visit columns chosen by name (column order differs in 2019);
3. one row per visit, then one row per species (`pivot_longer`);
4. `Tageszeit` from the clock time (`time`, before 12:45 = Morgen).
   In 2019 visits 1 and 3 were in the afternoon, in 2024 in the morning;
5. German habitat labels, `Jahr`; then both years stacked with `rbind`.

Only habitats present in both years are kept (Aue, Steppe, Wald).
Observer team codes are dropped.

| Column | Meaning |
|---|---|
| `Jahr` | 2019 or 2024 |
| `plot`, `Xcoo`, `Ycoo` | plot number, Swiss coordinates (m) |
| `habitat.type` | Aue, Steppe, Wald |
| `grass`, `soil` | grass and open-soil cover (%) |
| `Zeitpunkt`, `time`, `Tageszeit` | visit 1–4, clock time, Morgen/Nachmittag |
| `temp` | temperature at the visit (°C) |
| `Heuschrecken_Art`, `Anz_Beobachtungen` | species, count |
