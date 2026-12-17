import { z } from "zod";

const envSchema = z.object({
  NEXT_PUBLIC_API_BASE_URL: z
    .string()
    .url("NEXT_PUBLIC_API_BASE_URL must be a valid URL")
    .default("http://localhost:3000"),
  INTERNAL_API_BASE_URL: z
    .string()
    .url("INTERNAL_API_BASE_URL must be a valid URL")
    .optional(),
  NEXT_PUBLIC_DEFAULT_LOCALE: z.enum(["en", "ur"]).default("en"),
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
});

const parseEnv = () => {
  const nodeEnv = process.env.NODE_ENV ?? "development";
  const defaultApiUrl =
    nodeEnv === "production" ? "https://api.healthdastaan.com" : "http://localhost:3000";

  const publicApiUrl = process.env.NEXT_PUBLIC_API_BASE_URL || defaultApiUrl;
  const internalApiUrl =
    process.env.INTERNAL_API_BASE_URL ||
    process.env.NEXT_PUBLIC_API_BASE_URL ||
    defaultApiUrl;

  const result = envSchema.safeParse({
    NEXT_PUBLIC_API_BASE_URL: publicApiUrl,
    INTERNAL_API_BASE_URL: internalApiUrl,
    NEXT_PUBLIC_DEFAULT_LOCALE: process.env.NEXT_PUBLIC_DEFAULT_LOCALE ?? "en",
    NODE_ENV: nodeEnv,
  });

  if (!result.success) {
    console.error("❌ Invalid environment configuration:", result.error.format());
    throw new Error(
      `Invalid environment configuration: ${JSON.stringify(result.error.flatten().fieldErrors)}`
    );
  }

  return result.data;
};

export const env = parseEnv();

/**
 * Returns the resolved API base URL.
 * In a server-side runtime (e.g. Server Component or Docker container),
 * INTERNAL_API_BASE_URL takes precedence so that containers can reach http://backend:3000
 * directly over the internal Docker network.
 * In the browser, NEXT_PUBLIC_API_BASE_URL is always used.
 */
export function getApiBaseUrl(): string {
  if (typeof window === "undefined") {
    return env.INTERNAL_API_BASE_URL || env.NEXT_PUBLIC_API_BASE_URL;
  }
  return env.NEXT_PUBLIC_API_BASE_URL;
}
