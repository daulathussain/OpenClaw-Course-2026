# Step 7: OpenClaw API Reference

## Overview
This document describes the API endpoints and WebSocket events you'll use to connect your frontend application to OpenClaw.

---

## Authentication

All API requests require authentication using your Gateway Token.

### Header Format:
```
Authorization: Bearer YOUR_GATEWAY_TOKEN
```

### Example:
```
Authorization: Bearer ocgw_xxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

---

## Base URL

Replace with your actual domain:
```
https://openclaw.yourdomain.com
```

---

## REST API Endpoints

### 1. Health Check

**Check if server is running**

```http
GET /api/health
```

**Response:**
```json
{
  "status": "ok",
  "version": "2026.1.24",
  "uptime": 3600
}
```

**No authentication required.**

---

### 2. Create Chat Session

**Start a new conversation session**

```http
POST /api/sessions
Authorization: Bearer YOUR_GATEWAY_TOKEN
Content-Type: application/json

{
  "name": "My Task Session",
  "model": "gpt-4o",
  "systemPrompt": "You are a helpful assistant."
}
```

**Response:**
```json
{
  "id": "session_abc123",
  "name": "My Task Session",
  "model": "gpt-4o",
  "createdAt": "2026-02-03T10:00:00Z",
  "status": "active"
}
```

---

### 3. List Sessions

**Get all chat sessions**

```http
GET /api/sessions
Authorization: Bearer YOUR_GATEWAY_TOKEN
```

**Response:**
```json
{
  "sessions": [
    {
      "id": "session_abc123",
      "name": "My Task Session",
      "status": "active",
      "createdAt": "2026-02-03T10:00:00Z",
      "lastMessageAt": "2026-02-03T10:05:00Z"
    }
  ]
}
```

---

### 4. Get Session Details

**Get a specific session**

```http
GET /api/sessions/:sessionId
Authorization: Bearer YOUR_GATEWAY_TOKEN
```

**Response:**
```json
{
  "id": "session_abc123",
  "name": "My Task Session",
  "model": "gpt-4o",
  "status": "active",
  "messages": 15,
  "createdAt": "2026-02-03T10:00:00Z"
}
```

---

### 5. Get Session Messages

**Get all messages in a session**

```http
GET /api/sessions/:sessionId/messages
Authorization: Bearer YOUR_GATEWAY_TOKEN
```

**Response:**
```json
{
  "messages": [
    {
      "id": "msg_001",
      "role": "user",
      "content": "Help me write a Python script",
      "timestamp": "2026-02-03T10:00:00Z"
    },
    {
      "id": "msg_002",
      "role": "assistant",
      "content": "I'll help you write a Python script...",
      "timestamp": "2026-02-03T10:00:05Z",
      "thinking": [
        {
          "step": 1,
          "thought": "User wants a Python script",
          "action": "Analyzing requirements"
        }
      ]
    }
  ]
}
```

---

### 6. Send Message (Non-Streaming)

**Send a message and get complete response**

```http
POST /api/sessions/:sessionId/messages
Authorization: Bearer YOUR_GATEWAY_TOKEN
Content-Type: application/json

{
  "content": "Write a function to calculate fibonacci numbers",
  "attachments": []
}
```

**Response:**
```json
{
  "id": "msg_003",
  "role": "assistant",
  "content": "Here's a function to calculate fibonacci numbers:\n\n```python\ndef fibonacci(n):\n    ...\n```",
  "timestamp": "2026-02-03T10:01:00Z",
  "usage": {
    "promptTokens": 50,
    "completionTokens": 150,
    "totalTokens": 200
  }
}
```

---

### 7. Send Message (Streaming)

**Send a message and receive streaming response**

```http
POST /api/sessions/:sessionId/messages/stream
Authorization: Bearer YOUR_GATEWAY_TOKEN
Content-Type: application/json

{
  "content": "Explain quantum computing step by step"
}
```

**Response (Server-Sent Events):**
```
event: start
data: {"messageId": "msg_004"}

event: thinking
data: {"step": 1, "thought": "Breaking down quantum computing concepts"}

event: delta
data: {"content": "Quantum "}

event: delta
data: {"content": "computing "}

event: delta
data: {"content": "is..."}

event: done
data: {"messageId": "msg_004", "usage": {"totalTokens": 500}}
```

---

### 8. Delete Session

**Delete a chat session**

```http
DELETE /api/sessions/:sessionId
Authorization: Bearer YOUR_GATEWAY_TOKEN
```

**Response:**
```json
{
  "success": true,
  "message": "Session deleted"
}
```

---

### 9. Get Available Models

**List available AI models**

```http
GET /api/models
Authorization: Bearer YOUR_GATEWAY_TOKEN
```

**Response:**
```json
{
  "models": [
    {
      "id": "gpt-4o",
      "name": "GPT-4o",
      "provider": "openai",
      "maxTokens": 128000,
      "available": true
    },
    {
      "id": "gpt-4-turbo",
      "name": "GPT-4 Turbo",
      "provider": "openai",
      "maxTokens": 128000,
      "available": true
    }
  ]
}
```

---

## WebSocket API

### Connection

**WebSocket URL:**
```
wss://openclaw.yourdomain.com/ws
```

**Connection with Authentication:**
```javascript
const ws = new WebSocket('wss://openclaw.yourdomain.com/ws', [], {
  headers: {
    'Authorization': 'Bearer YOUR_GATEWAY_TOKEN'
  }
});

