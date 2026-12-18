BEGIN;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO healthdastaan_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO healthdastaan_app;
REVOKE ALL ON "_prisma_migrations" FROM healthdastaan_app;
REVOKE UPDATE, DELETE ON audit_log, patient_merge_history, record_versions FROM healthdastaan_app;
REVOKE DELETE ON payments, record_correction_requests, profile_change_requests, practitioner_categories FROM healthdastaan_app;
REVOKE INSERT ON practitioner_categories FROM healthdastaan_app;
REVOKE INSERT, UPDATE, DELETE ON qualifications, specializations,
  practitioner_category_qualifications, practitioner_category_specializations FROM healthdastaan_app;
COMMIT;
