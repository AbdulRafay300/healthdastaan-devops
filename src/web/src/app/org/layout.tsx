import { assertPortalRole } from "@/lib/role-guard";
import { PortalLayout, PortalNavItem } from "@/components/layout/PortalLayout";

const orgNavItems: PortalNavItem[] = [
  { title: "orgHome", href: "/org", iconName: "house" },
  { title: "orgStaff", href: "/org/staff", iconName: "users2" },
  { title: "orgReports", href: "/org/reports", iconName: "fileSpreadsheet" },
  { title: "orgAudits", href: "/org/audits", iconName: "shieldCheck" },
  { title: "orgNodes", href: "/org/nodes", iconName: "gitFork" },
  { title: "orgSettings", href: "/org/settings", iconName: "settings" },
  { title: "orgSessions", href: "/sessions", iconName: "keyRound" },
];

export default async function OrgLayout({ children }: { children: React.ReactNode }) {
  await assertPortalRole("org");
  return (
    <PortalLayout role="org" navItems={orgNavItems}>
      {children}
    </PortalLayout>
  );
}
