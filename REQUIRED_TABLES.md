# Required Database Tables for PIPs

Based on analysis of SQL queries in JSP files, PIPs requires **only a subset** of the nucleolar database.

## Core Tables (REQUIRED)

### 1. **Protein** (30 references)
Primary protein information table.

**Fields used:**
- `ID` - Internal protein ID (primary key)
- `Name` - Protein name
- `Accession` - Legacy primary accession (IPI). UniProt is preferred via `Other_Accession`
- `AA_sequence` - Amino acid sequence

**Used in:**
- `html_form_action.jsp` - Main protein lookup
- `Identifier.jsp` - Protein identification
- `action_Search.jsp` - Sequence search
- `multiname_retrieve.jsp` - Multi-protein lookup
- All interaction query pages

### 2. **WWWInteractionPredictions** (27 references)
The main interaction predictions table - **CORE FUNCTIONALITY**

**Fields used:**
- `Protein1_ID`, `Protein2_ID` - Interacting protein IDs
- `Expression_score` - Gene co-expression score
- `Ortho_score` - Orthology score  
- `Combined_score` - Combined domain/PTM/localization score
- `Transitive_score` - Network analysis score
- `Total_score` - Overall likelihood ratio (x400)

**Used in:**
- `html_form_action.jsp` - Main query interface
- `predictedInteractions.jsp` - Browse predictions
- `evidence.jsp` - Detailed evidence breakdown
- `commonInteractions.jsp` - Compare with other DBs

### 3. **Other_Accession** (31 references)
Alternative protein identifiers (RefSeq, UniProt, HPRD, etc.)

**Fields used:**
- `Protein_ID` - Links to Protein table
- `Accession` - Alternative accession number
- `Source` - Database source (RefSeq, SwissProt, HPRD)

**Used in:**
- All protein lookup pages (supports multiple ID formats)
- `html_form_action.jsp` - ID translation
- `Identifier.jsp` - Cross-references

### 4. **GeneProteinUpdated** (4 references)
Links proteins to Entrez Gene IDs

**Fields used:**
- `Protein_ID`
- `Entrez_GeneID`

**Used in:**
- `html_form_action.jsp` - Gene links
- Protein detail pages

## Secondary Tables (for evidence/details)

### 7. **Interaction** (61 references)
Experimental interactions from other databases (HPRD, DIP, BIND, OPHID)

**Used in:**
- `commonInteractions.jsp` - Compare predictions with known interactions
- `evidence.jsp` - Show experimental support

### 8. **DB_Object_Name** (12 references)
Database object metadata

**Used in:**
- `evidence.jsp` - Gene names and descriptions
- Detail pages

### 9. **Protein_InteractionCount** (8 references)
Pre-computed interaction counts per protein

**Used in:**
- Statistics and summary pages

### 10. **PTMs** (2 references)
Post-translational modifications

**Used in:**
- `evidence.jsp` - PTM evidence module

### 11. **Localization** (2 references)
Subcellular localization data

**Used in:**
- `evidence.jsp` - Co-localization evidence

### 12. **Has_motif** (2 references)
Protein domain/motif annotations

**Used in:**
- `evidence.jsp` - Domain evidence

### 13. **MotifPairScore** (2 references)
Domain-domain interaction scores

**Used in:**
- `evidence.jsp` - Domain co-occurrence evidence

### 14. **Orthologues** (1 reference)
Orthology relationships

**Used in:**
- `evidence.jsp` - Orthology evidence module

### 15. **ArrayCorrelation2** (1 reference)
Gene expression correlation data

**Used in:**
- `evidence.jsp` - Expression evidence module

## Tables NOT Needed

You can **EXCLUDE** these from the PIPs deployment (155+ tables):

- `*NewHPRD*` - HPRD-specific tables
- `*SAGE*` - SAGE expression data  
- `*BLAST*` - BLAST results (handled externally)
- `*Cluster*`, `*EOC*` - Analysis tables
- `*PFAM*`, `*Jpred*`, `*NoLS*` - Prediction tables
- `*SNP*`, `*OMIM*` - Disease/variant tables
- `Complex*`, `In_Complex` - Protein complex data
- Most other analysis/intermediate tables

## Minimal Deployment Strategy

For a **minimal working deployment**, you need only:

1. **Protein** (~20K rows)
2. **WWWInteractionPredictions** (~79K rows for LR>100, ~37K for LR>400)
3. **Other_Accession** (~60K rows)
4. **GeneProteinUpdated** (~20K rows)
5. **GOgene_association** (~328K rows)
6. **Taxon** (14 rows)

This gives you:
- ✅ Protein lookup (by UniProt, RefSeq, legacy IPI)
- ✅ Interaction predictions
- ✅ Basic browsing/searching
- ❌ No detailed evidence breakdown
- ❌ No experimental interaction comparison

## Full Deployment (with evidence)

Add these for complete functionality:

7. **Interaction** - Experimental interactions
8. **DB_Object_Name** - Gene names
9. **Protein_InteractionCount** - Statistics
10. Evidence tables: **PTMs**, **Localization**, **Is_located_in**, **Has_motif**, **Motif**, **MotifPairScore**, **Orthologues**, **ArrayCorrelation2**

## Database Size Estimates

- **Minimal**: ~450K rows, likely <60MB
- **Full (17 tables)**: ~590K rows, likely <220MB
- **Complete nucleolar DB**: 100+ tables, potentially multi-GB

## SQL Files to Import

From your backup, you need:

```bash
# Core (minimal)
Protein.2.sql.gz
WWWInteractionPredictions.2.sql.gz
Other_Accession.2.sql.gz
GeneProteinUpdated.2.sql.gz
GOgene_association.2.sql.gz
Taxon.sql.gz  # Dumped from live DB - not in 2020 backup

# Evidence (optional)
Interaction.2.sql.gz
DB_Object_Name.2.sql.gz
Protein_InteractionCount.2.sql.gz
PTMs.2.sql.gz
Localization.2.sql.gz
Is_located_in.2.sql.gz
Has_motif.2.sql.gz
Motif.2.sql.gz
MotifPairScore.2.sql.gz
Orthologues.2.sql.gz
ArrayCorrelation2.2.sql.gz
```

**Total: 6 core tables + 11 evidence tables = 17 tables**
