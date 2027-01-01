import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // The site is fully static — every page is known at build time,
  // so export plain HTML that can be hosted anywhere.
  output: "export",
  images: { unoptimized: true },
  trailingSlash: true,
};

export default nextConfig;
