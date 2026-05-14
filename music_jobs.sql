--step 1:
-- CREATE TABLE IF NOT EXISTS music_jobs(
--     id  UUID  PRIMARY KEY DEFAULT uuidv7(),
--     payload JSONB NOT NULL,
--     created_at  TIMESTAMPTZ NOT NULL DEFAULT now()

-- );

--Questions:
-- 1. Why UUID over SERIAL for the primary key?
-- We use UUID over serial because it is more modern and secure. When we use serial it makes it
-- easier for malicious users to identify how many records are within our database. Additionally, 
-- serial id's allows for easier client data leakage. Moreover, not only do UUID's provide
-- uniqueness to each id it also makes them very merge friendly. Ensuring that if a merger ever
-- needs to occur between multiple databases it prevents and primary key conflicts.

-- -- 2. Why uuidv7() specifically over uuidv4()?
-- uuidv7 is used for the internal id because it contains important metadata such as an
-- embedded timestamp which gives a record time-sorted capabilities. This function allows for
-- records to be inserted sequentially and found quickly in Btree searches.
-- uuidv4 is more for external use due to the randomness on which ids are generated. 
-- These Id's provide no metadata of the system that can be exploited by a malicious third-party.

-- 3. Why JSONB over JSON?
-- JSON is an exact copy of the data that is created. JSONB is that particular data parsed into 
-- a binary format. Additionally, JSONB allows the addition of indexes to pieces of data which 
-- allows for faster querying along with removing instances of duplicate keys present 
-- within the data stored.

-- 4. Why TIMESTAMPTZ over TIMESTAMP?
-- TIMESTAMP is an ambiguous point in time and TIMESTAMPTZ is an unambiguous, precise point in time.
-- TIMESTAMPTZ standardizes and stores all time inputs in UTC, where it is then translated to 
-- the local timezone of whichever client is querying the record, providing accurate timekeeping
-- regardless of where the record is accessed from.
-- TIMESTAMP completely ignores all time systems and just blindly stores the time value inserted,
-- Which causes inaccuracies to appear when users access a record from different 
-- parts of the world. 

-- --Sample data:
-- INSERT INTO music_jobs(payload) Values
-- (
--     '{
--         "track_name": "kriole kulcha",
--         "stored_path": "uploads/kriolekulcha.mp3",
--         "artist":       "Leela Vernon",
--         "file_type":         "MP3",
--         "duration":         "03:53",
--         "file_size":         5242880,
--         "YouTube_link": "https://youtu.be/MfxXVYS_F30?si=pwYt1c0BVXmtxVx3"
--     }'::jsonb
--     ),
--     (
--     '{
--         "track_name": "Maria",
--         "stored_path": "uploads/Maria.wav",
--         "artist":       "Supa G",
--         "file_type":         "WAV",
--         "duration":         "03:37",
--         "file_size":         31708938
--     }'::jsonb
--     ),
--     (
-- '{
--         "track_name": "Ex-boyfriend",
--         "stored_path": "uploads/ex-boyfriend.mp3",
--         "artist":       "Tanya Carter",
--         "file_type":         "MP3",
--         "duration":         "03:16",
--         "file_size":         4529848 
--     }'::jsonb
--     );
-- Verification Queries:
--1. SELECT id, payload, created_at
-- FROM music_jobs
-- ORDER BY created_at DESC; 
-- results:                                                                                                               
--         id                            |                                 payload                                                |          created_at          
-- --------------------------------------+-------------------------------------------------------------------------------------------------------------------------
--  019e1af9-105e-7257-ac38-6b27787109a7 | {"artist": "Leela Vernon", "duration": "03:53", "file_size": 5242880,                  | 2026-05-12 00:56:30.76997-06
--                                         "file_type": "MP3", "track_name": "kriole kulcha", 
--                                         "stored_path": "uploads/kriolekulcha.mp3", 
--                                         "YouTube_link": "https://youtu.be/MfxXVYS_F30?si=pwYt1c0BVXmtxVx3"}                    | 2026-05-12 00:56:30.76997-06
--  019e1af9-1089-7014-b2bd-443b1b1d3a30 | {"artist": "Supa G", "duration": "03:37", "file_size": 31708938, 
--                                          "file_type": "WAV", "track_name": "Maria", "stored_path": "uploads/Maria.wav"}        | 2026-05-12 00:56:30.76997-06                                                                                 
--  019e1af9-108a-7ce3-95c6-80bad200b3c0 | {"artist": "Tanya Carter", "duration": "03:16", "file_size": 4529848, 
--                                         "file_type": "MP3", "track_name": "Ex-boyfriend", "stored_path": "uploads/ex-boyfriend.mp3"}   
-- 2.SELECT id, payload->>'track_name' AS Track, payload->>'file_type' AS Type
-- FROM music_jobs;
-- results:

--                   id                  |     track     | type 
-- --------------------------------------+---------------+------
--  019e1af9-105e-7257-ac38-6b27787109a7 | kriole kulcha | MP3
--  019e1af9-1089-7014-b2bd-443b1b1d3a30 | Maria         | WAV
--  019e1af9-108a-7ce3-95c6-80bad200b3c0 | Ex-boyfriend  | MP3

-- 3. SELECT id, payload->>'track_name' AS Track
-- FROM music_jobs
-- WHERE payload->>'file_type' = 'MP3';
-- results:
--                   id                  |   track    
-- --------------------------------------+---------------
--  019e1af9-105e-7257-ac38-6b27787109a7 | kriole kulcha
--  019e1af9-108a-7ce3-95c6-80bad200b3c0 | Ex-boyfriend

