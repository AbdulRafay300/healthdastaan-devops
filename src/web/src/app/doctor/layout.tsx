import { assertPortalRole } from "@/lib/role-guard";
import { PortalLayout, PortalNavItem } from "@/components/layout/PortalLayout";

const doctorNavItems: PortalNavItem[] = [
  { title: "doctorHome", href: "/doctor", iconName: "house" },
  { title: "doctorPatients", href: "/doctor/patients", iconName: "users" },
  {
    title: "doctorSchedule",
    href: "/doctor/schedule",
    iconName: "calendarDays",
    featureKey: "appointments",
  },
  { title: "doctorRecords", href: "/doctor/records", iconName: "fileText" },
  {
    title: "doctorMental",
    href: "/doctor/mental-health",
    iconName: "brainCircuit",
    featureKey: "mental_health",
  },
  { title: "doctorSettings", href: "/doctor/settings", iconName: "settings" },
  { title: "doctorSessions", href: "/sessions", iconName: "keyRound" },
];

export default async function DoctorLayout({ children }: { children: React.ReactNode }) {
  await assertPortalRole("doctor");
  return (
    <PortalLayout role="doctor" navItems={doctorNavItems}>
      {children}
    </PortalLayout>
  );
}
