"use client";

import { useSyncExternalStore } from "react";
import { PortalLayout, type PortalNavItem } from "@/components/layout/PortalLayout";
import { ActiveSessionsView } from "@/components/portal/ActiveSessionsView";
import { authService, subscribeAuth } from "@/features/auth/auth-service";

const doctorNavItems: PortalNavItem[] = [
  { title: "doctorHome", href: "/doctor", iconName: "stethoscope" },
  { title: "doctorPatients", href: "/doctor/patients", iconName: "users" },
  {
    title: "doctorSchedule",
    href: "/doctor/schedule",
    iconName: "calendar",
    featureKey: "appointments",
  },
  { title: "doctorRecords", href: "/doctor/records", iconName: "fileHeart" },
  {
    title: "doctorMental",
    href: "/doctor/mental-health",
    iconName: "brainCircuit",
    featureKey: "mental_health",
  },
  { title: "doctorSettings", href: "/doctor/settings", iconName: "settings" },
  { title: "doctorSessions", href: "/sessions", iconName: "keyRound" },
];

const orgNavItems: PortalNavItem[] = [
  { title: "orgHome", href: "/org", iconName: "building" },
  { title: "orgStaff", href: "/org/staff", iconName: "users2" },
  { title: "orgReports", href: "/org/reports", iconName: "fileSpreadsheet" },
  { title: "orgAudits", href: "/org/audits", iconName: "shieldCheck" },
  { title: "orgNodes", href: "/org/nodes", iconName: "gitFork" },
  { title: "orgSettings", href: "/org/settings", iconName: "settings" },
  { title: "orgSessions", href: "/sessions", iconName: "keyRound" },
];

export default function SessionsPage() {
  const role = useSyncExternalStore(
    subscribeAuth,
    () => authService.getPortalRole() ?? "doctor",
    () => "doctor" as const
  );

  return (
    <PortalLayout role={role} navItems={role === "org" ? orgNavItems : doctorNavItems}>
      <ActiveSessionsView />
    </PortalLayout>
  );
}
