const FALLBACK_ERROR_MESSAGE = 'Something went wrong. Please try again.';

const FIELD_LABELS = {
  userName: 'Username',
  email: 'Email',
  password: 'Password',
  age: 'Age',
  gender: 'Gender',
  weightKg: 'Weight',
  heightCm: 'Height',
  goal: 'Goal',
};

function formatFieldName(field) {
  if (!field) return '';

  const normalized = String(field)
    .replace(/^\$\./, '')
    .replace(/\[\d+\]/g, '')
    .split('.')
    .filter(Boolean)
    .pop();

  if (!normalized) return '';
  return FIELD_LABELS[normalized] ?? normalized.replace(/([a-z0-9])([A-Z])/g, '$1 $2');
}

function collectErrorMessages(errors) {
  if (!errors) return [];
  if (typeof errors === 'string') return [errors];
  if (Array.isArray(errors)) return errors.flatMap(collectErrorMessages);
  if (typeof errors !== 'object') return [];

  return Object.entries(errors).flatMap(([field, value]) => {
    const fieldName = formatFieldName(field);
    const messages = collectErrorMessages(value);

    return messages.map((message) => (fieldName ? `${fieldName}: ${message}` : message));
  });
}

export function extractErrorMessage(err) {
  const data = err.response?.data;
  if (!data) return FALLBACK_ERROR_MESSAGE;
  if (typeof data === 'string') return data;

  if (data.Message || data.message) return data.Message ?? data.message;

  const validationMessages = collectErrorMessages(data.Errors ?? data.errors);
  if (validationMessages.length > 0) return validationMessages.join(' ');

  if (data.Detail || data.detail) return data.Detail ?? data.detail;
  if (data.Title || data.title) return data.Title ?? data.title;

  return FALLBACK_ERROR_MESSAGE;
}
