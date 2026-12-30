-- Papéis do banco do Jarvis no VPS (item 5000 do Nexus). Rodado pelo instalar.sh; as senhas chegam por variável do psql.
\set ON_ERROR_STOP on
select format('create role %I nologin', r) from unnest(array['jarvis_worker','jarvis_painel','supabase_admin','anon','authenticated','service_role']) r
 where not exists (select 1 from pg_roles where rolname = r) \gexec
select format('create role %I login', r) from unnest(array['jarvis_worker_login','jarvis_painel_login','supabase_auth_admin']) r
 where not exists (select 1 from pg_roles where rolname = r) \gexec
alter role jarvis_worker_login password :'worker';
alter role jarvis_painel_login password :'painel';
alter role supabase_auth_admin password :'auth';
grant jarvis_worker to jarvis_worker_login;
grant jarvis_painel to jarvis_painel_login;
alter role jarvis_worker_login set role = 'jarvis_worker';
alter role jarvis_painel_login set role = 'jarvis_painel';
alter role supabase_auth_admin set search_path = 'auth';
create schema if not exists auth authorization supabase_auth_admin;
create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;
create extension if not exists "uuid-ossp" with schema extensions;
create extension if not exists vector with schema public;
revoke all on database jarvis from public;
grant connect on database jarvis to jarvis_worker_login, jarvis_painel_login, supabase_auth_admin;
grant create on database jarvis to supabase_auth_admin;
revoke create on schema public from public;
