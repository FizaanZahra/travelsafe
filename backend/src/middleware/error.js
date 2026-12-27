const { HttpError, sendError } = require('../utils/http');

function notFound(req, res) {
  return sendError(res, 404, 'NOT_FOUND', `Route not found: ${req.method} ${req.originalUrl}`);
}

// eslint-disable-next-line no-unused-vars
function errorHandler(error, req, res, next) {
  if (error instanceof HttpError) {
    return sendError(res, error.status, error.code, error.message);
  }

  if (error.type === 'entity.parse.failed') {
    return sendError(res, 400, 'INVALID_JSON', 'Request body is not valid JSON.');
  }

  if (error.name === 'MulterError') {
    const message =
      error.code === 'LIMIT_FILE_SIZE'
        ? 'File is too large. Maximum size is 50 MB.'
        : 'File upload failed.';
    return sendError(res, 400, 'UPLOAD_ERROR', message);
  }

  console.error(error);
  return sendError(res, 500, 'SERVER_ERROR', 'Something went wrong on the server.');
}

module.exports = { notFound, errorHandler };
