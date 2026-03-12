// ================================================================
//  backend/middleware/auth.js
//  Doctor Appointment Booking App — JWT Authentication Middleware
// ================================================================
//  Validates the Bearer token from the Authorization header.
//  On success, attaches `req.userId` (string) for downstream use.
// ================================================================

const jwt = require('jsonwebtoken');

module.exports = function authMiddleware(req, res, next) {
  const authHeader = req.headers['authorization'] || '';

  // Expect: "Bearer <token>"
  if (!authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'No token provided. Please login.' });
  }

  const token = authHeader.slice(7).trim();

  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    req.userId = payload.userId;   // attach userId to every protected request
    req.role   = payload.role;     // 'patient' | 'doctor'
    next();
  } catch {
    return res.status(401).json({ error: 'Invalid or expired token. Please login again.' });
  }
};
