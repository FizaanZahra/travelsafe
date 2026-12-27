function isNonEmptyString(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

function digitsOnly(value) {
  return String(value || '').replace(/\D/g, '');
}

function isFiniteNumber(value) {
  return typeof value === 'number' && Number.isFinite(value);
}

function isIsoDate(value) {
  if (typeof value !== 'string') return false;
  return !Number.isNaN(new Date(value).getTime());
}

function isValidLat(value) {
  return isFiniteNumber(value) && value >= -90 && value <= 90;
}

function isValidLng(value) {
  return isFiniteNumber(value) && value >= -180 && value <= 180;
}

module.exports = {
  isNonEmptyString,
  digitsOnly,
  isFiniteNumber,
  isIsoDate,
  isValidLat,
  isValidLng,
};
