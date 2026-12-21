import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Collects everything the server needs in dist/standalone, which deploy/publish.ps1 packs into a release.
  output: 'standalone',
};

export default nextConfig;
