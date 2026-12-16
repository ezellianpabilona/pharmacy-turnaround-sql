-- Pharmacy turnaround time | SQLite 3.25+
-- Synthetic data only. One row per fictional prescription.
-- Turnaround: elapsed minutes from receipt to ready for pickup.
CREATE TEMP TABLE IF NOT EXISTS demo_fills (
    rx_id INTEGER PRIMARY KEY,
    service_type TEXT NOT NULL,
    turnaround_min INTEGER CHECK (turnaround_min >= 0)
);

DELETE FROM temp.demo_fills;
INSERT INTO demo_fills VALUES
    (1,'ED discharge',18), (2,'ED discharge',30),
    (3,'ED discharge',42), (4,'ED discharge',54),
    (5,'ED discharge',62), (6,'ED discharge',NULL),
    (7,'Meds-to-beds',22), (8,'Meds-to-beds',28),
    (9,'Meds-to-beds',34), (10,'Meds-to-beds',38),
    (11,'Meds-to-beds',48), (12,'Meds-to-beds',NULL),
    (13,'Retail pickup',11), (14,'Retail pickup',14),
    (15,'Retail pickup',18), (16,'Retail pickup',20),
    (17,'Retail pickup',25), (18,'Retail pickup',31);

-- Quality check: missing times stay visible and are never treated as zero.
SELECT service_type, COUNT(*) AS total_fills,
       COUNT(turnaround_min) AS measured_fills,
       COUNT(*) - COUNT(turnaround_min) AS missing_times
FROM demo_fills
GROUP BY service_type
ORDER BY service_type;

-- Median: average the middle two times for an even, measured row count.
WITH ranked AS (
    SELECT service_type, turnaround_min,
           ROW_NUMBER() OVER (
               PARTITION BY service_type ORDER BY turnaround_min, rx_id
           ) AS rn,
           COUNT(*) OVER (PARTITION BY service_type) AS n
    FROM demo_fills
    WHERE turnaround_min IS NOT NULL
),
medians AS (
    SELECT service_type, AVG(turnaround_min) AS median_min
    FROM ranked
    WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
    GROUP BY service_type
)
SELECT f.service_type, COUNT(f.turnaround_min) AS measured_fills,
       ROUND(AVG(f.turnaround_min), 1) AS avg_min,
       m.median_min,
       COUNT(CASE WHEN f.turnaround_min > 45 THEN 1 END) AS over_45_fills,
       ROUND(100.0 * COUNT(CASE WHEN f.turnaround_min > 45 THEN 1 END)
             / NULLIF(COUNT(f.turnaround_min), 0), 1) AS pct_over_45
FROM demo_fills f
LEFT JOIN medians m ON f.service_type = m.service_type
GROUP BY f.service_type, m.median_min
ORDER BY m.median_min DESC, f.service_type;
