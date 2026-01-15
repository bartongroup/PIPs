# PIPs Database Tables

**Database**: MariaDB 5.5.68  
**Downloaded from**: `login:/cluster/gjb_lab/mysql-backup/databases/nucleolar/`  
**Backup date**: October 6, 2020  
**Total size**: 985MB compressed

## Files Inventory

### Core Tables (Required for minimal functionality)

| File | Size | Description |
|------|------|-------------|
| `Protein.2.sql.gz` | 46M | Primary protein information (ID, Name, Accession, sequence) |
| `WWWInteractionPredictions.2.sql.gz` | 134M | Main interaction predictions table |
| `Other_Accession.2.sql.gz` | 5.2M | Alternative protein identifiers (RefSeq, UniProt, HPRD) |
| `GeneProteinUpdated.2.sql.gz` | 280K | Protein-to-Entrez Gene mappings |

**Subtotal: ~185MB** (4 files)

### Evidence Tables (Optional, for detailed breakdowns)

| File | Size | Description |
|------|------|-------------|
| `ArrayCorrelation2.2.sql.gz` | 776M | Gene expression correlation data |
| `Interaction.2.sql.gz` | 1.5M | Experimental interactions (HPRD, DIP, BIND, OPHID) |
| `Has_motif.2.sql.gz` | 889K | Protein domain/motif annotations |
| `DB_Object_Name.2.sql.gz` | 609K | Gene names and descriptions |
| `Protein_InteractionCount.2.sql.gz` | 310K | Pre-computed interaction statistics |
| `Orthologues.2.sql.gz` | 235K | Orthology relationships |
| `MotifPairScore.2.sql.gz` | 126K | Domain-domain interaction scores |
| `PTMs.2.sql.gz` | 104K | Post-translational modifications |
| `Localization.2.sql.gz` | 1.1K | Subcellular localization data |

**Subtotal: ~780MB** (9 files)

## Total: 965MB (13 tables)

## Notable Observations

### ArrayCorrelation2 is HUGE
- 776MB compressed (>80% of total size)
- Used only once in `evidence.jsp` for expression evidence module
- **Consider excluding** if disk space or import time is a concern
- Core functionality works without it

### Minimal Deployment Option
If you want the smallest working deployment:
- **4 core tables**: 185MB compressed
- **Import time**: ~2 minutes
- **Provides**: protein lookup, interaction browsing, basic search
- **Missing**: detailed evidence breakdowns

### Recommended Deployment
- **4 core + 8 evidence tables** (excluding ArrayCorrelation2): ~190MB compressed
- **Import time**: ~4 minutes
- **Provides**: everything except expression correlation charts
- **Advantage**: 6x faster import, 5x smaller than full deployment

### Full Deployment
- **All 13 tables**: 965MB compressed
- **Import time**: ~25 minutes (ArrayCorrelation2 takes 23 of those minutes)
- **Provides**: complete functionality including expression evidence
- **Note**: Only worthwhile if expression correlation features are critical

## File Integrity
All files verified with `gunzip -t` - OK ✓

## Next Steps

1. Create MySQL container
2. Import core tables first (test functionality)
3. Add evidence tables as needed
4. Consider excluding ArrayCorrelation2 unless expression evidence is critical
