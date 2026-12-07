-- INVESTIGATION LOG

-- Reported crime, id = 295
-- crime took place at 10:15am on July 28, 2025, at the Humphrey Street bakery
SELECT * FROM crime_scene_reports WHERE year = 2025 AND month = 7 and street LIKE "%Humphrey Street%" AND id = 295;

-- Transcripts of interviews with witnesses
SELECT *
FROM interviews
WHERE year = 2025
  AND month = 7
  AND transcript LIKE "%bakery%";

-- Earliest flight out of Fiftyville the day after the crime
-- NYC was the earliest flight out
SELECT f.id, f.hour, f.minute,
       origin.city AS from_city,
       dest.city   AS to_city
FROM flights f
LEFT JOIN airports origin ON f.origin_airport_id = origin.id
LEFT JOIN airports dest   ON f.destination_airport_id = dest.id
WHERE origin.city = 'Fiftyville'
  AND f.year = 2025
  AND f.month = 7
  AND f.day = 29
ORDER BY f.hour, f.minute
LIMIT 10;

-- Car activity at the bakery on the day of the crime, July 28, 2025, between 10:15am and 10:30am
-- Only cars leaving (exit) matter, since the thief drove away from the bakery
SELECT * FROM bakery_security_logs WHERE year = 2025
  AND month = 7
  AND day = 28
  AND hour = 10
  AND minute >= 15 AND minute <= 30
  AND activity = 'exit';

-- ATM transactions at the Leggett Street ATM on the day of the theft
SELECT *
FROM atm_transactions
WHERE year = 2025
  AND month = 7
  AND day = 28
  AND atm_location LIKE '%Leggett Street%';

-- Calls done the day of the crime (Phone number is important)
SELECT * FROM phone_calls WHERE duration < 60 AND year = 2025 AND month = 7 AND day = 28;

-- People on that flight out of Fiftyville on July 29, 2025
SELECT * FROM passengers 
LEFT JOIN people ON passengers.passport_number = people.passport_number
WHERE flight_id = 36;

-- People on that flight whose license plate was seen at the bakery on the day of the crime and that made a call on the day of the crime and that made a withdrawal at the Leggett Street ATM on the day of the crime
SELECT * FROM people
WHERE passport_number IN (
    SELECT passport_number FROM passengers WHERE flight_id = 36
)
AND license_plate IN (
    SELECT license_plate FROM bakery_security_logs
    WHERE year = 2025 AND month = 7 AND day = 28
      AND hour = 10 AND minute >= 15 AND minute <= 30
      AND activity = 'exit'
)
AND phone_number IN (
    SELECT caller FROM phone_calls
    WHERE year = 2025 AND month = 7 AND day = 28
      AND duration < 60
)
AND id IN (
    SELECT person_id FROM bank_accounts
    WHERE account_number IN (
        SELECT account_number FROM atm_transactions
        WHERE year = 2025 AND month = 7 AND day = 28
          AND atm_location LIKE '%Leggett Street%'
          AND transaction_type = 'withdraw'
    )
);

-- With the thief's name I am able to determine the accomplice as well via the phone call he made
-- Thief: Bruce, passport number 5773159633, license plate 94KL13X
SELECT p.name, p.phone_number, p.passport_number
FROM phone_calls pc
LEFT JOIN people p ON p.phone_number = pc.receiver
WHERE pc.year = 2025
  AND pc.month = 7
  AND pc.day = 28
  AND pc.duration < 60
  AND pc.caller = (SELECT phone_number FROM people WHERE name = 'Bruce');