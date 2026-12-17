"use client";

import { useTranslations } from "next-intl";
import { Button } from "@/components/ui/button";

import { useAlert } from "@/components/ui/alert-system";
import { useEffect, useState } from "react";
import { Plus, Trash2, Copy, CheckCircle2, RefreshCw } from "lucide-react";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import {
  EmptyState,
  ErrorState,
  LoadingSkeleton,
  PageHeader,
} from "@/components/ui/states";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { FormField } from "@/components/ui/auth-fields";
import { Modal } from "@/components/ui/modal";
import { orgService } from "@/features/org/org-service";
import type { ApiClient } from "@/features/org/org-contracts";
import { getUserFacingErrorMessage } from "@/lib/api-client";

const AVAILABLE_SCOPES = ["fhir:read", "fhir:write", "appointments:read"];

export default function OrganizationNodesPage() {
  const { success } = useAlert();
  const t = useTranslations("clinical");
  const [clients, setClients] = useState<ApiClient[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [newName, setNewName] = useState("");
  const [selectedScopes, setSelectedScopes] = useState<string[]>(["fhir:read"]);
  const [submitting, setSubmitting] = useState(false);
  const [createdSecret, setCreatedSecret] = useState<{
    clientId: string;
    clientSecret: string;
  } | null>(null);
  const [revoking, setRevoking] = useState<string | null>(null);
  const [copiedId, setCopiedId] = useState<string | null>(null);

  const loadClients = async () => {
    setLoading(true);
    setError(null);
    try {
      const list = await orgService.listApiClients();
      setClients(Array.isArray(list) ? list : []);
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setClients([]);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    let active = true;
    orgService
      .listApiClients()
      .then((list) => {
        if (!active) return;
        setError(null);
        setClients(Array.isArray(list) ? list : []);
      })
      .catch((err) => {
        if (!active) return;
        setError(getUserFacingErrorMessage(err));
        setClients([]);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const toggleScope = (scope: string) => {
    setSelectedScopes((prev) =>
      prev.includes(scope) ? prev.filter((s) => s !== scope) : [...prev, scope]
    );
  };

  const handleCreateClient = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newName.trim() || selectedScopes.length === 0) return;
    setSubmitting(true);
    setError(null);
    try {
      const created = await orgService.createApiClient({
        name: newName.trim(),
        scopes: selectedScopes,
      });
      if (created.clientSecret) {
        setCreatedSecret({
          clientId: created.clientId,
          clientSecret: created.clientSecret,
        });
      }
      success(t("apiCreated"));
      setNewName("");
      setModalOpen(false);
      await loadClients();
    } catch (err) {
      setError(getUserFacingErrorMessage(err, t("provisionFailed")));
    } finally {
      setSubmitting(false);
    }
  };

  const handleRevoke = async (id: string) => {
    await orgService.revokeApiClient(id);
    success(t("apiRevoked"));
    await loadClients();
  };

  const handleCopy = (text: string, id: string) => {
    void navigator.clipboard.writeText(text);
    setCopiedId(id);
    setTimeout(() => setCopiedId(null), 2000);
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("apiClients")}
        description={t("apiDescription")}
        action={
          <div className="flex flex-wrap items-center gap-2">
            <Button
              variant="outline"
              size="sm"
              onClick={() => void loadClients()}
              disabled={loading}
              className="gap-1.5"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${loading ? "animate-spin" : ""}`} />
              {t("refresh")}
            </Button>
            <Button
              size="sm"
              onClick={() => setModalOpen(true)}
              className="gap-1.5 font-bold"
            >
              <Plus className="h-4 w-4" />
              {t("provision")}
            </Button>
          </div>
        }
      />

      {error && <ErrorState retry={() => void loadClients()}>{error}</ErrorState>}

      {createdSecret && (
        <div className="rounded-hd-xlarge border-hd-secondary/40 bg-hd-success-background text-hd-caption text-hd-primary dark:bg-hd-primary/30 dark:text-hd-text-primary space-y-2 border p-4">
          <div className="text-hd-secondary flex items-center gap-2 font-bold">
            <CheckCircle2 className="h-4 w-4" />
            {t("secretNotice")}
          </div>
          <div className="text-hd-caption grid gap-1 font-mono">
            <div>
              {t("clientId")} {createdSecret.clientId}
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <span className="min-w-0 break-all">
                {t("clientSecret")} <bdi>{createdSecret.clientSecret}</bdi>
              </span>
              <Button
                size="sm"
                variant="outline"
                onClick={() => handleCopy(createdSecret.clientSecret, "new-secret")}
              >
                {copiedId === "new-secret" ? t("copied") : t("copy")}
              </Button>
            </div>
          </div>
        </div>
      )}

      {loading ? (
        <Card>
          <LoadingSkeleton />
        </Card>
      ) : clients.length === 0 ? (
        error ? null : (
          <EmptyState>{t("noClients")}</EmptyState>
        )
      ) : (
        <div className="space-y-3">
          {clients.map((client) => (
            <Card key={client.id}>
              <CardHeader className="pb-2">
                <div className="flex flex-col justify-between gap-2 sm:flex-row sm:items-center">
                  <div>
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                        {client.name}
                      </span>
                      <Badge
                        variant={client.status === "active" ? "cleared" : "destructive"}
                      >
                        {t(client.status === "active" ? "statusActive" : "statusRevoked")}
                      </Badge>
                    </div>
                    <div className="text-hd-caption text-hd-text-disabled mt-1 flex items-center gap-2 font-mono">
                      <bdi className="break-all">{client.clientId}</bdi>
                      <Button
                        type="button"
                        variant="ghost"
                        size="icon"
                        aria-label={t("copyClientId")}
                        onClick={() => handleCopy(client.clientId, client.id)}
                        className="text-hd-secondary hover:underline"
                      >
                        <Copy className="h-3 w-3" />
                      </Button>
                      {copiedId === client.id && <span>{t("copied")}</span>}
                    </div>
                  </div>

                  {client.status === "active" && (
                    <Button
                      variant="ghost"
                      size="sm"
                      onClick={() => setRevoking(client.id)}
                      className="text-hd-caption text-hd-danger hover:bg-hd-danger-background gap-1"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                      {t("revoke")}
                    </Button>
                  )}
                </div>
              </CardHeader>
              <CardContent className="text-hd-caption flex flex-wrap items-center gap-1.5 pt-0">
                {client.scopes?.map((scope) => (
                  <Badge
                    key={t.has(scope) ? t(scope) : scope}
                    variant="outline"
                    className="text-hd-caption font-mono"
                  >
                    {scope}
                  </Badge>
                ))}
              </CardContent>
            </Card>
          ))}
        </div>
      )}

      {revoking && (
        <ConfirmDialog
          title={t("revokeTitle")}
          consequence={t("revokeConsequence")}
          action={t("revoke")}
          reasonRequired
          onConfirm={() => handleRevoke(revoking)}
          onClose={() => setRevoking(null)}
        />
      )}
      {modalOpen && (
        <Modal
          label={t("provisionTitle")}
          busy={submitting}
          onClose={() => setModalOpen(false)}
        >
          <h3 className="text-hd-body text-hd-primary dark:text-hd-text-primary font-extrabold">
            {t("provisionTitle")}
          </h3>
          <form onSubmit={handleCreateClient} className="mt-4 space-y-4">
            <FormField
              id="client-name"
              label={t("clientName")}
              required
              hint={t("clientExample")}
            >
              <Input
                id="client-name"
                required
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
              />
            </FormField>

            <fieldset className="space-y-2">
              <legend>{t("scopes")}</legend>
              <div className="text-hd-caption space-y-1.5">
                {AVAILABLE_SCOPES.map((scope) => (
                  <label
                    key={scope}
                    className="text-hd-text-secondary min-h-hd-target flex items-center gap-2"
                  >
                    <input
                      type="checkbox"
                      checked={selectedScopes.includes(scope)}
                      onChange={() => toggleScope(scope)}
                    />
                    <span>{t(scope)}</span>
                  </label>
                ))}
              </div>
            </fieldset>

            <div className="flex flex-wrap justify-end gap-2 pt-2">
              <Button
                type="button"
                variant="outline"
                onClick={() => setModalOpen(false)}
                disabled={submitting}
              >
                {t("cancel")}
              </Button>
              <Button
                type="submit"
                disabled={submitting || selectedScopes.length === 0}
                className="font-bold"
              >
                {t(submitting ? "provisioning" : "generate")}
              </Button>
            </div>
          </form>
        </Modal>
      )}
    </div>
  );
}
