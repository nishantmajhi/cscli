-- Course: CSC414 Database Administration
-- Unit 5: Database Authentication Methods; Managing Users and Security - Profiles, Managing Users
-- Creating users with password / external authentication, tablespace quotas,
-- locking and expiring accounts, profiles for password policy and resource
-- limits, a password verify function, and the dictionary views.
-- Dialect: Oracle Database 19c (run as SYSTEM in a PDB)
-- Run: sqlplus system/password@orclpdb1 @dba_users_profiles.sql
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- 1. Profiles: password rules and resource limits shared by many users
CREATE PROFILE clerk_profile LIMIT
    FAILED_LOGIN_ATTEMPTS 3          -- lock after 3 wrong passwords
    PASSWORD_LOCK_TIME    1/24       -- ... for one hour
    PASSWORD_LIFE_TIME    90         -- must change every 90 days
    PASSWORD_GRACE_TIME   7
    PASSWORD_REUSE_TIME   365
    PASSWORD_REUSE_MAX    5
    PASSWORD_VERIFY_FUNCTION ora12c_verify_function   -- complexity rules (utlpwdmg.sql)
    SESSIONS_PER_USER     2
    IDLE_TIME             30         -- minutes
    CONNECT_TIME          480
    CPU_PER_CALL          6000;      -- hundredths of a second
-- Resource limits are enforced only when RESOURCE_LIMIT = TRUE (default TRUE since 12c)
SHOW PARAMETER resource_limit

-- 2. Users authenticated by password
CREATE USER clerk1 IDENTIFIED BY "Clerk#2024pwd"
    DEFAULT TABLESPACE users
    TEMPORARY TABLESPACE temp
    QUOTA 50M ON users
    PROFILE clerk_profile
    PASSWORD EXPIRE;                 -- must choose a new password at first login
GRANT CREATE SESSION TO clerk1;

CREATE USER report_user IDENTIFIED BY "Report#2024pwd"
    DEFAULT TABLESPACE users QUOTA 0 ON users;   -- may not create objects that use space
GRANT CREATE SESSION TO report_user;

-- 3. Users authenticated externally by the operating system (OPS$ prefix)
--    or by a directory / Kerberos (globally)
-- CREATE USER ops$ramesh IDENTIFIED EXTERNALLY;
-- CREATE USER ldap_user IDENTIFIED GLOBALLY AS 'CN=ldap_user,OU=staff,DC=example,DC=com';
-- Administrative users with SYSDBA/SYSOPER are checked against the password
-- file (orapwd) or OS group dba.

-- 4. Changing users
ALTER USER clerk1 IDENTIFIED BY "NewClerk#2024";
ALTER USER clerk1 QUOTA UNLIMITED ON users;
ALTER USER clerk1 ACCOUNT LOCK;
ALTER USER clerk1 ACCOUNT UNLOCK;
ALTER USER report_user PROFILE clerk_profile;
ALTER PROFILE clerk_profile LIMIT FAILED_LOGIN_ATTEMPTS 5;

-- 5. Proxy authentication: an application server connects on behalf of a user
-- ALTER USER clerk1 GRANT CONNECT THROUGH app_server;

-- 6. Dictionary views
SELECT username, account_status, lock_date, expiry_date, default_tablespace, profile,
       authentication_type
FROM dba_users WHERE username IN ('CLERK1', 'REPORT_USER');
SELECT resource_name, resource_type, limit FROM dba_profiles
WHERE profile = 'CLERK_PROFILE' ORDER BY resource_type, resource_name;
SELECT username, tablespace_name, bytes, max_bytes FROM dba_ts_quotas
WHERE username IN ('CLERK1', 'REPORT_USER');
SELECT username, sid, serial#, status, machine, logon_time FROM v$session
WHERE username IS NOT NULL;
-- Accounts that are locked or expired
SELECT username, account_status FROM dba_users WHERE account_status <> 'OPEN' ORDER BY 1;

-- 7. Killing a session and dropping users
-- ALTER SYSTEM KILL SESSION '123,4567' IMMEDIATE;
DROP USER report_user;
DROP USER clerk1 CASCADE;           -- CASCADE also drops the user's objects
DROP PROFILE clerk_profile CASCADE; -- users of the profile fall back to DEFAULT