-- 4. SELECT id, payload->>'track_name' AS Track
-- FROM music_jobs
-- WHERE payload->>'YouTube_link' = 'https://youtu.be/MfxXVYS_F30?si=pwYt1c0BVXmtxVx3';
-- result:
--                  id                  |     track     
-- --------------------------------------+---------------
--  019e1af9-105e-7257-ac38-6b27787109a7 | kriole kulcha

--Step 2:
-- ALTER TABLE music_jobs
-- ADD COLUMN public_id UUID NOT NULL UNIQUE DEFAULT uuidv4();

--Questions:
-- •​ 1. Why does this column use uuidv4() and not uuidv7()?
-- This column uses uuidv4 instead of uuidv7 because the id's that are generated are completely 
-- random and does not contain any timestamp metadata like uuidv7 which can be utilized in 
-- malicious attacks. Its randomness provides a sense of security along with allowing
-- clients to query information from the system without divulging sensitive internal 
-- information.

-- 2. What does uuid_extract_timestamp() reveal about uuidv7?
-- It reveals the timestamp information embedded within the first 48 bits of the id. This timestamp can
-- identify when a record was created which can be extremely dangerous because any competent hacker or 
-- competitor can utilize this information to launch attacks against you system.

-- 3. Why does the UNIQUE constraint make CREATE INDEX unnecessary?
-- It makes create index unnecessary because the unique constraint automatically creates a unique index
-- to enforce uniqueness.

-- 4. What is the two-ID pattern and why does it matter?
-- The two-ID pattern is when a database utilizes both an internal and external key for a record.
-- The internal id will be used only within the database and the external id will be used/given to the clients
-- for their querrying purposes.
-- It matters as it is a way to not only keep your system secure but it allows clients to query information 
-- from the system without leaking information to malicious parties that are targetting the system.

-- Verification Queries
-- 1.  SELECT 
--     id  AS internal_id,
--     public_id  AS client_id,
--     created_at
--     FROM music_jobs;
-- results:
--              internal_id              |              client_id               |          created_at          
-- --------------------------------------+--------------------------------------+------------------------------
--  019e1af9-105e-7257-ac38-6b27787109a7 | 0716b608-0f0c-4518-ad68-8edec0c9a2b3 | 2026-05-12 00:56:30.76997-06
--  019e1af9-1089-7014-b2bd-443b1b1d3a30 | ccbec990-3e0f-4473-878f-a33f15ac2582 | 2026-05-12 00:56:30.76997-06
--  019e1af9-108a-7ce3-95c6-80bad200b3c0 | c9ef027e-e715-4a1c-a081-651a5016499e | 2026-05-12 00:56:30.76997-06
-- observation: the client_id is completely randomized while the first few digits of the internal_id
-- are consistent/the same because it contains the same timestamp. 

-- 2.SELECT uuid_extract_timestamp(id) from music_jobs;
-- results: 
--    uuid_extract_timestamp   
-- ----------------------------
--  2026-05-12 00:56:30.814-06
--  2026-05-12 00:56:30.857-06
--  2026-05-12 00:56:30.858-06

--  SELECT uuid_extract_timestamp(public_id) from music_jobs;
--  results:
--   uuid_extract_timestamp 
-- ------------------------
 
 
 
-- (3 rows)
-- observation: It proves that the client_id is a completely randomized id that does not provide any internal
-- metadata like the internal_id which contains an embedded timestamp on when the record was inserted. 

-- 3.
-- Client insertion: 
--  INSERT INTO music_jobs(payload) Values
-- (
--     '{
--         "track_name": "Watina",
--         "stored_path": "uploads/watina.mp3",
--         "artist":       "Andy Palacio",
--         "file_type":         "MP3",
--         "duration":         "04:03",
--         "file_size":         5242880
--     }'::jsonb
-- );
-- DB query:
-- SELECT public_id AS "tracking id" FROM music_jobs 
-- WHERE payload->>'track_name' = 'Watina'

-- returned to client:
--                tracking id               
-- --------------------------------------
--  0af5d022-f4fc-4401-ace7-ca7dc05f2259

-- 4.
-- What server would do when client polls:
-- SELECT status, progress
-- FROM music_jobs
-- WHERE public_id = '0af5d022-f4fc-4401-ace7-ca7dc05f2259';

-- Step 3:
-- ALTER TABLE music_jobs
--  ADD COLUMN status TEXT NOT NULL DEFAULT 'pending'
--  CHECK (status IN ('pending', 'processing', 'done', 'failed')),
--  ADD COLUMN progress INTEGER NOT NULL DEFAULT 0
--  CHECK (progress BETWEEN 0 AND 100);

-- Questions:
-- 1. Why are status and progress real columns, not inside payload JSONB?
-- They are not within the payload because every record has its own status and progress and them 
-- being real columns allows for faster retrieval of information but it alos ensure that incorrect values 
-- outside of the specified contraints are not inserted.

-- ​2. What happens if a buggy worker writes status = 'complet'?
-- The status will be rejected as our constraint only allows status to be one of the following options:
-- pending, processing, done, failed. Anything outside of these parameters will throw an error and be
-- rejected.

--​ 3. Why does the CHECK constraint matter more than application validation?
-- The Check constraint matters more because there are instances where faulty data will be able to pass various 
-- application validation. The CHECK constraint is essentially the final assessment that ensures no incorrect or
-- faulty data is stored within the database.

-- 4. Draw the state machine for a job lifecycle

-- the job lifecycle is as follows:
-- successful completion:
-- pending-> processing-> done

-- unsuccessful completion:
-- pending-> processing -> failed

--Sample data:

--claim oldest job:

