import type { OtpChannel } from "./auth-contracts";

export interface StoredRegistrationChallenge {
  id: string;
  identifier: string;
  email?: string;
  phone?: string;
  unverifiedChannels?: OtpChannel[];
  availableAt: number;
  channelAvailableAt?: Partial<Record<OtpChannel, number>>;
}

export function rememberRegistration(
  id: string,
  identifierOrMeta:
    | string
    | {
        identifier: string;
        email?: string;
        phone?: string;
        unverifiedChannels?: OtpChannel[];
      },
  retryAfterSeconds: number
) {
  if (!id || typeof window === "undefined") return;
  const meta =
    typeof identifierOrMeta === "string"
      ? { identifier: identifierOrMeta }
      : identifierOrMeta;
  const until = Date.now() + retryAfterSeconds * 1000;
  const payload: StoredRegistrationChallenge = {
    id,
    identifier: meta.identifier,
    email: meta.email,
    phone: meta.phone,
    unverifiedChannels: meta.unverifiedChannels,
    availableAt: until,
    channelAvailableAt: {
      email: until,
      phone: until,
    },
  };
  sessionStorage.setItem("hd_registration_challenge", JSON.stringify(payload));
}
