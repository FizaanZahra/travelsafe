const jwt = require('jsonwebtoken');
const config = require('../config');
const { sendError } = require('../utils/http');

/// Checks the "Authorization: Bearer <token>" header.
/// On success puts the user id on req.userId.
function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return sendError(res, 401, 'UNAUTHORIZED', 'Please log in.');
  }

  try {
    const payload = jwt.verify(token, config.jwtSecret);
    req.userId = payload.sub;
    return next();
  } catch (error) {
    return sendError(res, 401, 'INVALID_TOKEN', 'Session expired. Log in again.');
  }
}

module.exports = { requireAuth };
