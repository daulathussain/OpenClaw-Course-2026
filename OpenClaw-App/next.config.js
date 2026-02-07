/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  // Allow connections to your OpenClaw server
  async rewrites() {
    return [
      {
        source: '/api/openclaw/:path*',
        destination: `${process.env.NEXT_PUBLIC_OPENCLAW_API_URL || 'http://localhost:18789'}/api/:path*`,
      },
    ];
  },
  // WebSocket proxy is handled client-side
};

module.exports = nextConfig;
