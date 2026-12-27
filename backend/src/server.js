const createApp = require('./app');
const config = require('./config');
require('./db/db'); // Creates the database file and tables on first run.

const app = createApp();

app.listen(config.port, config.host, () => {
  console.log(`TravelSafe API is running at http://${config.host}:${config.port}`);
  console.log('Health check: GET /health');
});
