This directory held legacy bulk download artifacts that were directly fetchable by
URL but not linked from the application UI.

Historical files:

- `AllPredScores.7z` (~541 MiB)
- `AllInteractionPredictionAboveLR1_AllModules.txt.gz` (~106 MiB)

These payloads are intentionally not tracked in git and are ignored by the repo to
keep pushes and deployments small enough to manage. If they still need to be
published, store them outside the application repository and deploy them as
separate release assets or object storage objects.
