const assert = require('node:assert/strict');
const { PrismaClient } = require('@prisma/client');

const db = new PrismaClient();
const patientUser = '8d100000-0000-4000-8000-000000000001';

async function check() {
  const [role] = await db.$queryRaw`
    SELECT current_database() AS database, rolname AS role, rolsuper, rolbypassrls,
           NOT has_schema_privilege(current_user, 'public', 'CREATE') AS no_ddl,
           NOT has_table_privilege(current_user, '_prisma_migrations', 'UPDATE') AS migration_protected,
           NOT has_table_privilege(current_user, 'audit_log', 'UPDATE') AS audit_protected,
           current_setting('server_version_num')::int / 10000 AS major,
           EXISTS (SELECT FROM pg_extension WHERE extname = 'vector') AS vector,
           (SELECT relrowsecurity AND relforcerowsecurity FROM pg_class WHERE oid = 'patients'::regclass) AS forced
    FROM pg_roles WHERE rolname = current_user
  `;
  assert.deepEqual(role, {
    database: 'hd_devops', role: 'healthdastaan_app', rolsuper: false, rolbypassrls: false,
    no_ddl: true, migration_protected: true, audit_protected: true, major: 16, vector: true, forced: true,
  });
  assert.equal(await db.patient.count(), 0);
  await db.$transaction(async (tx) => {
    await tx.$queryRaw`SELECT set_config('app.user_id', ${patientUser}, true)`;
    const patients = await tx.patient.findMany({ select: { userId: true } });
    assert.deepEqual(patients, [{ userId: patientUser }]);
  });
  assert.equal(await db.patient.count(), 0);
  console.log('PASS PostgreSQL 16, vector, restricted role, forced RLS and transaction isolation');
}

check().catch(() => {
  console.error('FAIL database identity, privilege or RLS assertion');
  process.exitCode = 1;
}).finally(() => db.$disconnect());
