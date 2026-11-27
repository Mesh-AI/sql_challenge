-- Keep a log of any SQL queries you execute as you solve the mystery.

WITH CTE_crime_report AS (
    SELECT description FROM crime_scene_reports
    WHERE
        street                 = 'Humphrey Street'
        AND (year, month, day) = (2025, 7, 28)
        AND description like '%Indicium AI%'
    -- This query gives the description of the crime_scene_report filled for the duck theft. It mentions the hour (10:15am), the location (bakery) and 3 witnesses that were interviewed in the same day.
),

CTE_interviews AS (
    SELECT * FROM interviews
    WHERE
        (year, month, day) = (2025, 7, 28)
        AND transcript like '%thief%'
    -- This query gives the names and description of the theft of the 3 witnesses (Ruth, Eugene and Raymond).
    -- Important information:
        -- 10 min after the robbery, the thief got into a car (so, around  10:25am), in the bakery parking lot. -> Check the security footage.
        -- The thief withdraw money earlier in the same day in a ATM machine at Leggett Street. -> Check atm_transactions.
        -- While leaving the bakery, the thief called someone (less than 1min). The thief was planning to take the earliest flight out of Fiftyville in the following day (29). Other person has purchased the ticket. -> Check phone_calls.
),

CTE_security_footage AS (
    SELECT license_plate FROM bakery_security_logs
    WHERE
        (year, month, day) =  (2025, 7, 28)
        AND activity       =  'exit'
        AND hour           >= 10
        AND minute         BETWEEN 15 AND 25
    -- This query gives the license plates of the vehicles that left the bakery's parking lot after 10:15am, in a 10min window.
),

CTE_atm_transactions AS (
    SELECT account_number FROM atm_transactions
    WHERE
        (year, month, day)     = (2025, 7, 28)
        AND transaction_type   = 'withdraw'
        AND atm_location       = 'Leggett Street'
    -- This query gives the account_number of all people that withdraw money on Leggett Street on 28.07.2025.
),

CTE_phone_calls AS (
    SELECT caller, receiver FROM phone_calls
    WHERE
        (year, month, day) = (2025, 7, 28)
        AND duration       < 60
    -- This query gives the phone numbers of the caller and receiver, that were made on the theft's date and in less than 1min.
),

CTE_flights AS (
    SELECT
        f.id AS flight_id,
        orig.city AS origin_city,
        dest.city AS destination_city
    FROM flights f
    JOIN airports orig ON f.origin_airport_id = orig.id
    JOIN airports dest ON f.destination_airport_id = dest.id
    WHERE
        (f.year, f.month, f.day) = (2025, 7, 29)
        AND orig.city = 'Fiftyville'
    ORDER BY f.hour ASC, f.minute ASC
    LIMIT 1
    -- This query gives the flight_id, origin and destination cities, by join flights and airports tables and ordering the time in ascending order, selecting the earliest result.
),

CTE_passengers AS (
    SELECT pax.passport_number, f.destination_city FROM passengers pax
    JOIN CTE_flights f ON f.flight_id = pax.flight_id
    -- This query gives the passport_number and destination_city of the thief.
),

Solution AS (
    SELECT DISTINCT p.name AS thief_name, pax.destination_city AS thief_destination, rec.name AS thief_accomplice_name FROM people p
    JOIN bank_accounts bank       ON p.id = bank.person_id
    JOIN CTE_atm_transactions atm ON atm.account_number = bank.account_number
    JOIN CTE_security_footage sec ON sec.license_plate = p.license_plate
    JOIN CTE_phone_calls phone    ON phone.caller = p.phone_number
    JOIN CTE_passengers pax       ON pax.passport_number = p.passport_number
    JOIN people rec               ON rec.phone_number = phone.receiver
    -- This query gives the solution: thief's name, where did the thief escaped to and the thief's accomplice.
)

SELECT * FROM Solution;