<?php
// URL base de la API FastAPI
define('API_BASE', 'http://api_biblioteca:8000');

/**
 * Realiza una petición HTTP a la API usando cURL
 */
function api_request(string $endpoint, string $method = 'GET', array $body = null): array {
    $url = API_BASE . $endpoint;
    $ch  = curl_init($url);

    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_CUSTOMREQUEST,  $method);
    curl_setopt($ch, CURLOPT_HTTPHEADER,    ['Content-Type: application/json', 'Accept: application/json']);

    if ($body !== null) {
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
    }

    $raw  = curl_exec($ch);
    $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    $data = json_decode($raw, true);
    return ['code' => $code, 'data' => $data];
}