--   UPDATE music_jobs
--   SET status = 'processing', progress = 0
--   WHERE  id = (
--     SELECT id FROM music_jobs
--     WHERE  status = 'pending'
--     ORDER  BY created_at
--     LIMIT  1
--   );
-- Results:
-- --                   id               |                     payload                       |          created_at          |              public_id               |   status   | progress 
-- --------------------------------------+--------------------------------------------------------------------------------------------------------------------------------

--  019e1af9-105e-7257-ac38-6b27787109a7 | {"artist": "Leela Vernon", "duration": "03:53",   | 2026-05-12 00:56:30.76997-06 | 0716b608-0f0c-4518-ad68-8edec0c9a2b3 | processing |     0
--                                          "file_size": 5242880, "file_type": "MP3", 
--                                          "track_name": "kriole kulcha", "stored_path": 
--                                          "uploads/kriolekulcha.mp3", "YouTube_link": 
--                                          "https://youtu.be/MfxXVYS_F30?si=pwYt1c0BVXmtxVx3"} 

-- (1 row)

-- UPDATE 25%:
--   UPDATE music_jobs
--   SET progress = 25
--   WHERE status = 'processing';

-- results:
-- UPDATE 1
--                   id               |                     payload                       |          created_at          |               public_id                 |   status   | progress 
-- --------------------------------------+--------------------------------------------------------------------------------------------------------------------------------

--  019e1af9-105e-7257-ac38-6b27787109a7 | {"artist": "Leela Vernon", "duration": "03:53",   | 2026-05-12 00:56:30.76997-06 | 0716b608-0f0c-4518-ad68-8edec0c9a2b3 | processing |    25
--                                          "file_size": 5242880, "file_type": "MP3", 
--                                          "track_name": "kriole kulcha", "stored_path": 
--                                          "uploads/kriolekulcha.mp3", "YouTube_link": 
--                                          "https://youtu.be/MfxXVYS_F30?si=pwYt1c0BVXmtxVx3"} 

-- (1 row)

-- UPDATE 50%:
--  UPDATE music_jobs
--   SET progress = 50
--   WHERE status = 'processing';

-- results:
-- UPDATE 1
--                   id               |                     payload                       |          created_at          |               public_id                 |   status   | progress 
-- --------------------------------------+--------------------------------------------------------------------------------------------------------------------------------

--  019e1af9-105e-7257-ac38-6b27787109a7 | {"artist": "Leela Vernon", "duration": "03:53",   | 2026-05-12 00:56:30.76997-06 | 0716b608-0f0c-4518-ad68-8edec0c9a2b3 | processing |    50
--                                          "file_size": 5242880, "file_type": "MP3", 
--                                          "track_name": "kriole kulcha", "stored_path": 
--                                          "uploads/kriolekulcha.mp3", "YouTube_link": 
--                                          "https://youtu.be/MfxXVYS_F30?si=pwYt1c0BVXmtxVx3"} 

-- (1 row)

-- complete the job:
--  UPDATE music_jobs
--   SET progress = 100, status = 'done'
--   WHERE status = 'processing';

--results:
-- UPDATE 1
--                   id               |                     payload                       |          created_at          |               public_id                 |   status   | progress 
-- --------------------------------------+--------------------------------------------------------------------------------------------------------------------------------

--  019e1af9-105e-7257-ac38-6b27787109a7 | {"artist": "Leela Vernon", "duration": "03:53",   | 2026-05-12 00:56:30.76997-06 | 0716b608-0f0c-4518-ad68-8edec0c9a2b3 | done       |    100
--                                          "file_size": 5242880, "file_type": "MP3", 
--                                          "track_name": "kriole kulcha", "stored_path": 
--                                          "uploads/kriolekulcha.mp3", "YouTube_link": 
--                                          "https://youtu.be/MfxXVYS_F30?si=pwYt1c0BVXmtxVx3"} 

-- (1 row)

-- -- invalid status & progress:
--  UPDATE music_jobs
--   SET progress = 110
--   WHERE status = 'done';