// Or using query parameter
const ws = new WebSocket('wss://openclaw.yourdomain.com/ws?token=YOUR_GATEWAY_TOKEN');
```

---

### WebSocket Events (Client → Server)

#### Subscribe to Session
```json
{
  "type": "subscribe",
  "sessionId": "session_abc123"
}
```

#### Send Message
```json
{
  "type": "message",
  "sessionId": "session_abc123",
  "content": "Your message here",
  "stream": true
}
```

#### Cancel Request
```json
{
  "type": "cancel",
  "sessionId": "session_abc123"
}
```

#### Ping (Keep-alive)
```json
{
  "type": "ping"
}
```

---

### WebSocket Events (Server → Client)

#### Connected
```json
{
  "type": "connected",
  "connectionId": "conn_xyz789"
}
```

#### Subscribed
```json
{
  "type": "subscribed",
  "sessionId": "session_abc123"
}
```

#### Message Start
```json
{
  "type": "message_start",
  "sessionId": "session_abc123",
  "messageId": "msg_005"
}
```

#### Thinking Step (Real-time AI reasoning)
```json
{
  "type": "thinking",
  "sessionId": "session_abc123",
  "messageId": "msg_005",
  "step": {
    "number": 1,
    "thought": "Analyzing the user's request",
    "action": "planning",
    "status": "in_progress"
  }
}
```

#### Content Delta (Streaming text)
```json
{
  "type": "delta",
  "sessionId": "session_abc123",
  "messageId": "msg_005",
  "content": "Here is the next part of the response..."
}
```

#### Tool Use (When AI uses tools)
```json
{
  "type": "tool_use",
  "sessionId": "session_abc123",
  "messageId": "msg_005",
  "tool": {
    "name": "web_search",
    "input": {"query": "latest news"},
    "status": "running"
  }
}
```

#### Tool Result
```json
{
  "type": "tool_result",
  "sessionId": "session_abc123",
  "messageId": "msg_005",
  "tool": {
    "name": "web_search",
    "result": "Found 10 results...",
    "status": "completed"
  }
}
```

#### Message Complete
```json
{
  "type": "message_complete",
  "sessionId": "session_abc123",
  "messageId": "msg_005",
  "message": {
    "id": "msg_005",
    "role": "assistant",
    "content": "Full response content...",
    "timestamp": "2026-02-03T10:05:00Z"
  },
  "usage": {
    "promptTokens": 100,
    "completionTokens": 500,
    "totalTokens": 600
  }
}
```

#### Error
```json
{
  "type": "error",
  "code": "rate_limit_exceeded",
  "message": "Too many requests. Please wait."
}
```

#### Pong (Keep-alive response)
```json
{
  "type": "pong",
  "timestamp": 1706956800000
}
```

---

## Real-Time Progress Events

These events allow you to show step-by-step progress in your frontend:

### Task Progress
```json
{
  "type": "task_progress",
  "sessionId": "session_abc123",
  "task": {
    "id": "task_001",
    "description": "Writing Python function",
    "status": "in_progress",
    "progress": 45,
    "steps": [
      {"name": "Analyzing requirements", "status": "completed"},
      {"name": "Writing function signature", "status": "completed"},
      {"name": "Implementing logic", "status": "in_progress"},
      {"name": "Adding error handling", "status": "pending"},
      {"name": "Testing", "status": "pending"}
    ]
  }
}
```

### File Operation
```json
{
  "type": "file_operation",
  "sessionId": "session_abc123",
  "operation": {
    "type": "write",
    "path": "/workspace/script.py",
    "status": "completed"
  }
}
```

### Command Execution
```json
{
  "type": "command_execution",
  "sessionId": "session_abc123",
  "command": {
    "command": "python script.py",
    "status": "running",
    "output": "Running tests..."
  }
}
```

---

## Error Codes

| Code | Description |
|------|-------------|
| `invalid_token` | Gateway token is invalid or expired |
| `session_not_found` | Session ID doesn't exist |
| `rate_limit_exceeded` | Too many requests |
| `model_unavailable` | Requested model not available |
| `api_error` | Error from AI provider |
| `internal_error` | Server error |

---

## Rate Limits

| Endpoint | Limit |
|----------|-------|
| REST API | 100 requests/minute |
| WebSocket messages | 60 messages/minute |
| Concurrent sessions | 10 per token |

---

## Example: Complete Flow

### 1. Create Session
```javascript
const response = await fetch('https://openclaw.yourdomain.com/api/sessions', {
  method: 'POST',
  headers: {
    'Authorization': 'Bearer YOUR_TOKEN',
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({ name: 'My Session' })
});
const session = await response.json();
```

### 2. Connect WebSocket
```javascript
const ws = new WebSocket(`wss://openclaw.yourdomain.com/ws?token=YOUR_TOKEN`);
ws.onopen = () => {
  ws.send(JSON.stringify({ type: 'subscribe', sessionId: session.id }));
};
```

### 3. Send Message with Streaming
```javascript
ws.send(JSON.stringify({
  type: 'message',
  sessionId: session.id,
  content: 'Build me a todo app',
  stream: true
}));
```

### 4. Handle Events
```javascript
ws.onmessage = (event) => {
  const data = JSON.parse(event.data);

  switch (data.type) {
    case 'thinking':
      console.log('AI is thinking:', data.step.thought);
      break;
    case 'delta':
      console.log('New content:', data.content);
      break;
    case 'task_progress':
      console.log('Progress:', data.task.progress + '%');
      break;
    case 'message_complete':
      console.log('Done!', data.message.content);
      break;
  }
};
```

---

## Next Step

With the API understood, proceed to building your frontend:
**Go to [OpenClaw-App](../OpenClaw-App/)** folder for the frontend application.
