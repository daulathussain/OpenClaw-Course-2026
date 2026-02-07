# OpenClaw Frontend Application

A real-time dashboard for OpenClaw AI Assistant with live progress tracking and step-by-step visualization.

## Features

- **Real-time Chat**: Send messages and receive streaming responses
- **Live Progress View**: See AI thinking process in real-time
- **Step-by-Step Display**: Track task progress with visual indicators
- **WebSocket Connection**: Instant updates without polling
- **Responsive Design**: Works on desktop and mobile
- **Dark Theme**: Easy on the eyes

## Quick Start

### Prerequisites

- Node.js 18+ installed
- OpenClaw server running (see Hostinger folder)
- Gateway token from OpenClaw setup

### Installation

```bash
# Navigate to app directory
cd OpenClaw-App

# Install dependencies
npm install

# Copy environment file
cp .env.example .env.local

# Edit .env.local with your values
nano .env.local
```

### Configuration

Edit `.env.local`:

```env
# Your OpenClaw server URL
NEXT_PUBLIC_OPENCLAW_API_URL=https://openclaw.yourdomain.com

# WebSocket URL
NEXT_PUBLIC_OPENCLAW_WS_URL=wss://openclaw.yourdomain.com/ws

# Your Gateway Token
NEXT_PUBLIC_OPENCLAW_TOKEN=ocgw_your-token-here
```

### Development

```bash
# Start development server
npm run dev

# Open http://localhost:3000
```

### Production Build

```bash
# Build for production
npm run build

# Start production server
npm start
```

## Project Structure

```
OpenClaw-App/
├── src/
│   ├── app/                 # Next.js app router
│   │   ├── layout.tsx       # Root layout
│   │   ├── page.tsx         # Main page
│   │   └── globals.css      # Global styles
│   ├── components/          # React components
│   │   ├── ChatInput.tsx    # Message input
│   │   ├── MessageBubble.tsx# Message display
│   │   ├── Sidebar.tsx      # Session sidebar
│   │   ├── ThinkingSteps.tsx# AI reasoning display
│   │   ├── TaskProgress.tsx # Progress tracking
│   │   └── LiveView.tsx     # Real-time activity
│   ├── hooks/               # Custom React hooks
│   ├── lib/                 # Utilities & API
│   │   ├── api.ts           # REST API client
│   │   ├── websocket.ts     # WebSocket client
│   │   └── utils.ts         # Helper functions
│   ├── store/               # State management
│   │   └── chat-store.ts    # Zustand store
│   └── types/               # TypeScript types
├── public/                  # Static assets
├── .env.example             # Environment template
├── next.config.js           # Next.js config
├── tailwind.config.js       # Tailwind config
└── package.json             # Dependencies
```

## Connecting to OpenClaw Server

1. **Get your Gateway Token** from the OpenClaw setup:

   ```bash
   cat ~/.openclaw/.env | grep OPENCLAW_GATEWAY_TOKEN
   ```

2. **Update `.env.local`** with your server URL and token

3. **Start the frontend**:

   ```bash
   npm run dev
   ```

4. **Open** http://localhost:3000

## API Integration

### REST Endpoints

| Endpoint                     | Method | Description    |
| ---------------------------- | ------ | -------------- |
| `/api/health`                | GET    | Health check   |
| `/api/sessions`              | GET    | List sessions  |
| `/api/sessions`              | POST   | Create session |
| `/api/sessions/:id/messages` | GET    | Get messages   |
| `/api/sessions/:id/messages` | POST   | Send message   |

### WebSocket Events

Connect to: `wss://your-server/ws?token=YOUR_TOKEN`

**Client → Server:**

- `subscribe`: Subscribe to session
- `message`: Send chat message
- `cancel`: Cancel request

**Server → Client:**

- `thinking`: AI reasoning step
- `delta`: Streaming content
- `task_progress`: Task progress update
- `message_complete`: Final response

## Deployment

### Option 1: Vercel (Recommended)

```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
vercel
```

### Option 2: Self-hosted

```bash
# Build
npm run build

# Start with PM2
pm2 start npm --name "openclaw-app" -- start
```

### Option 3: Docker

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build
EXPOSE 3000
CMD ["npm", "start"]
```

## Troubleshooting

### WebSocket won't connect

1. Check your server URL ends without trailing slash
2. Verify token is correct
3. Ensure CORS is configured on server
4. Check browser console for errors

### Messages not appearing

1. Verify WebSocket connection status
2. Check if session is subscribed
3. Look for errors in browser console

### Styles not loading

```bash
# Rebuild Tailwind
npm run build
```
