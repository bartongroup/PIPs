# Useful DB Queries

Use MariaDB inside Docker:

```bash
docker exec pips-mariadb mysql -u pips -ppipspassword -D nucleolar -N -e "<SQL>"
```

## Direct export: predicted interactions at a threshold

This is the simplest way to generate download tables directly from DB, with UniProt preferred (`SwissProt`, fallback `trEMBL`) and legacy IPI fallback.

```sql
SELECT
  p1.Name,
  COALESCE(
    MIN(CASE WHEN FIND_IN_SET('SwissProt', oa1.Source) > 0 THEN oa1.Accession END),
    MIN(CASE WHEN FIND_IN_SET('trEMBL', oa1.Source) > 0 THEN oa1.Accession END),
    p1.Accession
  ) AS Accession1,
  p2.Name,
  COALESCE(
    MIN(CASE WHEN FIND_IN_SET('SwissProt', oa2.Source) > 0 THEN oa2.Accession END),
    MIN(CASE WHEN FIND_IN_SET('trEMBL', oa2.Source) > 0 THEN oa2.Accession END),
    p2.Accession
  ) AS Accession2,
  wi.Total_score
FROM WWWInteractionPredictions wi
JOIN Protein p1 ON p1.ID = wi.Protein1_ID
JOIN Protein p2 ON p2.ID = wi.Protein2_ID
LEFT JOIN Other_Accession oa1 ON oa1.Protein_ID = p1.ID
LEFT JOIN Other_Accession oa2 ON oa2.Protein_ID = p2.ID
WHERE wi.Total_score >= 400
GROUP BY p1.ID, p2.ID, p1.Name, p2.Name, wi.Total_score
ORDER BY wi.Total_score DESC;
```

`Total_score` thresholds for legacy download files:

```text
PredictedInteractions100.txt     -> Total_score >= 100
PredictedInteractions400.txt     -> Total_score >= 400
PredictedInteractions1000.txt    -> Total_score >= 1000
PredictedInteractions10000.txt   -> Total_score >= 10000
PredictedInteractions100000.txt  -> Total_score >= 100000
PredictedInteractions1000000.txt -> Total_score >= 1000000
```

## Direct export: common interactions by source/date (>=400)

Use one pair at a time (`<SOURCE>`, `<YYYY-MM-DD>`), e.g.:
`BIND/2006-04-12`, `DIP/2006-04-06`, `HPRD/2006-07-12`, `OPHID/2006-04-06`.

```sql
SELECT
  p1.Name,
  COALESCE(
    MIN(CASE WHEN FIND_IN_SET('SwissProt', oa1.Source) > 0 THEN oa1.Accession END),
    MIN(CASE WHEN FIND_IN_SET('trEMBL', oa1.Source) > 0 THEN oa1.Accession END),
    p1.Accession
  ) AS Accession1,
  p2.Name,
  COALESCE(
    MIN(CASE WHEN FIND_IN_SET('SwissProt', oa2.Source) > 0 THEN oa2.Accession END),
    MIN(CASE WHEN FIND_IN_SET('trEMBL', oa2.Source) > 0 THEN oa2.Accession END),
    p2.Accession
  ) AS Accession2,
  wi.Total_score
FROM (
  SELECT w.Protein1_ID, w.Protein2_ID, w.Total_score
  FROM Interaction i
  JOIN WWWInteractionPredictions w
    ON i.Protein1_ID = w.Protein1_ID AND i.Protein2_ID = w.Protein2_ID
  WHERE i.Source = '<SOURCE>' AND i.Date = '<YYYY-MM-DD>' AND w.Total_score >= 400
  UNION ALL
  SELECT w.Protein1_ID, w.Protein2_ID, w.Total_score
  FROM Interaction i
  JOIN WWWInteractionPredictions w
    ON i.Protein1_ID = w.Protein2_ID AND i.Protein2_ID = w.Protein1_ID
  WHERE i.Source = '<SOURCE>' AND i.Date = '<YYYY-MM-DD>' AND w.Total_score >= 400
) wi
JOIN Protein p1 ON p1.ID = wi.Protein1_ID
JOIN Protein p2 ON p2.ID = wi.Protein2_ID
LEFT JOIN Other_Accession oa1 ON oa1.Protein_ID = p1.ID
LEFT JOIN Other_Accession oa2 ON oa2.Protein_ID = p2.ID
GROUP BY p1.ID, p2.ID, p1.Name, p2.Name, wi.Total_score
ORDER BY wi.Total_score DESC;
```

## Direct export: unique-to-PIPs (not in fixed-source interaction set)

```sql
SELECT
  p1.Name,
  COALESCE(
    MIN(CASE WHEN FIND_IN_SET('SwissProt', oa1.Source) > 0 THEN oa1.Accession END),
    MIN(CASE WHEN FIND_IN_SET('trEMBL', oa1.Source) > 0 THEN oa1.Accession END),
    p1.Accession
  ) AS Accession1,
  p2.Name,
  COALESCE(
    MIN(CASE WHEN FIND_IN_SET('SwissProt', oa2.Source) > 0 THEN oa2.Accession END),
    MIN(CASE WHEN FIND_IN_SET('trEMBL', oa2.Source) > 0 THEN oa2.Accession END),
    p2.Accession
  ) AS Accession2,
  w.Total_score
FROM WWWInteractionPredictions w
JOIN Protein p1 ON p1.ID = w.Protein1_ID
JOIN Protein p2 ON p2.ID = w.Protein2_ID
LEFT JOIN Other_Accession oa1 ON oa1.Protein_ID = p1.ID
LEFT JOIN Other_Accession oa2 ON oa2.Protein_ID = p2.ID
WHERE w.Total_score >= 400
  AND NOT EXISTS (
    SELECT 1
    FROM Interaction i
    WHERE (
      (
        i.Protein1_ID = w.Protein1_ID AND i.Protein2_ID = w.Protein2_ID
      ) OR (
        i.Protein1_ID = w.Protein2_ID AND i.Protein2_ID = w.Protein1_ID
      )
    ) AND (
        (i.Source = 'HPRD' AND i.Date = '2006-07-12') OR
        (i.Source = 'OPHID' AND i.Date = '2006-04-06') OR
        (i.Source = 'BIND' AND i.Date = '2006-04-12') OR
        (i.Source = 'DIP' AND i.Date = '2006-04-06')
      )
  )
GROUP BY p1.ID, p2.ID, p1.Name, p2.Name, w.Total_score
ORDER BY w.Total_score DESC;
```
