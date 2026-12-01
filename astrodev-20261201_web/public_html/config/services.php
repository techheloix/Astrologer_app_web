<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Mailgun, Postmark, AWS and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
     */

    'mailgun' => [
        'domain' => env('MAILGUN_DOMAIN'),
        'secret' => env('MAILGUN_SECRET'),
        'endpoint' => env('MAILGUN_ENDPOINT', 'api.mailgun.net'),
        'scheme' => 'https',
    ],

    'postmark' => [
        'token' => env('POSTMARK_TOKEN'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],
    'firebase' => [
        'apiKey' => "AIzaSyDy5ZN0vjVMOMT6dJjZr0WUzH4sM-gtOBE",
        'authDomain' => "astrodev-guru.firebaseapp.com",
        'databaseURL' => "https://astroway-default-rtdb.firebaseio.com",
        'projectId' => "astrodev-guru",
        'storageBucket' => "astrodev-guru.firebasestorage.app",
        'messagingSenderId' => "473937220027",
        'appId' => "1:473937220027:web:d006da06831657501e349e",
        'measurementId' => "G-XRMVXVM97",
    ],
    'zego' => [
    'appID' => env('ZEGO_APP_ID'),
    'serverSecret' => env('ZEGO_SERVER_SECRET'),
    ],

    'two_factor' => [
        'api_key' => env('TWO_FACTOR_API_KEY'),
        'base_url' => 'https://2factor.in/API/V1',
        'otp_template' => env('TWO_FACTOR_OTP_TEMPLATE'),
        // Comma-separated 10-digit numbers that skip SMS and accept TEST_OTP (QA / store review). Empty = disabled.
        'test_numbers' => env('TEST_OTP_NUMBERS'),
        'test_otp' => env('TEST_OTP'),
    ],

    // AstrologyAPI.com wallet (pay-as-you-go) access token, sent as the x-astrologyapi-key header.
    'astrologyapi' => [
        'access_token' => env('ASTROLOGYAPI_ACCESS_TOKEN'),
    ],

];
