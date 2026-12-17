"use client";

import { useEffect, useState, type ReactNode } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { ErrorState, LoadingSkeleton } from "@/components/ui/states";
import { getUserFacingErrorMessage } from "@/lib/api-client";

type State<T> =
  | { status: "loading" }
  | { status: "ready"; value: T }
  | { status: "failed"; message: string };

export function ResourcePanel<T>({
  title,
  load,
  render,
}: {
  title: string;
  load: () => Promise<T>;
  render: (value: T) => ReactNode;
}) {
  const [state, setState] = useState<State<T>>({ status: "loading" });
  const [revision, setRevision] = useState(0);
  useEffect(() => {
    let active = true;
    load().then(
      (value) => {
        if (active) setState({ status: "ready", value });
      },
      (error: unknown) => {
        if (active)
          setState({ status: "failed", message: getUserFacingErrorMessage(error) });
      }
    );
    return () => {
      active = false;
    };
  }, [load, revision]);

  function retry() {
    setState({ status: "loading" });
    setRevision((previous) => previous + 1);
  }

  return (
    <Card>
      <CardHeader>
        <CardTitle>{title}</CardTitle>
      </CardHeader>
      <CardContent>
        {state.status === "loading" && <LoadingSkeleton />}
        {state.status === "failed" && (
          <ErrorState retry={retry}>{state.message}</ErrorState>
        )}
        {state.status === "ready" && render(state.value)}
      </CardContent>
    </Card>
  );
}
