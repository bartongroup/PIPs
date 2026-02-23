# Regenerate Download Accessions (IPI -> UniProt)

For direct DB exports (often simpler than post-processing existing files), see:
`mariadb/USEFUL_DB_QUERIES.md`.

Use the MariaDB container directly:

```bash
docker exec pips-mariadb mysql -u pips -ppipspassword -D nucleolar -N -e "<SQL>"
```

Build IPI -> UniProt mapping (prefer SwissProt, fallback trEMBL):

```sql
SELECT
  p.Accession AS ipi,
  COALESCE(
    MIN(CASE WHEN FIND_IN_SET('SwissProt', oa.Source) > 0 THEN oa.Accession END),
    MIN(CASE WHEN FIND_IN_SET('trEMBL', oa.Source) > 0 THEN oa.Accession END)
  ) AS uniprot
FROM Protein p
LEFT JOIN Other_Accession oa ON oa.Protein_ID = p.ID
WHERE p.Accession LIKE 'IPI%'
GROUP BY p.Accession
HAVING uniprot IS NOT NULL;
```

One-liner form (write mapping TSV):

```bash
docker exec pips-mariadb mysql -u pips -ppipspassword -D nucleolar -N -e "
SELECT p.Accession AS ipi,
       COALESCE(
         MIN(CASE WHEN FIND_IN_SET('SwissProt', oa.Source) > 0 THEN oa.Accession END),
         MIN(CASE WHEN FIND_IN_SET('trEMBL', oa.Source) > 0 THEN oa.Accession END)
       ) AS uniprot
FROM Protein p
LEFT JOIN Other_Accession oa ON oa.Protein_ID = p.ID
WHERE p.Accession LIKE 'IPI%'
GROUP BY p.Accession
HAVING uniprot IS NOT NULL
" > .tmp_ipi_to_uniprot.tsv
```

Rewrite download files (replace accession columns 2 and 4):

```bash
for f in pips/downloads/*.txt; do
  awk -F'\t' -v OFS='\t' '
    NR==FNR { map[$1]=$2; next }
    FNR==1  { print; next }
    { if ($2 in map) $2=map[$2]; if ($4 in map) $4=map[$4]; print }
  ' .tmp_ipi_to_uniprot.tsv "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done
```

Optional: count IPI accessions with no UniProt mapping:

```sql
SELECT COUNT(*)
FROM (
  SELECT DISTINCT p.Accession
  FROM Protein p
  WHERE p.Accession LIKE 'IPI%'
    AND EXISTS (
      SELECT 1
      FROM WWWInteractionPredictions w
      WHERE w.Protein1_ID = p.ID OR w.Protein2_ID = p.ID
    )
    AND NOT EXISTS (
      SELECT 1
      FROM Other_Accession oa
      WHERE oa.Protein_ID = p.ID
        AND (
          FIND_IN_SET('SwissProt', oa.Source) > 0 OR
          FIND_IN_SET('trEMBL', oa.Source) > 0
        )
    )
) t;
```

## Coverage snapshot (current dataset)

As of 2026-02-23, after UniProt replacement in `pips/downloads/*.txt`:

- Remaining unique IPI IDs in downloads: `314`
- Present in `Protein`: `313`
- Not present in `Protein`: `1` (`IPI00033904`)

RefSeq breakdown for the `313` present in `Protein`:

- `91` have both `RefSeq` (protein) and `RefSeq_mRNA`
- `13` have `RefSeq` (protein) only
- `0` have `RefSeq_mRNA` only
- `209` have neither
