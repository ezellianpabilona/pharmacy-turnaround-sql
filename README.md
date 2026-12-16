# Outpatient Pharmacy Turnaround Time

**SQLite portfolio case study · Synthetic data only**

Which outpatient pharmacy workflow would I review first if I wanted to understand longer prescription waits? This case study compares emergency department (ED) discharge, meds-to-beds, and retail pickup. Turnaround is measured from prescription receipt to **ready for pickup**, not to collection or delivery.

## Results

**ED discharge had the longest median turnaround in this simulation: 42 minutes.** Two of its five measured fills took more than 45 minutes. I would review those cases first to see which step took the longest: intake, coverage resolution, filling, or verification. The simulated records do not show which step caused the delay.

### Median turnaround by service type

~~~text
ED discharge  | ██████████████████████████████████████████  42m
Meds-to-beds  | ██████████████████████████████████  34m
Retail pickup | ███████████████████  19m
~~~

Each block is one minute; bars start at zero.

| Service type | Total | Timed | Missing | Median (min) | Mean (min) | Over 45 min |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| ED discharge | 6 | 5 | 1 | 42 | 41.2 | 2/5 (40%) |
| Meds-to-beds | 6 | 5 | 1 | 34 | 34.0 | 1/5 (20%) |
| Retail pickup | 6 | 6 | 0 | 19 | 19.8 | 0/6 (0%) |

## Data and method

- **18 fictional prescriptions.** Each row contains a synthetic ID, a service type, and elapsed minutes. No patient or employer data was used.
- **Check completeness first.** Two records lack turnaround times. They count toward total volume, but not the mean, median, or share over 45 minutes.
- **Compare typical waits and longer waits.** SQL window functions rank measured fills within each service type to calculate the median. The 45-minute cutoff is illustrative, not a pharmacy policy or performance target.

## Reproduce the analysis

With SQLite 3.25 or newer, run this from the repository folder:

~~~sh
sqlite3 -header -column ":memory:" ".read turnaround.sql"
~~~

[turnaround.sql](turnaround.sql) contains the sample rows and both queries. The first result shows measurement coverage; the second shows turnaround metrics. The script was checked with SQLite 3.50.4.

## What I would check next

Before recommending staffing or process changes, I would validate timestamp completeness, compare shifts and order mix over a longer period, and check whether delays cluster around a specific handoff. This small synthetic sample demonstrates the method; it does not estimate real pharmacy performance.
