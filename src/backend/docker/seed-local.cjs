const { readFileSync } = require('node:fs');
const bcrypt = require('bcrypt');
const { AdminRole, PrismaClient } = require('@prisma/client');
const { queueFhirSyncInTx } = require('./outbox.util');
const { SYSTEM_ORGANIZATION_ID } = require('./constants');

const prisma = new PrismaClient();
const patients = [
  { id: '8d100000-0000-4000-8000-000000000001', email: 'patient.one@example.invalid', familyName: 'One', secret: 'demo_patient' },
  { id: '8d100000-0000-4000-8000-000000000002', email: 'patient.two@example.invalid', familyName: 'Two', secret: 'demo_patient_two' },
];
const clinicId = '8d100000-0000-4000-8000-000000000010';
const flags = [
  'auth.register.patient', 'auth.register.practitioner', 'auth.login', 'auth.forgot_password',
  'appointments', 'appointments.create', 'phr.document_upload', 'organizations.register',
  'consents.grant', 'consents.withdraw',
];

async function seed() {
  const accounts = [
    ...patients.map((patient) => ({ ...patient, role: 'patient' })),
    { email: 'staff@example.invalid', role: 'org_staff', secret: 'demo_staff' },
    { email: 'admin@example.invalid', role: 'admin', secret: 'demo_admin' },
  ];
  const credentials = await Promise.all(accounts.map(async (account) => ({
    ...account,
    passwordHash: await bcrypt.hash(readFileSync('/run/secrets/' + account.secret, 'utf8').trim(), 12),
  })));

  await prisma.$transaction(async (tx) => {
    await tx.$queryRaw`SELECT set_config('app.is_admin', 'true', true)`;
    await tx.organization.upsert({
      where: { id: SYSTEM_ORGANIZATION_ID },
      create: { id: SYSTEM_ORGANIZATION_ID, name: 'HealthDastaan Patient Self-Reported',
        typeCode: 'system', isSystem: true, status: 'verified', country: 'PK' },
      update: {},
    });
    await tx.organization.upsert({
      where: { id: clinicId },
      create: { id: clinicId, name: 'Synthetic DevOps Clinic', status: 'verified',
        typeCode: 'hospital', country: 'PK' },
      update: {},
    });
    await tx.systemFeatureFlag.createMany({
      data: flags.map((key) => ({ key, isEnabled: true })),
      skipDuplicates: true,
    });

    for (const account of credentials) {
      const user = await tx.user.upsert({
        where: { email: account.email },
        create: { id: account.id, email: account.email, passwordHash: account.passwordHash,
          status: 'active', role: account.role, emailVerifiedAt: new Date(), nationalityCode: 'PK' },
        update: {},
      });
      if (account.role === 'admin') {
        await tx.adminProfile.upsert({
          where: { userId: user.id },
          create: { userId: user.id, isSuperAdmin: true, roles: Object.values(AdminRole) },
          update: {},
        });
      } else if (account.role === 'org_staff') {
        await tx.organizationMember.upsert({
          where: { userId_organizationId: { userId: user.id, organizationId: clinicId } },
          create: { userId: user.id, organizationId: clinicId, staffRole: 'staff', status: 'active' },
          update: {},
        });
      } else {
        const patient = await tx.patient.upsert({
          where: { userId: user.id },
          create: { userId: user.id, givenName: 'Synthetic', familyName: account.familyName },
          update: {},
        });
        const existingSync = await tx.fhirSyncOutbox.findFirst({
          where: { resourceType: 'Patient', resourceId: patient.id, status: { in: ['pending', 'processing', 'synced'] } },
          select: { id: true },
        });
        if (!existingSync) {
          await queueFhirSyncInTx(tx, {
            organizationId: SYSTEM_ORGANIZATION_ID,
            patientId: patient.id,
            resourceId: patient.id,
            resourceType: 'Patient',
          });
        }
      }
    }
  });
  console.log('Synthetic DevOps data initialized.');
}

seed().catch(() => {
  console.error('Synthetic DevOps seed failed.');
  process.exitCode = 1;
}).finally(() => prisma.$disconnect());
