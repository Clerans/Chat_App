import axios from 'axios';
import { io } from 'socket.io-client';
import { Platform } from 'react-native';

// Android Emulator: 10.0.2.2
// iOS Simulator: localhost
// Physical Device: Your Machine's LAN IP (e.g., 192.168.1.5)
// Web: localhost

const DEV_API_URL = Platform.select({
    android: 'http://10.160.0.154:5001', // Changed from 10.0.2.2 for physical device
    ios: 'http://10.160.0.154:5001',
    web: 'http://localhost:5001',
    default: 'http://10.160.0.154:5001',
});

export const BASE_URL = DEV_API_URL;

// Axios Instance
export const client = axios.create({
    baseURL: `${BASE_URL}/api`,
    headers: {
        'Content-Type': 'application/json',
    },
});

// Socket.io Instance
export const socket = io(BASE_URL, {
    autoConnect: false, // Connect manually when needed (e.g., after login)
});
