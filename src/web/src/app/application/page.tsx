"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useCallback, useEffect, useState } from "react";
import { apiClient, getUserFacingErrorMessage, unwrapEnvelope } from "@/lib/api-client";
import { Button } from "@/components/ui/button";
import { StatusChip } from "@/components/ui/status-chip";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import { Select } from "@/components/ui/auth-fields";
import { FileUpload } from "@/components/ui/file-upload";
import { ErrorState, LoadingSkeleton, PageHeader } from "@/components/ui/states";

type Credential = { id: string; docType: string; fileName: string; status: string };
type Application = {
  verificationStatus: string;
  rejectionReason?: string;
  credentials: Credential[];
};
const endpoint = "/v1/practitioners/me/application";
const credentials = "/v1/practitioners/me/credentials";

export default function ApplicationPage() {
  const t = useTranslations("application");
  const [data, setData] = useState<Application>();
  const [error, setError] = useState<string>();
  const [busy, setBusy] = useState(false);
  const [deleting, setDeleting] = useState<string>();
  const [kind, setKind] = useState("pmdc_license");
  const load = useCallback(async () => {
    setError(undefined);
    try {
      setData(unwrapEnvelope<Application>(await apiClient(endpoint)));
    } catch (cause) {
      setError(getUserFacingErrorMessage(cause));
    }
  }, []);
  useEffect(() => {
    const timer = setTimeout(() => void load(), 0);
    return () => clearTimeout(timer);
  }, [load]);

  async function act(operation: () => Promise<unknown>) {
    setBusy(true);
    setError(undefined);
    try {
      await operation();
      await load();
    } catch (cause) {
      setError(getUserFacingErrorMessage(cause));
    } finally {
      setBusy(false);
    }
  }

  async function pick(file: File, docType: string, id?: string) {
    if (
      !["application/pdf", "image/jpeg", "image/png"].includes(file.type) ||
      !file.size ||
      file.size > 5 * 1024 * 1024
    ) {
      setError(t("invalid"));
      return;
    }
    const expected =
      file.type === "application/pdf"
        ? [0x25, 0x50, 0x44, 0x46]
        : file.type === "image/jpeg"
          ? [0xff, 0xd8, 0xff]
          : [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    const header = new Uint8Array(await file.slice(0, expected.length + 1).arrayBuffer());
    if (
      header.length <= expected.length ||
      expected.some((byte, index) => header[index] !== byte)
    ) {
      setError(t("invalid"));
      return;
    }
    void act(async () => {
      const body = new FormData();
      body.set("docType", docType);
      body.set("file", file);
      await apiClient.post(credentials, body);
      if (id) {
        try {
          await apiClient.delete(credentials + "/" + encodeURIComponent(id));
        } catch (cause) {
          await load();
          throw cause;
        }
      }
    });
  }

  const editable =
    data?.verificationStatus === "pending" || data?.verificationStatus === "rejected";
  return (
    <main className="mx-auto max-w-2xl space-y-4 p-6">
      <PageHeader title={t("title")} />
      {error && <ErrorState retry={() => void load()}>{error}</ErrorState>}
      {((!data && !error) || busy) && <LoadingSkeleton />}
      {data && (
        <>
          <StatusChip domain="doctor-verification" value={data.verificationStatus} />
          {data.verificationStatus === "pending" && (
            <p>
              {t(
                data.credentials.some(
                  (item) => item.status === "pending" || item.status === "approved"
                )
                  ? "ready"
                  : "missing"
              )}
            </p>
          )}
          {data.rejectionReason && <p>{data.rejectionReason}</p>}
          {editable && (
            <>
              <label>
                {t("type")}{" "}
                <Select value={kind} onChange={(event) => setKind(event.target.value)}>
                  <option value="pmdc_license">{t("license")}</option>
                  <option value="degree">{t("degree")}</option>
                  <option value="national_id">{t("id")}</option>
                </Select>
              </label>
              <FileUpload
                disabled={busy}
                label={t("pick")}
                onPick={(file) => pick(file, kind)}
              />
            </>
          )}
          <ul className="space-y-3">
            {data.credentials.map((item) => (
              <li key={item.id} className="rounded-hd-field border-hd-border border p-4">
                <p className="break-all">
                  <bdi>{item.fileName}</bdi>
                </p>
                {editable && item.status === "pending" && (
                  <>
                    <FileUpload
                      disabled={busy}
                      label={t("replace")}
                      onPick={(file) => pick(file, item.docType, item.id)}
                    />
                    <Button
                      disabled={busy}
                      variant="destructive"
                      onClick={() => setDeleting(item.id)}
                    >
                      {t("delete")}
                    </Button>
                  </>
                )}
              </li>
            ))}
          </ul>
          {data.verificationStatus === "rejected" && (
            <Button
              disabled={
                busy || !data.credentials.some((item) => item.status === "pending")
              }
              onClick={() => void act(() => apiClient.post(endpoint + "/resubmit", {}))}
            >
              {t("resubmit")}
            </Button>
          )}
        </>
      )}
      {deleting && (
        <ConfirmDialog
          title={t("deleteTitle")}
          consequence={t("deleteHint")}
          action={t("delete")}
          reasonRequired
          onClose={() => setDeleting(undefined)}
          onConfirm={async () => {
            await apiClient.delete(credentials + "/" + encodeURIComponent(deleting));
            await load();
          }}
        />
      )}
      <Link href="/login">{t("back")}</Link>
    </main>
  );
}
