-- Course: CSC414 Database Administration
-- Unit 5: Data Encryption Techniques
-- Transparent Data Encryption (keystore, master key, encrypted tablespace and
-- encrypted column), application-level encryption with DBMS_CRYPTO, password
-- hashing, data redaction, and encrypting network traffic (sqlnet.ora).
-- Dialect: Oracle Database 19c (TDE needs Advanced Security; run as SYSDBA / SYSKM)
-- Run: sqlplus / as sysdba @dba_encryption_tde.sql   (keystore path is an example)
-- Checked on: not checked (no Oracle server available here); reviewed by hand

-- ===== 1. Keystore (wallet) and master encryption key (in CDB root) =====
-- ALTER SYSTEM SET wallet_root = '/u01/app/oracle/admin/ORCL/wallet' SCOPE = SPFILE;
-- (restart)  ALTER SYSTEM SET tde_configuration = 'KEYSTORE_CONFIGURATION=FILE';
ADMINISTER KEY MANAGEMENT CREATE KEYSTORE IDENTIFIED BY "Wallet#Pass2024";
ADMINISTER KEY MANAGEMENT SET KEYSTORE OPEN IDENTIFIED BY "Wallet#Pass2024" CONTAINER = ALL;
ADMINISTER KEY MANAGEMENT SET KEY IDENTIFIED BY "Wallet#Pass2024" WITH BACKUP CONTAINER = ALL;
-- Auto-login keystore opens itself at startup:
-- ADMINISTER KEY MANAGEMENT CREATE AUTO_LOGIN KEYSTORE FROM KEYSTORE IDENTIFIED BY "Wallet#Pass2024";
SELECT wrl_type, wrl_parameter, status, wallet_type, con_id FROM v$encryption_wallet;

-- ===== 2. Encrypted tablespace: everything stored in it is encrypted on disk =====
ALTER SESSION SET CONTAINER = orclpdb1;
CREATE TABLESPACE secure_data
    DATAFILE '/u01/oradata/ORCL/orclpdb1/secure01.dbf' SIZE 50M
    ENCRYPTION USING 'AES256' ENCRYPT;
SELECT tablespace_name, encrypted FROM dba_tablespaces WHERE tablespace_name = 'SECURE_DATA';
-- Existing tablespaces can be encrypted online (12.2+):
-- ALTER TABLESPACE users ENCRYPTION ONLINE USING 'AES256' ENCRYPT;

-- ===== 3. Column-level TDE =====
CREATE TABLE system.customer_card (
    cust_id   NUMBER PRIMARY KEY,
    name      VARCHAR2(30),
    card_no   VARCHAR2(19) ENCRYPT USING 'AES192' NO SALT,   -- NO SALT allows an index
    cvv       VARCHAR2(4)  ENCRYPT
) TABLESPACE secure_data;
INSERT INTO system.customer_card VALUES (1, 'Asha', '4111-1111-1111-1111', '123');
COMMIT;
SELECT * FROM system.customer_card;          -- decrypted transparently for authorised users
SELECT owner, table_name, column_name, encryption_alg, salt FROM dba_encrypted_columns;

-- ===== 4. Application-level encryption with DBMS_CRYPTO =====
--    (needs: GRANT EXECUTE ON DBMS_CRYPTO TO <user>)
SET SERVEROUTPUT ON
DECLARE
    v_key       RAW(32) := DBMS_CRYPTO.RANDOMBYTES(32);       -- keep keys out of the database!
    v_plain     RAW(200) := UTL_I18N.STRING_TO_RAW('Secret salary: 95000', 'AL32UTF8');
    v_cipher    RAW(2000);
    v_decrypted RAW(2000);
    c_type      PLS_INTEGER := DBMS_CRYPTO.ENCRYPT_AES256 + DBMS_CRYPTO.CHAIN_CBC
                               + DBMS_CRYPTO.PAD_PKCS5;
BEGIN
    v_cipher := DBMS_CRYPTO.ENCRYPT(src => v_plain, typ => c_type, key => v_key);
    DBMS_OUTPUT.PUT_LINE('Cipher text: ' || RAWTOHEX(v_cipher));
    v_decrypted := DBMS_CRYPTO.DECRYPT(src => v_cipher, typ => c_type, key => v_key);
    DBMS_OUTPUT.PUT_LINE('Decrypted  : ' || UTL_I18N.RAW_TO_CHAR(v_decrypted, 'AL32UTF8'));
    -- One-way hash (store hashes, not passwords)
    DBMS_OUTPUT.PUT_LINE('SHA-256    : ' ||
        RAWTOHEX(DBMS_CRYPTO.HASH(UTL_I18N.STRING_TO_RAW('pa55word', 'AL32UTF8'),
                                  DBMS_CRYPTO.HASH_SH256)));
END;
/

-- ===== 5. Data Redaction: mask data on the way out (no change on disk) =====
BEGIN
    DBMS_REDACT.ADD_POLICY(
        object_schema       => 'SYSTEM',
        object_name         => 'CUSTOMER_CARD',
        policy_name         => 'REDACT_CARD',
        column_name         => 'CARD_NO',
        function_type       => DBMS_REDACT.PARTIAL,
        function_parameters => 'VVVVFVVVVFVVVVFVVVV,VVVV-VVVV-VVVV-VVVV,*,1,12',
        expression          => 'SYS_CONTEXT(''USERENV'',''SESSION_USER'') <> ''SYSTEM''');
END;
/
-- Other users now see ****-****-****-1111

-- ===== 6. Network encryption (sqlnet.ora on the server) =====
--   SQLNET.ENCRYPTION_SERVER = REQUIRED
--   SQLNET.ENCRYPTION_TYPES_SERVER = (AES256)
--   SQLNET.CRYPTO_CHECKSUM_SERVER = REQUIRED
SELECT network_service_banner FROM v$session_connect_info WHERE sid = SYS_CONTEXT('USERENV', 'SID');

-- Clean up
EXEC DBMS_REDACT.DROP_POLICY('SYSTEM', 'CUSTOMER_CARD', 'REDACT_CARD');
DROP TABLE system.customer_card PURGE;
DROP TABLESPACE secure_data INCLUDING CONTENTS AND DATAFILES;
