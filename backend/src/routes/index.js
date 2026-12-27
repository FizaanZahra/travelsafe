const router = require('express').Router();

// Backend Member 1
router.use(require('./auth.routes'));
router.use(require('./guardians.routes'));

// Backend Member 2
router.use(require('./emergencies.routes'));
router.use(require('./notifications.routes'));
router.use(require('./volunteers.routes'));

// Backend Member 3
router.use(require('./tracking.routes'));
router.use(require('./journeys.routes'));
router.use(require('./evidence.routes'));

module.exports = router;