-- results:
-- ERROR:  new row for relation "music_jobs" violates check constraint "music_jobs_progress_check"
-- DETAIL:  Failing row contains (019e1af9-105e-7257-ac38-6b27787109a7, {"artist": "Leela Vernon", 
-- "duration": "03:53", "file_size": 524..., 2026-05-12 00:56:30.76997-06,
--  0716b608-0f0c-4518-ad68-8edec0c9a2b3, done, 110).

--  UPDATE music_jobs
--   SET status = 'finished'
--   WHERE status = 'done';

-- results:
-- ERROR:  new row for relation "music_jobs" violates check constraint "music_jobs_status_check"
-- DETAIL:  Failing row contains (019e1af9-105e-7257-ac38-6b27787109a7, {"artist": "Leela Vernon", 
-- "duration": "03:53", "file_size": 524..., 2026-05-12 00:56:30.76997-06, 
-- 0716b608-0f0c-4518-ad68-8edec0c9a2b3, finished, 100).

--Verification Queries:

-- 1. Query Ran: 
-- SELECT public_id As "Tracking ID", payload->>'track_name' AS Track , 
-- progress, status FROM music_jobs WHERE public_id = 'ccbec990-3e0f-4473-878f-a33f15ac2582'; 

-- What client sees when polling:
--              tracking id              | track | progress |   status   
-- --------------------------------------+-------+----------+------------
--  ccbec990-3e0f-4473-878f-a33f15ac2582 | Maria |        0 | processing

-- 2. Query worker runs to claim their next job:

--  SELECT id, payload
--   FROM   music_jobs
--   WHERE  status = 'pending'
--   ORDER  BY created_at
--   LIMIT  1;

-- 3. All Jobs and their current state:
-- query ran:
-- SELECT public_id, payload->>'track_name' AS Track, payload->>'file_type' AS Type, 
-- progress, status 
-- FROM music_jobs
-- ORDER BY created_at; 

--               public_id               |     track     | type | progress |   status   
-- --------------------------------------+---------------+------+----------+------------
--  c9ef027e-e715-4a1c-a081-651a5016499e | Ex-boyfriend  | MP3  |        0 | pending
--  0716b608-0f0c-4518-ad68-8edec0c9a2b3 | kriole kulcha | MP3  |      100 | done
--  ccbec990-3e0f-4473-878f-a33f15ac2582 | Maria         | WAV  |        0 | processing
--  0af5d022-f4fc-4401-ace7-ca7dc05f2259 | Watina        | MP3  |        0 | pending
-- (4 rows)

-- Step 4:
--  ALTER TABLE music_jobs
--   ADD COLUMN result JSONB NOT NULL DEFAULT '{}',
--   ADD COLUMN error_msg TEXT;

-- Questions
-- 1. Why does the result default to '{}' and not NULL?
-- It defaults to {} instead of NULL to make it possible to be able to safely append new entries of data
-- into the empty object every time a processing stage is completed. If NULL were to be used it runs the risk of 
-- causing various errors such as null pointer errors to occur.

-- 2. Why is error_msg TEXT and not inside the result JSONB?
-- error_msg is text to be able to provide a quick and easy response to the client to be able to notify them
-- when an error occurs. It also provides easier indexing in the database by using IS NOT NULL checks.
-- The intent of result JSONB is to keep track of the successful completion of a 
-- processing stage allowing errors to be stored within can allow the column to become complicated and cluttered.

-- •​ 3. What does the || operator do to a JSONB object?
-- The || is a concatenation operator it appends/joins new entries of data to a JSONB object. If a key already
-- exists the value on the right will overwrite the value on the left (old value).

-- •​ 4. Why does each stage read from the original file, not the previous stage's output?
-- Each stage reads from the original file instead of the previous stage's output to ensure source of truth 
-- isolation.It matters because it prevents errors or corruption in one stage from ruining later stages.
-- It also makes it easier to retry a failed stage.

-- Sample data:

--Normalize:
-- UPDATE music_jobs
-- SET
--     progress = 25,
--     result   = result || '{"normalized_path": "Normalize Complete"}'::jsonb
-- WHERE status = 'processing';

-- results:
--    status   | progress |                  result                   
-- ------------+----------+-------------------------------------------
--  processing |       25 | {"normalized_path": "Normalize Complete"}

--Trim Silence:
-- UPDATE music_jobs
-- SET
--     progress = 50,
--     result   = result || '{"trimmed_path": "Trim Silence Complete"}'::jsonb
-- WHERE status = 'processing';

-- results:
--    status   | progress |                                       result                                       
-- ------------+----------+------------------------------------------------------------------------------------
--  processing |       50 | {"trimmed_path": "Trim Silence Complete", "normalized_path": "Normalize Complete"}

-- Convert:
-- UPDATE music_jobs
-- SET
--     progress = 75,
--     result   = result || '{"converted_path": "Convert Complete"}'::jsonb
-- WHERE status = 'processing';

-- results:
--    status   | progress |         result                                                
          
-- ------------+----------+--------------------------------------------------------------
--  processing |       75 | {"trimmed_path": "Trim Silence Complete", 
--                          "converted_path": "Convert Complete", 
--                          "normalized_path": "Normalize Complete"}
-- (1 row)

--Waveform:
-- UPDATE music_jobs
-- SET
--     progress = 100,
--     status   = 'done',
--     result   = result || '{"waveform_path": "waveform Complete, job done"}'::jsonb
-- WHERE status = 'processing';

-- results:
--    status   | progress |              result                        
                                                          
-- ------------+----------+----------------------------------------------------

--  done       |      100 | {"trimmed_path": "Trim Silence Complete", 
--                          "waveform_path": "waveform Complete, job done",
--                          "converted_path": "Convert Complete", 
--                          "normalized_path": "Normalize Complete"}

-- Failure:
-- Simulate a failure

-- UPDATE music_jobs
-- SET
--     status    = 'failed',
--     error_msg = 'TrimmingError: unable to strip leading/trailing silence for Watina.mp3'
-- WHERE payload->>'track_name' = 'Watina';

-- results:
--  status | progress |                               error_msg                                |  song  
-- --------+----------+------------------------------------------------------------------------+--------
--  failed |        0 | TrimmingError: unable to strip leading/trailing silence for Watina.mp3 | Watina
-- (1 row)

-- Verification Queries:

-- 1. Query what client sees when polling a completed job:
-- SELECT 
--     status, progress, result,
--     error_msg, payload->>'track_name' AS song
-- FROM music_jobs
-- WHERE public_id = 'ccbec990-3e0f-4473-878f-a33f15ac2582';

-- results:
-- status | progress |                 result                    | error_msg | song  
-- --------+----------+--------------------------------------------------------------------------------------------------------------------

--  done  |      100 | {"trimmed_path": "Trim Silence Complete", |           | Maria
--                      "waveform_path": "waveform Complete, 
--                       job done", "converted_path": "Convert
--                       Complete", "normalized_path": "Normalize 
--                       Complete"} 
-- (1 row)


-- 2. Query:
-- SELECT                                   
--     status,
--     progress,      
--     result                                                                        
-- FROM music_jobs
-- WHERE public_id = 'ccbec990-3e0f-4473-878f-a33f15ac2582';

-- results:
--    status   | progress |         result                                                
          
-- ------------+----------+--------------------------------------------------------------
--  processing |       75 | {"trimmed_path": "Trim Silence Complete", 
--                          "converted_path": "Convert Complete", 
--                          "normalized_path": "Normalize Complete"}
-- (1 row)

-- 3.
-- Query to find all failed Jobs:
-- SELECT                                              
--     status,
--     progress,
--     error_msg, payload->>'track_name' AS song
-- FROM music_jobs
-- WHERE status IN ('failed');

-- results:
--  status | progress |                               error_msg                                |  song  
-- --------+----------+------------------------------------------------------------------------+--------
--  failed |        0 | TrimmingError: unable to strip leading/trailing silence for Watina.mp3 | Watina

-- 4.
-- Query to see full resul object of completed job:
-- SELECT result FROM music_jobs WHERE status = 'done';
-- results:
--                     result                                                
                                  
-- --------------------------------------------------
--  {"trimmed_path": "Trim Silence Complete", 
--  "waveform_path": "waveform Complete, job done",
--  "converted_path": "Convert Complete", s
--  "normalized_path": "Normalize Complete"}

-- Step 5:
--    ALTER TABLE music_jobs
--    ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT now();

--    UPDATE music_jobs SET updated_at = created_at;

-- Questions
-- 1. Why is created_at not enough?
-- created_at is not enough because it only provides insight on when a record is created. It does not provide
-- insight on how long it takes a job to complete a process or at what time a process failed/became stuck.

-- 2. What goes wrong if application code maintains updated_at?
-- The handlers of the application may miss many of the changes made within the system and will not be able to
-- provide accurate information on when a process has been updated. This responsibility should fall on the 
-- database as it will be able to constantly and accurately update the column when any changes are made.

-- •​ 3. Write a query that would power an SSE health check endpoint
-- SELECT 1;
-- it is a simple and lightweight query that can confirm connectivity between the application and database.

-- Sample data:
-- 1. Stale updated_at:

-- Query:
--  UPDATE music_jobs
-- SET
--     progress = 25,
--     status = 'processing',
--     result   = result || '{"normalized_path": "Normalize Complete"}'::jsonb
-- WHERE payload->>'track_name' = 'Ex-boyfriend';

-- results:
--   status   | progress |                  result                   |     song     |          created_at          |          updated_at  
        
-- ------------+----------+-------------------------------------------+--------------+------------------------------+----------------------

--  processing |       25 | {"normalized_path": "Normalize Complete"} | Ex-boyfriend | 2026-05-12 00:56:30.76997-06 | 2026-05-12 00:56:30.76997-06

-- 2. updated_at has been manually updated:
-- UPDATE music_jobs
-- SET
--     progress = 50,
--     updated_at= now(),
--     result   = result || '{"trimmed_path": "Trim Silence Complete"}'::jsonb
-- WHERE status = 'processing';

-- results:
--  status   | progress |                 result                      |     song     |          created_at          |          updated_at           
-- ------------+----------+------------------------------------------------------------------------------------+--------------+------------

--  processing |       50 | {"trimmed_path": "Trim Silence Complete", | Ex-boyfriend | 2026-05-12 00:56:30.76997-06 | 2026-05-12 20:29:50.453637-06
--                         "normalized_path": "Normalize Complete"} 

-- (1 row)

-- 3. Explain in a comment why this is fragile
-- manually updating the updated_at column is fragile because there are instances where the column can be 
-- forgotten/overlooked when updating a record causing time inconsistencies to appear within the system. An  
-- example of this would be a record that seems to be taking 20 minutes to update when in reality it has
-- been updated every five minutes which can give the impression that the process is stuck or has crashed.

-- Verification Queries
-- 1. Query: Find job updated in last 60 seconds
-- SELECT
--     public_id,
--     status,
--     progress,
--     updated_at
-- FROM music_jobs
-- WHERE updated_at > now() - INTERVAL '60 seconds'
-- ORDER BY updated_at DESC;

-- results:
--               public_id               |   status   | progress |          updated_at           
-- --------------------------------------+------------+----------+-------------------------------
--  c9ef027e-e715-4a1c-a081-651a5016499e | processing |       75 | 2026-05-12 20:44:08.109194-06

-- 2. Query: Find all stuck Jobs
-- SELECT
--     public_id,
--     status,
--     progress,
--     created_at,
--     updated_at
-- FROM music_jobs
-- WHERE status = 'processing'
-- AND updated_at < now() - INTERVAL '5 minutes';

-- results:
--               public_id               |   status   | progress |          created_at          |          updated_at           
-- --------------------------------------+------------+----------+------------------------------+-------------------------------
--  c9ef027e-e715-4a1c-a081-651a5016499e | processing |       75 | 2026-05-12 00:56:30.76997-06 | 2026-05-12 20:44:08.109194-06
-- (1 row)

-- 3. Query: How long did a job take to complete
-- SELECT
--     public_id,
--     status,
--     created_at,
--     updated_at,
--     updated_at - created_at AS time
-- FROM music_jobs
-- WHERE status IN ('done');

-- N.B. these were completed before updated_at was implemented to I changed there updated_at time to now()
--so that i got a result other than 00:00:00

-- results:
--               public_id               | status |          created_at          |          updated_at          |      time      
-- --------------------------------------+--------+------------------------------+------------------------------+----------------
--  0716b608-0f0c-4518-ad68-8edec0c9a2b3 | done   | 2026-05-12 00:56:30.76997-06 | 2026-05-12 20:54:05.99731-06 | 19:57:35.22734
--  ccbec990-3e0f-4473-878f-a33f15ac2582 | done   | 2026-05-12 00:56:30.76997-06 | 2026-05-12 20:54:05.99731-06 | 19:57:35.22734
-- (2 rows)

-- Step 6:
-- CREATE OR REPLACE FUNCTION set_updated_at()
-- RETURNS TRIGGER AS $$
-- BEGIN
--     NEW.updated_at = now();
--     RETURN NEW;
-- END;
-- $$ LANGUAGE plpgsql;

-- CREATE TRIGGER music_jobs_updated_at
-- BEFORE UPDATE ON music_jobs
-- FOR EACH ROW EXECUTE FUNCTION set_updated_at();
-- results: 
-- CREATE FUNCTION
-- CREATE TRIGGER

-- Questions:
-- 1. Why BEFORE UPDATE and not AFTER UPDATE?
-- We use before update because it allows you to modify a record before it is written and saved to the
-- disc. If we wait and use after update to update that same row it will restart the trigger which will
-- break our system by entering into an infinite loop.

-- •​ 2. What is NEW and what is OLD in a trigger function?
-- In a trigger function NEW is the object that holds the updated information/data for the row that is being 
-- updated. OLD holds the information/data that was previously stored within the system.

-- •​ 3. Why does returning NEW matter?
-- Returning NEW matters because New contains the latest update to the system that is to be stored to the disc.

-- •​ 4. Why is the function reusable across tables?
-- A function is reusable across tables because it is a generic function that does not contain hardcoded data.
-- Through the use of NEW it is adaptable to any table though all the tables must target the same common column
-- for it to work properly.

--Sample Data:
-- 1. Query: update a record but do not update the updated_at column
-- before update run:
--              public_id               |     song     | progress |          updated_at           
-- --------------------------------------+--------------+----------+-------------------------------
--  c9ef027e-e715-4a1c-a081-651a5016499e | Ex-boyfriend |       75 | 2026-05-12 20:44:08.109194-06

-- UPDATE music_jobs
-- SET
--     progress = 100,
--     status   = 'done',
--     result   = result || '{"waveform_path": "waveform Complete, job done"}'::jsonb
-- WHERE status = 'processing';

-- SELECT
--     public_id,
--     payload->>'track_name' AS song,
--     progress,
--     updated_at
-- FROM music_jobs
-- WHERE payload->>'track_name' = 'Ex-boyfriend';

-- results after update:
--               public_id               |     song     | progress |          updated_at           
-- --------------------------------------+--------------+----------+-------------------------------
--  c9ef027e-e715-4a1c-a081-651a5016499e | Ex-boyfriend |      100 | 2026-05-12 21:49:05.403302-06

-- -- 2. Attempted Sabotage Query:
-- UPDATE music_jobs
-- SET
--     progress   = 80,
--     updated_at = '2000-01-01 00:00:00+00'
-- WHERE payload->>'track_name' = 'Ex-boyfriend';

-- results:
--               public_id               |     song     | progress |          updated_at           
-- --------------------------------------+--------------+----------+-------------------------------
--  c9ef027e-e715-4a1c-a081-651a5016499e | Ex-boyfriend |       80 | 2026-05-12 21:53:12.701767-06

-- 3. Query: Trigger Verification
-- SELECT
--     trigger_name,
--     event_manipulation,
--     action_timing,
--     action_statement
-- FROM information_schema.triggers
-- WHERE event_object_table = 'music_jobs';

-- results:
--      trigger_name      | event_manipulation | action_timing |         action_statement          
-- -----------------------+--------------------+---------------+-----------------------------------
--  music_jobs_updated_at | UPDATE             | BEFORE        | EXECUTE FUNCTION set_updated_at()
-- (1 row)

--Verification Queries
-- 1.Show trigger details from information_schema.triggers
-- SELECT
--     trigger_name,
--     event_manipulation,
--     action_timing,
--     action_statement
-- FROM information_schema.triggers
-- WHERE event_object_table = 'music_jobs';

-- results:
--      trigger_name      | event_manipulation | action_timing |         action_statement          
-- -----------------------+--------------------+---------------+-----------------------------------
--  music_jobs_updated_at | UPDATE             | BEFORE        | EXECUTE FUNCTION set_updated_at()
-- (1 row)

-- 2.Show function details from information_schema.routines
-- SELECT
--     routine_name,
--     routine_type,
--     data_type
-- FROM information_schema.routines
-- WHERE routine_name = 'set_updated_at';

-- results:
--   routine_name  | routine_type | data_type 
-- ----------------+--------------+-----------
--  set_updated_at | FUNCTION     | trigger

--Step 7:

-- Part A
-- INSERT INTO music_jobs (status, progress, payload, result, error_msg)
-- SELECT
--     status,
--     CASE status
--         WHEN 'pending'    THEN 0
--         WHEN 'processing' THEN (random() * 99)::INTEGER
--         WHEN 'done'       THEN 100
--         WHEN 'failed'     THEN (random() * 99)::INTEGER
--     END,
--     jsonb_build_object(
--         'track_name', 'file_' || i || '.mp3',
--         'artist', 'Jane Doe',
--         'duration', '04:15',
--         'stored_path',       'uploads/' || md5(i::text) || '.mp3',
--         'file_type',         CASE WHEN random() > 0.2
--                                   THEN 'MP3'
--                                   ELSE 'WAV'
--                              END,
--         'file_size', (random() * 10000000)::INTEGER
--     ),
--     CASE status
--         WHEN 'done' THEN jsonb_build_object(
--             'normalized_path',  'uploads/processed/normal_'   || md5(i::text) || '.mp3',
--             'trimmed_path',    'uploads/processed/trim_'   || md5(i::text) || '.mp3',
--             'converted_path',     'uploads/processed/conv_' || md5(i::text) || '.mp3',
--             'waveform_path',  'uploads/processed/wave_'  || md5(i::text) || '.mp3'
--         )
--         ELSE '{}'::jsonb
--     END,
--     CASE status
--         WHEN 'failed' THEN 'AudioProcessingError: stage ' || (random()*4)::INTEGER
--         ELSE NULL
--     END
-- FROM generate_series(1, 50000) AS i,
-- LATERAL (
--     SELECT (ARRAY['pending','processing','done','failed'])[
--         -- Force exactly 25% per status using modulo — no randomness
--         (((i - 1) % 4) + 1)
--     ] AS status
-- ) AS s;
-- results:
-- INSERT 0 50000

--Part B: Before indexes
--1st:

-- EXPLAIN ANALYZE
-- SELECT id, payload
-- FROM   music_jobs
-- WHERE  status = 'pending'
-- ORDER  BY created_at
-- LIMIT  1;

-- results:
--                                                           QUERY PLAN                                                            
-- ---------------------------------------------------------------------------------------------------------------------------------
--  Limit  (cost=3189.21..3189.21 rows=1 width=218) (actual time=19.204..19.206 rows=1.00 loops=1)
--    Buffers: shared hit=2501
--    ->  Sort  (cost=3189.21..3220.78 rows=12631 width=218) (actual time=19.202..19.204 rows=1.00 loops=1)
--          Sort Key: created_at
--          Sort Method: top-N heapsort  Memory: 25kB
--          Buffers: shared hit=2501
--          ->  Seq Scan on music_jobs  (cost=0.00..3126.05 rows=12631 width=218) (actual time=0.023..13.608 rows=12500.00 loops=1)
--                Filter: (status = 'pending'::text)
--                Rows Removed by Filter: 37504
--                Buffers: shared hit=2501
--  Planning Time: 2.496 ms
--  Execution Time: 21.066 ms
-- (12 rows)

--2nd:
-- EXPLAIN ANALYZE
-- SELECT public_id, status, progress, result, error_msg
-- FROM   music_jobs
-- WHERE  public_id = (SELECT public_id FROM jobs LIMIT 1);

-- results:
 
-- ----------------------------------------------------------------------------------------------------------------------------------------
-- --
--  Index Scan using music_jobs_public_id_key on music_jobs  (cost=0.36..8.38 rows=1 width=143) (actual time=0.607..0.607 rows=0.00 loops=1
-- )
--    Index Cond: (public_id = (InitPlan 1).col1)
--    Index Searches: 1
--    Buffers: shared hit=4
--    InitPlan 1
--      ->  Limit  (cost=0.00..0.07 rows=1 width=16) (actual time=0.055..0.056 rows=1.00 loops=1)
--            Buffers: shared hit=2
--            ->  Seq Scan on jobs  (cost=0.00..7390.16 rows=100016 width=16) (actual time=0.054..0.054 rows=1.00 loops=1)
--                  Buffers: shared hit=2
--  Planning Time: 2.382 ms
--  Execution Time: 0.871 ms
-- (11 rows)

--3rd:
-- EXPLAIN ANALYZE
-- SELECT id, payload->>'track_name' AS "song name"
-- FROM   music_jobs
-- WHERE  payload @> '{"file_type": "MP3"}'::jsonb;

-- results:
--                                                     QUERY PLAN                                                     
-- --------------------------------------------------------------------------------------------------------------------
--  Seq Scan on music_jobs  (cost=0.00..3240.96 rows=45963 width=48) (actual time=0.500..36.685 rows=40001.00 loops=1)
--    Filter: (payload @> '{"file_type": "MP3"}'::jsonb)
--    Rows Removed by Filter: 10003
--    Buffers: shared hit=2501
--  Planning Time: 0.161 ms
--  Execution Time: 40.588 ms
-- (6 rows)

--Part C: Add indexes

-- CREATE INDEX idx_music_jobs_status_created ON music_jobs (status, created_at);
-- result: CREATE INDEX

-- CREATE INDEX idx_music_jobs_payload ON music_jobs USING GIN (payload);
-- result: CREATE INDEX

-- CREATE INDEX idx_music_jobs_result ON music_jobs USING GIN (result);
-- result: CREATE INDEX

--Part D: 
--Rerun EXPLAIN ANALYZE on the same three queries AFTER indexes

--1st:

-- EXPLAIN ANALYZE
-- SELECT id, payload
-- FROM   music_jobs
-- WHERE  status = 'pending'
-- ORDER  BY created_at
-- LIMIT  1;

-- results:

--                                                       QUERY PLAN 
-- ----------------------------------------------------------------------------------------------------------------------------------------

--  Limit  (cost=0.29..1.08 rows=1 width=218) (actual time=2.975..2.976 rows=1.00 loops=1)
--    Buffers: shared hit=1 read=2
--    ->  Index Scan using idx_music_jobs_status_created on music_jobs  (cost=0.29..9923.10 rows=12631 width=218) (actual time=2.693..2.693
--  rows=1.00 loops=1)
--          Index Cond: (status = 'pending'::text)
--          Index Searches: 1
--          Buffers: shared hit=1 read=2
--  Planning:
--    Buffers: shared hit=40 read=1 dirtied=2
--  Planning Time: 20.799 ms
--  Execution Time: 4.290 ms
-- (10 rows)

--2nd:
-- EXPLAIN ANALYZE
-- SELECT public_id, status, progress, result, error_msg
-- FROM   music_jobs
-- WHERE  public_id = (SELECT public_id FROM jobs LIMIT 1);

-- -- results:
--                                                  QUERY PLAN                                                              
  
-- ----------------------------------------------------------------------------------------------------------------------------------------

--  Index Scan using music_jobs_public_id_key on music_jobs  (cost=0.36..8.38 rows=1 width=143) (actual time=0.050..0.050 rows=0.00 loops=1
-- )
--    Index Cond: (public_id = (InitPlan 1).col1)
--    Index Searches: 1
--    Buffers: shared hit=4
--    InitPlan 1
--      ->  Limit  (cost=0.00..0.07 rows=1 width=16) (actual time=0.026..0.026 rows=1.00 loops=1)
--            Buffers: shared hit=2
--            ->  Seq Scan on jobs  (cost=0.00..7390.16 rows=100016 width=16) (actual time=0.025..0.025 rows=1.00 loops=1)
--                  Buffers: shared hit=2
--  Planning Time: 0.197 ms
--  Execution Time: 0.074 ms
-- (11 rows)

-- 3rd:
-- EXPLAIN ANALYZE
-- SELECT id, payload->>'track_name' AS "song name"
-- FROM   music_jobs
-- WHERE  payload @> '{"file_type": "MP3"}'::jsonb;

-- -- results:
--                                                      QUERY PLAN                                                     
-- --------------------------------------------------------------------------------------------------------------------
--  Seq Scan on music_jobs  (cost=0.00..3240.96 rows=45963 width=48) (actual time=0.052..27.468 rows=40001.00 loops=1)
--    Filter: (payload @> '{"file_type": "MP3"}'::jsonb)
--    Rows Removed by Filter: 10003
--    Buffers: shared hit=2501
--  Planning:
--    Buffers: shared hit=7
--  Planning Time: 7.666 ms
--  Execution Time: 29.035 ms
-- (8 rows)

-- Part E: Explain the results in comments
-- Questions:
-- 1. What is a sequential scan and why is it slow at scale?
-- A sequential scan is when the system scans every single row of data in sequence from 
-- start to finish. Even if a match is encountered early, the system continues scanning until it 
-- hits the very last entry. This is slow at scale because it is very time consuming to search every record 
-- within the system, especially when there are thousands of records stored, since the scan cannot halt early

-- •​ 2. Why does the worker poll query need a COMPOSITE index and not just an index on status
-- alone?
-- It needs a composite index because it is performing two separate operations filtering and sorting.
-- If the index was placed on status alone the system would still be able to find the records but it would
-- require it to sort the results in memory. When both the status and created_at columns are used in tandem 
-- it allows the system to be able to narrow down its search in optimal time due to the created_at column
-- pre-sorting the records for the system.

-- •​ 3. Why GIN and not btree for JSONB columns?
-- We use GIN for JSONB columns because a btree is incapable to of looking inside JSONB objects to search nested
-- fields. btrees treat JSONB data as essentially a big chunk of data, while GIN is able to go in and break that 
-- chunk apart to be able to create indexes for each individual component within allowing for faster data
-- retrieval.

-- •​ 4. Which operators USE the GIN index? Which do NOT?
-- There are a couple operators that uses the GIN Index two of them are the @> which checks if the JSONB
-- object on the left contains the exact key-value pairs or array elements on the right.
-- The ? operators which checks to see if a specific top-level text key string exists within the JSONB object.
-- These two extraction operators: ->> and -> do not use GIN index they bypass it triggering a sequential 
-- scan instead.


-- •​ 5. What speedup did you measure? Show the before/after execution times.
-- Each query had a significant speed up in Execution time after indexes were implemented.

-- 1st Query:
-- Before:
-- Execution Time: 21.066 ms
-- after:
-- Execution Time: 4.290 ms

-- 2nd Query:
-- Before:
-- Execution Time: 0.871 ms
-- after:
-- Execution Time: 0.074 ms

-- 3rd Query:
-- Before: 
-- Execution Time: 40.588 ms
-- after:
-- Execution Time: 29.035 ms


-- Final Verification:

-- SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'music_jobs' ORDER BY
-- indexname;

-- results:
--           indexname           |                                             indexdef                                             
-- -------------------------------+--------------------------------------------------------------------------------------------------
--  idx_music_jobs_payload        | CREATE INDEX idx_music_jobs_payload ON public.music_jobs USING gin (payload)
--  idx_music_jobs_result         | CREATE INDEX idx_music_jobs_result ON public.music_jobs USING gin (result)
--  idx_music_jobs_status_created | CREATE INDEX idx_music_jobs_status_created ON public.music_jobs USING btree (status, created_at)
--  music_jobs_pkey               | CREATE UNIQUE INDEX music_jobs_pkey ON public.music_jobs USING btree (id)
--  music_jobs_public_id_key      | CREATE UNIQUE INDEX music_jobs_public_id_key ON public.music_jobs USING btree (public_id)
-- (5 rows)

-- \d music_jobs
-- results:

--                            Table "public.music_jobs"
--    Column   |           Type           | Collation | Nullable |     Default     
-- ------------+--------------------------+-----------+----------+-----------------
--  id         | uuid                     |           | not null | uuidv7()
--  payload    | jsonb                    |           | not null | 
--  created_at | timestamp with time zone |           | not null | now()
--  public_id  | uuid                     |           | not null | uuidv4()
--  status     | text                     |           | not null | 'pending'::text
--  progress   | integer                  |           | not null | 0
--  result     | jsonb                    |           | not null | '{}'::jsonb
--  error_msg  | text                     |           |          | 
--  updated_at | timestamp with time zone |           | not null | now()
-- Indexes:
--     "music_jobs_pkey" PRIMARY KEY, btree (id)
--     "idx_music_jobs_payload" gin (payload)
--     "idx_music_jobs_result" gin (result)
--     "idx_music_jobs_status_created" btree (status, created_at)
--     "music_jobs_public_id_key" UNIQUE CONSTRAINT, btree (public_id)
-- Check constraints:
--     "music_jobs_progress_check" CHECK (progress >= 0 AND progress <= 100)
--     "music_jobs_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'processing'::text, 'done'::text, 'failed'::text]))
-- Triggers:
--     music_jobs_updated_at BEFORE UPDATE ON music_jobs FOR EACH ROW EXECUTE FUNCTION set_updated_at()
