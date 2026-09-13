export const MOCK_USERS = [
    {
        id: 'u1',
        name: 'Alice Johnson',
        avatar: 'https://i.pravatar.cc/150?u=u1',
        status: 'Online',
        bio: 'Love hiking and photography 📸',
    },
    {
        id: 'u2',
        name: 'Bob Smith',
        avatar: 'https://i.pravatar.cc/150?u=u2',
        status: 'Offline',
        lastSeen: 'Last seen today at 10:30 AM',
        bio: 'Work hard, play hard.',
    },
    {
        id: 'u3',
        name: 'Charlie Brown',
        avatar: 'https://i.pravatar.cc/150?u=u3',
        status: 'Online',
        bio: 'Coffee lover ☕',
    },
];

export const CURRENT_USER = {
    id: 'me',
    name: 'John Doe',
    avatar: 'https://i.pravatar.cc/150?u=me',
    status: 'Online',
    bio: 'Hey there! I am using this awesome chat app.',
};

export const MOCK_CHATS = [
    {
        id: 'c1',
        participants: ['u1'],
        unreadCount: 2,
        messages: [
            {
                id: 'm1',
                text: 'Hey John, how are you?',
                senderId: 'u1',
                timestamp: new Date(Date.now() - 1000 * 60 * 60).toISOString(),
                status: 'read',
            },
            {
                id: 'm2',
                text: 'Are we still meeting tomorrow?',
                senderId: 'u1',
                timestamp: new Date(Date.now() - 1000 * 60 * 30).toISOString(),
                status: 'delivered',
            },
        ],
    },
    {
        id: 'c2',
        participants: ['u2'],
        unreadCount: 0,
        messages: [
            {
                id: 'm3',
                text: 'Did you see the game last night?',
                senderId: 'me',
                timestamp: new Date(Date.now() - 1000 * 60 * 60 * 24).toISOString(),
                status: 'read',
            },
            {
                id: 'm4',
                text: 'Yeah, it was insane!',
                senderId: 'u2',
                timestamp: new Date(Date.now() - 1000 * 60 * 60 * 23).toISOString(),
                status: 'read',
            },
        ],
    },
    {
        id: 'c3',
        participants: ['u3'],
        unreadCount: 5,
        messages: [
            {
                id: 'm5',
                text: 'Lets grab coffee soon',
                senderId: 'u3',
                timestamp: new Date(Date.now() - 1000 * 30).toISOString(), // 30 secs ago
                status: 'sent',
            },
        ],
    },
];
