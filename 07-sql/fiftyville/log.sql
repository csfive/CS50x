-- Keep a log of any SQL queries you execute as you solve the mystery.

-- 1. Check crime scene report on July 28, 2025 on Humphrey Street
SELECT description
FROM crime_scene_reports
WHERE year = 2025
    AND month = 7
    AND day = 28
    AND street = 'Humphrey Street';

-- 2. Read interview transcripts from July 28, 2025 mentioning the bakery
SELECT name, transcript
FROM interviews
WHERE year = 2025
    AND month = 7
    AND day = 28
    AND transcript LIKE '%bakery%';

-- 3. Clue 1 (Ruth): Cars that exited the bakery parking lot between 10:15 and 10:25
SELECT people.name, bakery_security_logs.hour, bakery_security_logs.minute,
       bakery_security_logs.license_plate
FROM bakery_security_logs
JOIN people ON bakery_security_logs.license_plate = people.license_plate
WHERE bakery_security_logs.year = 2025
    AND bakery_security_logs.month = 7
    AND bakery_security_logs.day = 28
    AND bakery_security_logs.hour = 10
    AND bakery_security_logs.minute BETWEEN 15 AND 25
    AND bakery_security_logs.activity = 'exit';

-- 4. Clue 2 (Eugene): People who withdrew money at the Leggett Street ATM that morning
SELECT people.name, atm_transactions.account_number, atm_transactions.amount
FROM atm_transactions
JOIN bank_accounts ON atm_transactions.account_number = bank_accounts.account_number
JOIN people ON bank_accounts.person_id = people.id
WHERE atm_transactions.year = 2025
    AND atm_transactions.month = 7
    AND atm_transactions.day = 28
    AND atm_transactions.atm_location = 'Leggett Street'
    AND atm_transactions.transaction_type = 'withdraw';

-- 5. Clue 3a (Raymond): Phone calls lasting under 60 seconds on July 28, 2025
SELECT caller.name AS caller, receiver.name AS receiver, phone_calls.duration
FROM phone_calls
JOIN people AS caller ON phone_calls.caller = caller.phone_number
JOIN people AS receiver ON phone_calls.receiver = receiver.phone_number
WHERE phone_calls.year = 2025
    AND phone_calls.month = 7
    AND phone_calls.day = 28
    AND phone_calls.duration < 60;

-- 6. Clue 3b (Raymond): Earliest flight departing Fiftyville on July 29, 2025 -> New York City
SELECT flights.id, flights.hour, flights.minute, destination.city
FROM flights
JOIN airports AS origin ON flights.origin_airport_id = origin.id
JOIN airports AS destination ON flights.destination_airport_id = destination.id
WHERE origin.city = 'Fiftyville'
    AND flights.year = 2025
    AND flights.month = 7
    AND flights.day = 29
ORDER BY flights.hour, flights.minute
LIMIT 1;

-- 7. Narrow down suspects to the person matching all four clues -> Bruce
SELECT name
FROM people
WHERE license_plate IN (
    SELECT license_plate
    FROM bakery_security_logs
    WHERE year = 2025
        AND month = 7
        AND day = 28
        AND hour = 10
        AND minute BETWEEN 15 AND 25
        AND activity = 'exit'
)
AND id IN (
    SELECT bank_accounts.person_id
    FROM bank_accounts
    JOIN atm_transactions ON bank_accounts.account_number = atm_transactions.account_number
    WHERE atm_transactions.year = 2025
        AND atm_transactions.month = 7
        AND atm_transactions.day = 28
        AND atm_transactions.atm_location = 'Leggett Street'
        AND atm_transactions.transaction_type = 'withdraw'
)
AND phone_number IN (
    SELECT caller
    FROM phone_calls
    WHERE year = 2025
        AND month = 7
        AND day = 28
        AND duration < 60
)
AND passport_number IN (
    SELECT passport_number
    FROM passengers
    WHERE flight_id = (
        SELECT flights.id
        FROM flights
        JOIN airports ON flights.origin_airport_id = airports.id
        WHERE airports.city = 'Fiftyville'
            AND flights.year = 2025
            AND flights.month = 7
            AND flights.day = 29
        ORDER BY flights.hour, flights.minute
        LIMIT 1
    )
);

-- 8. Identify Bruce's accomplice (receiver of his < 60s call on July 28, 2025) -> Robin
SELECT name
FROM people
WHERE phone_number = (
    SELECT receiver
    FROM phone_calls
    JOIN people ON phone_calls.caller = people.phone_number
    WHERE people.name = 'Bruce'
        AND phone_calls.year = 2025
        AND phone_calls.month = 7
        AND phone_calls.day = 28
        AND phone_calls.duration < 60
);
