// js/api.js
const API_BASE = './api';

let csrfToken = null;

function lireCookie(nom) {
    const match = document.cookie.match(new RegExp('(?:^|; )' + nom + '=([^;]*)'));
    return match ? decodeURIComponent(match[1]) : null;
}

export function definirCsrfToken(token) {
    csrfToken = token;
}

export async function apiRequest(endpoint, options = {}) {
    const method = (options.method || 'GET').toUpperCase();
    const headers = {
        'Accept': 'application/json',
        ...(options.body ? { 'Content-Type': 'application/json' } : {}),
        ...(options.headers || {}),
    };

    if (method !== 'GET' && method !== 'HEAD') {
        const token = csrfToken || lireCookie('XSRF-TOKEN') || lireCookie('csrf_token');
        if (token && !headers['X-CSRF-Token']) {
            headers['X-CSRF-Token'] = token;
        }
    }

    const response = await fetch(`${API_BASE}/${endpoint.replace(/^\/+/, '')}`, {
        ...options,
        method,
        headers,
        credentials: 'same-origin',
    });

    const text = await response.text();
    let payload = null;
    try {
        payload = text ? JSON.parse(text) : null;
    } catch {
        payload = { erreur: 'Réponse JSON invalide', raw: text };
    }

    if (!response.ok) {
        const err = new Error(payload?.erreur || `Erreur HTTP ${response.status}`);
        err.status = response.status;
        err.payload = payload;
        throw err;
    }

    return payload;
}

export function getCentres(filtres = {}) {
    const params = new URLSearchParams(filtres);
    const query = params.toString() ? `?${params.toString()}` : '';
    return apiRequest(`centres.php${query}`);
}