# UI QA Checklist

Use this checklist to validate the Bootstrap migration after deploying the app.

## Setup

1. Start the app (`docker-compose up -d`).
2. Open `http://localhost:8080/pips/`.
3. Check both desktop (>=1280px) and mobile (~390px wide).

## Global checks

1. Navbar is visible, responsive, and links work:
   - Home
   - Advanced Search
   - Help
   - Update History
   - Statistics
2. Typography is consistent (no unexpected tiny text).
3. Tables are readable and horizontally scroll on narrow screens.
4. Buttons/inputs use Bootstrap styling on legacy pages.

## Page checks

### `index.jsp`
1. Quick Search and Text Search cards render correctly.
2. Form submission buttons are styled and aligned.
3. Feature diagrams scale correctly on mobile.

### `search.jsp`
1. Sequence search card renders with input/textarea styling.
2. BLAST retrieve and multi-identifier sections are readable.
3. Error highlighting (`is-invalid`) is visible when triggered.

### `html_form_action.jsp`
1. Interaction table has striped rows and bordered headers.
2. Evidence and external DB icons render and remain clickable.
3. Wide tables scroll horizontally on small screens.

### `evidence.jsp`
1. Main evidence table is readable and aligned.
2. Nested orthology/domain/PTM/localisation tables render cleanly.
3. Back-link to interaction summary works.

### `textSearch.jsp`
1. Results heading and table render with Bootstrap styles.
2. Pagination controls render as pill/button-like links.
3. Highlighted terms (`HL`) are visible.

### `Identifier.jsp`
1. Protein summary table and network controls render correctly.
2. External reference links are clickable.
3. Sequence block remains readable.

### `HelpDoc.jsp`
1. Contents panel appears at top.
2. In-page section links jump correctly.
3. Images scale on mobile.
4. Back-to-top links work.

### `updates.jsp`
1. Release history table renders with striped rows.
2. Bulleted lists are properly formatted.

### `dbStats.jsp`
1. Predicted interactions table displays all rows and links.
2. External overlap table displays all rows and links.
3. Download/help links are intact.

## Regression checks

1. No JSP stack traces in browser for key routes above.
2. Existing query params still route correctly (e.g. `textSearch.jsp?page=1&division=25`).
3. Legacy pages still function when database is available.
