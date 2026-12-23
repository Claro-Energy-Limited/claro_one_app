// The one definition of "a command against production": the Bash guard refuses it for the AI, and any other guard that
// runs commands refuses it too. Part of the portable core: it needs only Node and imports nothing from its repo.
export const PRODUCTION_PATTERN = /(kubectl|helm|argocd)\b[^\n]*\bprod|gcloud\s+sql\b|--context[= ]\S*prod|DATABASE_URL=\S*prod/i;
