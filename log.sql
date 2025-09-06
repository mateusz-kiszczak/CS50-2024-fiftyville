-- Keep a log of any SQL queries you execute as you solve the mystery.

-- 1. Make a start point at "crime_scene_report", and query all data from that table.
SELECT * FROM crime_scene_reports;

-- 2. To many results. Can query from crimes that took place on 'Humphrey Street'.
SELECT *
FROM crime_scene_reports
WHERE street = 'Humphrey Street';

-- 3. Two Crimes were commited on Humphrey Street on July 28, 2023. They are most likely not related. Description mentioned the bakery.

-- Know so far:
-- time:    10:15
-- day:     July 28, 2023
-- address: Humphrey Street
-- place:   bakery

-- 3. Check the interview on July 28, 2023.
SELECT *
FROM interviews
WHERE day = 28
AND month = 7
AND year = 2023;

-- a. suspect might be GERMAN
-- b. suspect DROVE AWAY WITHIN 10 min from the time of crime
-- c. suspect USED ATM erlier that day on Leggett Street
-- d. suspect left the bakery calling someone for LESS THAN MINUTE
-- e. suspect plan to LEAVE IN THE MORNING NEXT DAY.
-- f. suspect's pertner bought tickets.

-- 4. Check the bakery security logs on specific time and day.
SELECT *
FROM bakery_security_logs
WHERE day = 28
AND month = 7
AND year = 2023
AND hour = 10
AND minute = 15;

-- 5. No results. Check all the activities in specific day, not including the time.
SELECT *
FROM bakery_security_logs
WHERE day = 28
AND month = 7
AND year = 2023;

-- 6. Get licence place of every one who exit the bakery betweet 10 and 11 AM
SELECT license_plate
FROM bakery_security_logs
WHERE day = 28
AND month = 7
AND year = 2023
AND hour = 10
AND activity = 'exit';

-- 7. Get a list of suspected people based on the license plate
SELECT *
FROM people
WHERE license_plate IN
(
    SELECT license_plate
    FROM bakery_security_logs
    WHERE day = 28
    AND month = 7
    AND year = 2023
    AND hour = 10
    AND activity = 'exit'
);

-- 8. Get list of bank accounts used on ATM before the robbery.
SELECT *
FROM atm_transactions
WHERE atm_location = 'Leggett Street'
AND year = 2023
AND month = 7
AND day = 28;


-- 9. Get list of people that used the atm
SELECT name
FROM people
JOIN bank_accounts
ON person_id = id
WHERE account_number IN (
    SELECT account_number
    FROM atm_transactions
    WHERE atm_location = 'Leggett Street'
    AND year = 2023
    AND month = 7
    AND day = 28
);

-- 10. Get list of people that use atm before robbery and left the bakery shortly after the robery

SELECT name
FROM people
JOIN bank_accounts
ON person_id = id
WHERE account_number IN (
    SELECT account_number
    FROM atm_transactions
    WHERE atm_location = 'Leggett Street'
    AND year = 2023
    AND month = 7
    AND day = 28
)
AND license_plate IN
(
    SELECT license_plate
    FROM bakery_security_logs
    WHERE day = 28
    AND month = 7
    AND year = 2023
    AND hour = 10
    AND activity = 'exit'
);

-- SUSPECTS:
-- Bruce
-- Diana
-- Iman
-- Luca
-- Taylor

-- ('Bruce', 'Diana', 'Iman', 'Luca', 'Taylor')

-- 12. check phone call around the robbory time for suspects.

SELECT caller, receiver, duration
FROM phone_calls
WHERE caller IN (
    SELECT phone_number FROM people WHERE name IN ('Bruce', 'Diana', 'Iman', 'Luca', 'Taylor')
)
AND year = 2023
AND month = 7
AND day = 28
AND duration < 60;

-- 13. Get suspected callers

SELECT name
FROM people
WHERE phone_number IN (
    SELECT caller
    FROM phone_calls
    WHERE caller IN (
        SELECT phone_number FROM people WHERE name IN ('Bruce', 'Diana', 'Iman', 'Luca', 'Taylor')
    )
    AND year = 2023
    AND month = 7
    AND day = 28
    AND duration < 60
);

-- ('Taylor', 'Diana', 'Bruce')

-- 14. Get suspected receivers
SELECT name
FROM people
WHERE phone_number IN (
    SELECT receiver
    FROM phone_calls
    WHERE caller IN (
        SELECT phone_number FROM people WHERE name IN ('Bruce', 'Diana', 'Iman', 'Luca', 'Taylor')
    )
    AND year = 2023
    AND month = 7
    AND day = 28
    AND duration < 60
);

-- ('James', 'Philip', 'Robin')

-- 16. get suspects passport numbers
SELECT passport_number
FROM people
WHERE name IN ('Taylor', 'Diana', 'Bruce');

-- 17. Get flights with the passport numbers of suspects and helpers

SELECT *
FROM flights
JOIN passengers
ON flight_id = id
WHERE passport_number
IN
(
    SELECT passport_number
    FROM people
    WHERE name IN ('Taylor', 'Diana', 'Bruce', 'James', 'Philip', 'Robin')
)
AND hour < 12;

18. Two couples left the town in the morning the next day.
19. check the flight origins and destinations

SELECT *
FROM airports
WHERE id = 8
OR id = 4;

-- 20. our suspects left the Fiftyville airport on 29th of July, 2023, at 8:20 AM using flight id 36, seats 4A and 6D.
-- 21. get them passport numbers

SELECT passport_number
FROM flights
JOIN passengers
ON flight_id = id
WHERE passport_number
IN
(
    SELECT passport_number
    FROM people
    WHERE name IN ('Taylor', 'Diana', 'Bruce', 'James', 'Philip', 'Robin')
)
AND hour < 12
AND origin_airport_id = 8
AND destination_airport_id = 4;


-- ##
-- ##
-- ##
-- ##  SUSPECTS WERE HEADING TO NEW YORK CITY !!!
-- ##
-- ##
-- ##


-- 22. get suspects names

SELECT name
FROM people
WHERE passport_number
IN
(
    SELECT passport_number
FROM flights
JOIN passengers
ON flight_id = id
WHERE passport_number
IN
(
        SELECT passport_number
        FROM people
        WHERE name IN ('Taylor', 'Diana', 'Bruce', 'James', 'Philip', 'Robin')
    )
    AND hour < 12
    AND origin_airport_id = 8
    AND destination_airport_id = 4
);

-- ##
-- ##
-- ##
-- ##  THE THIEF IS BRUCE !!!
-- ##
-- ##
-- ##

-- 23. Taylor flough together with Bruce on the same flight. Taylor does not fit as a helper. Taylor was making a phone call in similar time than Bruce.
--     We have three suspects 'James', 'Philip', 'Robin'

24. Get back to the phone call after the robbery and check who is the call receiver

-- ##
-- ##
-- ##
-- ##  ROBIN IS THE ACCOMPLACE !!!
-- ##
-- ##
-- ##
