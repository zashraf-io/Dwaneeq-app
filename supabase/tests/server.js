// Answers like Supabase's API, for the sync tests in packages/dwaneeq_core.
// Prints its port. The login token is simply the user's id.
import { createServer } from 'node:http';
import { addUser, call, createDatabase } from './database.js';

const db = await createDatabase();
let queue = Promise.resolve();

const server = createServer((request, response) => {
  let body = '';
  request.setEncoding('utf8');
  request.on('data', (text) => (body += text));
  request.on('end', () => {
    queue = queue.then(async () => {
      const send = (status, value) => {
        response.writeHead(status, { 'content-type': 'application/json' });
        response.end(JSON.stringify(value ?? null));
      };
      try {
        const args = body ? JSON.parse(body) : {};
        if (request.url === '/test/user') {
          await addUser(db, args.id, args.email, args);
          return send(200);
        }
        // As the daily job does, with the database's own login.
        if (request.url === '/test/rates') {
          for (const rate of args.rates) {
            await db.query(
              'insert into public.market_rates values ($1, $2, $3)',
              [rate.rate_on, rate.currency, rate.per_usd],
            );
          }
          return send(200);
        }
        const name = /^\/rest\/v1\/rpc\/(\w+)$/.exec(request.url)?.[1];
        const token = request.headers.authorization?.replace('Bearer ', '');
        send(200, await call(db, token || null, name, args));
      } catch (error) {
        send(400, { code: error.code, message: error.message });
      }
    });
  });
});
server.listen(0, '127.0.0.1', () => console.log(server.address().port));
// The test that started it has ended.
process.stdin.on('end', () => process.exit()).resume();
