import {describe, it, expect, afterAll,vi} from 'vitest';
import request from 'supertest';
import {app} from '../src/app.js';
import {pool} from '../src/db/pool.js';
import {errorHandler} from '../src/middleware/errorHandler.js';

afterAll(async () => {
  await pool.end();
});

describe('GET /health', () => {
  it('returns 200 when DB is up', async () => {
    const res = await request(app).get('/health');

    expect(res.status).toBe(200);
    expect(res.body).toEqual({ status: 'ok', db: 'ok' });
  });

  it('returns 503 when DB is down', async () => {
    vi.spyOn(pool, 'query').mockRejectedValueOnce(new Error('DB down'));

    const res = await request(app).get('/health');

    expect(res.status).toBe(503);
    expect(res.body).toEqual({ status: 'error', db: 'down' });
  });
});

describe('error handling', () => {
  it('unknown route returns 404 JSON', async () => {
    const res = await request(app).get('/does-not-exist');

    expect(res.status).toBe(404);
    expect(res.body.error).toBe('Not Found');
  });

  it('malformed JSON returns 400', async () => {
    const res = await request(app)
      .post('/health')
      .set('Content-Type', 'application/json')
      .send('{bad json');

    expect(res.status).toBe(400);
  });

  it('unexpected error returns 500 without leaking details', () => {
    const res = { status: vi.fn().mockReturnThis(), json: vi.fn() };
    vi.spyOn(console, 'error').mockImplementation(() => {}); 

    errorHandler(new Error('secret internal detail'), {}, res, () => {});

    expect(res.status).toHaveBeenCalledWith(500);
    expect(res.json).toHaveBeenCalledWith({ error: 'Internal Server Error' });
  });
});