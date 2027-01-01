export function normalizeUrl(input) {
  if (typeof input !== 'string') return null;
  const value = input.trim();
  if (!value) return null;

  const explicitScheme = value.match(/^([a-z][a-z\d+.-]*):\/\//i);
  if (
    explicitScheme &&
    explicitScheme[1].toLowerCase() !== 'http' &&
    explicitScheme[1].toLowerCase() !== 'https'
  ) {
    return null;
  }

  try {
    const url = new URL(explicitScheme ? value : `https://${value}`);
    if (
      (url.protocol !== 'http:' && url.protocol !== 'https:') ||
      !url.hostname ||
      url.username ||
      url.password
    ) {
      return null;
    }
    return url.href;
  } catch {
    return null;
  }
}

export function splitItems(input) {
  return [...new Set(input.split(',').map((item) => item.trim()).filter(Boolean))];
}

export function isExercise(value) {
  const isStringList = (items) =>
    Array.isArray(items) &&
    items.length > 0 &&
    items.every((item) => typeof item === 'string' && item.trim().length > 0);

  if (
    typeof value !== 'object' ||
    value === null ||
    typeof value.id !== 'string' ||
    !value.id.trim() ||
    typeof value.title !== 'string' ||
    !value.title.trim() ||
    typeof value.url !== 'string' ||
    !isStringList(value.tools) ||
    !isStringList(value.languages) ||
    !isStringList(value.skills)
  ) {
    return false;
  }

  return normalizeUrl(value.url) !== null;
}
