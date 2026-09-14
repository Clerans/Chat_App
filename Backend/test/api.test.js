const request = require('supertest');
const { app } = require('../src/server');
const pool = require('../src/config/db');

describe('Chat Application Backend API & Security Test Suite', () => {
  jest.setTimeout(60000);

  const tokenUser1 = 'mock_token_user_1_test_suite';
  const tokenUser2 = 'mock_token_user_2_test_suite';
  const tokenUser3 = 'mock_token_user_3_test_suite';

  let user1;
  let user2;
  let user3;
  let chatId;

  beforeAll(async () => {
    // Sync User 1
    const res1 = await request(app)
      .post('/api/auth/sync')
      .set('Authorization', `Bearer ${tokenUser1}`)
      .send({ name: 'Alice Test', phoneNumber: '+15550000001' });
    expect(res1.status).toBe(200);
    user1 = res1.body.user;

    // Sync User 2
    const res2 = await request(app)
      .post('/api/auth/sync')
      .set('Authorization', `Bearer ${tokenUser2}`)
      .send({ name: 'Bob Test', phoneNumber: '+15550000002' });
    expect(res2.status).toBe(200);
    user2 = res2.body.user;

    // Sync User 3 (Unauthorized 3rd party)
    const res3 = await request(app)
      .post('/api/auth/sync')
      .set('Authorization', `Bearer ${tokenUser3}`)
      .send({ name: 'Eve Test', phoneNumber: '+15550000003' });
    expect(res3.status).toBe(200);
    user3 = res3.body.user;
  }, 60000);

  afterAll(async () => {
    // Cleanup test data
    try {
      if (chatId) {
        await pool.query('DELETE FROM chats WHERE id = $1', [chatId]);
      }
      const userIds = [user1?.id, user2?.id, user3?.id].filter(Boolean);
      if (userIds.length > 0) {
        await pool.query('DELETE FROM users WHERE id = ANY($1::int[])', [userIds]);
      }
    } catch (e) {
      console.warn('Test cleanup notice:', e.message);
    }
  }, 60000);

  describe('1. Health and Authentication Guard', () => {
    it('GET /health should return 200 with healthy status', async () => {
      const res = await request(app).get('/health');
      expect(res.status).toBe(200);
      expect(res.body.status).toBe('healthy');
    });

    it('GET /api/auth/me should reject request without token (401)', async () => {
      const res = await request(app).get('/api/auth/me');
      expect(res.status).toBe(401);
      expect(res.body.success).toBe(false);
      expect(res.body.error.code).toBe('AUTH_HEADER_MISSING');
    });

    it('GET /api/auth/me should return current user profile with valid token', async () => {
      const res = await request(app)
        .get('/api/auth/me')
        .set('Authorization', `Bearer ${tokenUser1}`);
      expect(res.status).toBe(200);
      expect(res.body.success).toBe(true);
      expect(res.body.user.name).toBe('Alice Test');
    });
  });

  describe('2. Chat Creation & Duplicate Prevention', () => {
    it('POST /api/chats creates a new 1-to-1 chat', async () => {
      const res = await request(app)
        .post('/api/chats')
        .set('Authorization', `Bearer ${tokenUser1}`)
        .send({ userId: user2.id });

      expect(res.status).toBe(200);
      expect(res.body.success).toBe(true);
      expect(res.body.chat).toBeDefined();
      expect(res.body.chat.id).toBeDefined();
      chatId = res.body.chat.id;
    });

    it('POST /api/chats is idempotent and returns existing chat without duplicate', async () => {
      const res = await request(app)
        .post('/api/chats')
        .set('Authorization', `Bearer ${tokenUser1}`)
        .send({ userId: user2.id });

      expect(res.status).toBe(200);
      expect(res.body.chat.id).toBe(chatId);
    });

    it('POST /api/chats disallows creating chat with oneself', async () => {
      const res = await request(app)
        .post('/api/chats')
        .set('Authorization', `Bearer ${tokenUser1}`)
        .send({ userId: user1.id });

      expect(res.status).toBe(400);
      expect(res.body.error.code).toBe('SELF_CHAT_NOT_ALLOWED');
    });
  });

  describe('3. Messaging & Strict Chat Authorization', () => {
    let msgId;

    it('POST /api/messages sends message when caller is chat member', async () => {
      const res = await request(app)
        .post('/api/messages')
        .set('Authorization', `Bearer ${tokenUser1}`)
        .send({
          chatId,
          content: 'Hello Bob! This is an integration test.',
        });

      expect(res.status).toBe(201);
      expect(res.body.success).toBe(true);
      expect(res.body.message.content).toBe('Hello Bob! This is an integration test.');
      expect(res.body.message.sender_id).toBe(user1.id);
      msgId = res.body.message.id;
    });

    it('POST /api/messages rejects unauthorized non-member sender (403)', async () => {
      const res = await request(app)
        .post('/api/messages')
        .set('Authorization', `Bearer ${tokenUser3}`)
        .send({
          chatId,
          content: 'I am not a member of this chat!',
        });

      expect(res.status).toBe(403);
      expect(res.body.success).toBe(false);
      expect(res.body.error.code).toBe('CHAT_ACCESS_DENIED');
    });

    it('GET /api/messages/:chatId retrieves paginated messages for member', async () => {
      const res = await request(app)
        .get(`/api/messages/${chatId}?limit=10`)
        .set('Authorization', `Bearer ${tokenUser2}`);

      expect(res.status).toBe(200);
      expect(res.body.success).toBe(true);
      expect(Array.isArray(res.body.messages)).toBe(true);
      expect(res.body.messages.some((m) => m.id === msgId)).toBe(true);
    });

    it('GET /api/messages/:chatId rejects non-member access (403)', async () => {
      const res = await request(app)
        .get(`/api/messages/${chatId}`)
        .set('Authorization', `Bearer ${tokenUser3}`);

      expect(res.status).toBe(403);
      expect(res.body.success).toBe(false);
      expect(res.body.error.code).toBe('CHAT_ACCESS_DENIED');
    });

    it('PUT /api/messages/read/:chatId marks unread messages as read', async () => {
      const res = await request(app)
        .put(`/api/messages/read/${chatId}`)
        .set('Authorization', `Bearer ${tokenUser2}`);

      expect(res.status).toBe(200);
      expect(res.body.success).toBe(true);
    });
  });
});
