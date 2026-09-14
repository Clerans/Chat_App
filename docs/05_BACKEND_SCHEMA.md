# Database Schema & API / Socket Architecture — 05_BACKEND_SCHEMA.md
**Project**: Premium Secure Realtime Communication Platform  
**Database**: PostgreSQL 15+  
**Document Owner**: Senior Database & Backend Security Architect  

---

## 1. Relational Database Schema (PostgreSQL DDL)

```sql
-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    firebase_uid VARCHAR(128) UNIQUE NOT NULL,
    phone_number VARCHAR(32) UNIQUE,
    email VARCHAR(255) UNIQUE,
    name VARCHAR(100) NOT NULL DEFAULT 'User',
    profile_image TEXT,
    last_seen TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. Chats Table
CREATE TABLE IF NOT EXISTS chats (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    is_group BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 3. Chat Members Junction Table
CREATE TABLE IF NOT EXISTS chat_members (
    chat_id INT REFERENCES chats(id) ON DELETE CASCADE,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (chat_id, user_id)
);

-- 4. Messages Table
CREATE TABLE IF NOT EXISTS messages (
    id SERIAL PRIMARY KEY,
    chat_id INT REFERENCES chats(id) ON DELETE CASCADE,
    sender_id INT REFERENCES users(id) ON DELETE CASCADE,
    content TEXT,
    message_type VARCHAR(32) DEFAULT 'text', -- 'text' | 'image' | 'file'
    file_url TEXT,
    status VARCHAR(20) DEFAULT 'sent',        -- 'sending' | 'sent' | 'delivered' | 'read' | 'failed'
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 5. Performance and Lookup Indexes
CREATE INDEX IF NOT EXISTS idx_users_firebase_uid ON users(firebase_uid);
CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone_number);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_chat_members_user ON chat_members(user_id);
CREATE INDEX IF NOT EXISTS idx_chat_members_chat ON chat_members(chat_id);
CREATE INDEX IF NOT EXISTS idx_messages_chat_cursor ON messages(chat_id, created_at DESC, id DESC);
CREATE INDEX IF NOT EXISTS idx_messages_sender ON messages(sender_id);
CREATE INDEX IF NOT EXISTS idx_messages_unread ON messages(chat_id, sender_id, is_read);
```

---

## 2. Direct 1-to-1 Chat Uniqueness Invariant
To prevent concurrent duplicate conversation creation between two users (Alice and Bob), the database lookup checks membership across `cm1` and `cm2`:
```sql
SELECT c.id
FROM chats c
JOIN chat_members cm1 ON c.id = cm1.chat_id AND cm1.user_id = $1
JOIN chat_members cm2 ON c.id = cm2.chat_id AND cm2.user_id = $2
WHERE c.is_group = FALSE
LIMIT 1;
```
When creating, the transaction acquires a lock on the pair within a serialized `BEGIN ... COMMIT` block.

---

## 3. Deterministic Cursor Pagination
To avoid missing or duplicate items when multiple messages share identical millisecond timestamps:
```sql
SELECT id, chat_id, sender_id, content, message_type, file_url, status, is_read, created_at
FROM messages
WHERE chat_id = $1 
  AND (created_at < $2 OR (created_at = $2 AND id < $3))
ORDER BY created_at DESC, id DESC
LIMIT $4;
```

---

## 4. REST API Endpoint Specifications

| Method | Endpoint | Auth Required | Description |
|---|---|---|---|
| `GET` | `/health` | No | System health and timestamp check |
| `POST` | `/api/auth/sync` | Bearer Token | Idempotent sync of Firebase user with PostgreSQL |
| `GET` | `/api/auth/me` | Bearer Token | Fetch authenticated user's profile |
| `GET` | `/api/auth/users` | Bearer Token | Fetch directory of other active users for contacts list |
| `PUT` | `/api/auth/profile` | Bearer Token | Update display name and/or multipart avatar image |
| `POST` | `/api/chats` | Bearer Token | Get or create 1-to-1 conversation with `userId` |
| `GET` | `/api/chats` | Bearer Token | Fetch conversations for current user with last message & unread counts |
| `POST` | `/api/messages` | Bearer Token | Send text or multipart image message |
| `GET` | `/api/messages/:chatId` | Bearer Token | Fetch paginated messages for a conversation |
| `PUT` | `/api/messages/read/:chatId`| Bearer Token | Mark unread messages in conversation as read |

---

## 5. Realtime Socket.IO Protocol Specifications

### 5.1 Handshake & Authentication
- **Transport**: `websocket`, `polling`
- **Auth Token**: Handshake object `{ token: "<Firebase_Id_Token>" }`
- **Verification**: Verified via `firebaseAdmin.auth().verifyIdToken(token)`.

### 5.2 Socket Events
| Event Name | Direction | Payload | Description |
|---|---|---|---|
| `join_chat` | Client ➔ Server | `{ chatId: number }` | Join room `chat_{id}` after server validates membership |
| `leave_chat` | Client ➔ Server | `{ chatId: number }` | Leave room `chat_{id}` |
| `send_message` | Client ➔ Server | `{ chatId, content, messageType, tempId }` | Persist & broadcast message |
| `receive_message`| Server ➔ Room | `{ id, chatId, sender_id, content, status, tempId }` | Realtime message delivery |
| `typing_started` | Client ➔ Room | `{ chatId, userId, userName }` | Broadcast typing status |
| `typing_stopped` | Client ➔ Room | `{ chatId, userId }` | Broadcast typing end |
| `mark_read` | Client ➔ Server | `{ chatId }` | Mark messages read & broadcast `messages_read` |
| `messages_read` | Server ➔ Room | `{ chatId, readerId, readAt }` | Read receipt update |
| `user_online` | Server ➔ Global | `{ userId, lastSeen }` | Presence online event |
| `user_offline` | Server ➔ Global | `{ userId, lastSeen }` | Presence offline event |
